import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../models.dart';
import '../providers.dart';
import '../storage_service.dart';

enum SocialProviderType { google, apple, facebook }

class SocialAuthState {
  final bool isLoading;
  final SocialProviderType? activeProvider;
  final String? errorMessage;
  final User? user;

  const SocialAuthState({
    this.isLoading = false,
    this.activeProvider,
    this.errorMessage,
    this.user,
  });

  SocialAuthState copyWith({
    bool? isLoading,
    SocialProviderType? activeProvider,
    String? errorMessage,
    User? user,
  }) {
    return SocialAuthState(
      isLoading: isLoading ?? this.isLoading,
      activeProvider: activeProvider,
      errorMessage: errorMessage,
      user: user ?? this.user,
    );
  }
}

class SocialAuthController extends StateNotifier<SocialAuthState> {
  final Ref _ref;

  SocialAuthController(this._ref) : super(const SocialAuthState());

  sb.SupabaseClient get _supabase => sb.Supabase.instance.client;

  /// Authenticate with Google (Native Token Verification)
  Future<User?> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, activeProvider: SocialProviderType.google, errorMessage: null);
    try {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final googleUser = await googleSignIn.signIn();

      if (googleUser != null) {
        final googleAuth = await googleUser.authentication;
        final idToken = googleAuth.idToken;
        final accessToken = googleAuth.accessToken;

        if (idToken != null) {
          await _supabase.auth.signInWithIdToken(
            provider: sb.OAuthProvider.google,
            idToken: idToken,
            accessToken: accessToken,
          );
          final user = await _ref.read(apiServiceProvider).getMe();
          await StorageService.instance.setCachedUserId(user.id);
          _ref.read(authProvider.notifier).setUser(user);
          state = SocialAuthState(user: user);
          return user;
        } else {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Google authentication failed: missing ID token.',
          );
          return null;
        }
      }

      // User cancelled login
      state = state.copyWith(isLoading: false);
      return null;
    } on sb.AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Google sign-in could not be completed: $e',
      );
      return null;
    }
  }

  /// Authenticate with Apple (Native Token Verification)
  Future<User?> signInWithApple() async {
    state = state.copyWith(isLoading: true, activeProvider: SocialProviderType.apple, errorMessage: null);
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        final rawNonce = _supabase.auth.generateRawNonce();
        final bytes = utf8.encode(rawNonce);
        final sha256Nonce = sha256.convert(bytes).toString();

        final credential = await SignInWithApple.getAppleIDCredential(
          scopes: [
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: sha256Nonce,
        );

        final idToken = credential.identityToken;
        if (idToken != null) {
          await _supabase.auth.signInWithIdToken(
            provider: sb.OAuthProvider.apple,
            idToken: idToken,
            nonce: rawNonce,
          );
          final user = await _ref.read(apiServiceProvider).getMe();
          await StorageService.instance.setCachedUserId(user.id);
          _ref.read(authProvider.notifier).setUser(user);
          state = SocialAuthState(user: user);
          return user;
        } else {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Apple authentication failed: missing ID token.',
          );
          return null;
        }
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Apple sign-in is only supported on iOS / macOS devices.',
      );
      return null;
    } on sb.AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Apple sign-in could not be completed: $e',
      );
      return null;
    }
  }

  /// Authenticate with Facebook (Native Meta SDK)
  Future<User?> signInWithFacebook() async {
    state = state.copyWith(isLoading: true, activeProvider: SocialProviderType.facebook, errorMessage: null);
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success) {
        final AccessToken? accessToken = result.accessToken;

        if (accessToken != null) {
          await _supabase.auth.signInWithIdToken(
            provider: sb.OAuthProvider.facebook,
            idToken: accessToken.tokenString,
          );
          final user = await _ref.read(apiServiceProvider).getMe();
          await StorageService.instance.setCachedUserId(user.id);
          _ref.read(authProvider.notifier).setUser(user);
          state = SocialAuthState(user: user);
          return user;
        } else {
          state = state.copyWith(
            isLoading: false,
            errorMessage: 'Facebook authentication failed: missing access token.',
          );
          return null;
        }
      } else if (result.status == LoginStatus.cancelled) {
        state = state.copyWith(isLoading: false);
        return null;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: result.message ?? 'Facebook login failed.',
        );
        return null;
      }
    } on sb.AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Facebook sign-in could not be completed: $e',
      );
      return null;
    }
  }
}
