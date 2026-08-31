import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import '../config.dart';
import '../controllers/social_auth_controller.dart';
import '../models.dart';
import '../providers.dart';
import '../utils/input_sanitizer.dart';
import 'widgets/common_widgets.dart';

const _kGradientStart = Color(0xFF5EEAD4);
const _kGradientEnd = Color(0xFF06112D);
const _kBorderColor = Color(0xFFD9D9D9);
const _kHeadingColor = Color(0xFF0B0820);
const _kPlaceholderColor = Color(0xFFA6A6A6);
const _kLinkColor = Color(0xFF0AA8A0);
const _kFieldWidth = 330.0;
const _kFieldHeight = 50.0;
const _kFieldRadius = 20.0;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = InputSanitizer.sanitizeEmail(_emailController.text);
    final password = _passwordController.text;

    if (!InputSanitizer.isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address.')),
      );
      return;
    }

    final passwordError = InputSanitizer.validatePassword(password, minLength: 6);
    if (passwordError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(passwordError)),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(apiServiceProvider).login(email: email, password: password);
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is AuthException ? e.message : 'Login failed. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSocialLogin(_SocialProvider provider) async {
    final controller = ref.read(socialAuthProvider.notifier);
    User? user;
    switch (provider) {
      case _SocialProvider.google:
        user = await controller.signInWithGoogle();
        break;
      case _SocialProvider.apple:
        user = await controller.signInWithApple();
        break;
      case _SocialProvider.facebook:
        user = await controller.signInWithFacebook();
        break;
    }
    if (user != null && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final socialState = ref.watch(socialAuthProvider);
    final isGoogleLoading =
        socialState.isLoading && socialState.activeProvider == SocialProviderType.google;
    final isFacebookLoading =
        socialState.isLoading && socialState.activeProvider == SocialProviderType.facebook;
    final isAppleLoading =
        socialState.isLoading && socialState.activeProvider == SocialProviderType.apple;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new,
                      color: _kHeadingColor, size: 20),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Welcome Back !',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 28,
                  color: _kHeadingColor,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Login to continue',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                  fontSize: 15,
                  color: _kPlaceholderColor,
                ),
              ),
              const SizedBox(height: 32),

              _AuthTextField(
                label: 'Email:',
                hint: 'Enter your email',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              _AuthTextField(
                label: 'Password:',
                hint: 'Enter your password',
                controller: _passwordController,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _kPlaceholderColor,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => context.push('/forgot-password'),
                  child: const Text(
                    'Forgot Password?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: _kLinkColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              _GradientButton(
                text: 'Login',
                isLoading: _isLoading,
                onTap: _handleLogin,
              ),
              const SizedBox(height: 28),

              const _OrDivider(),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SocialButton(
                    provider: _SocialProvider.google,
                    isLoading: isGoogleLoading,
                    onTap: () => _handleSocialLogin(_SocialProvider.google),
                  ),
                  const SizedBox(width: 16),
                  _SocialButton(
                    provider: _SocialProvider.facebook,
                    isLoading: isFacebookLoading,
                    onTap: () => _handleSocialLogin(_SocialProvider.facebook),
                  ),
                  const SizedBox(width: 16),
                  _SocialButton(
                    provider: _SocialProvider.apple,
                    isLoading: isAppleLoading,
                    onTap: () => _handleSocialLogin(_SocialProvider.apple),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Don't have an account? ",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: _kHeadingColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/signup'),
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: _kLinkColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// ════════════════════════════════════════════════════════════════
/// SHARED PRIVATE WIDGETS — used by both Login and Signup screens.
/// Kept here since login_screen.dart is built first; if reused by
/// signup_screen.dart too, that file re-declares the same private
/// classes (Dart privacy is per-file) — acceptable duplication for
/// the simplified structure. Promote to widgets/common_widgets.dart
/// if a third screen needs them.
/// ════════════════════════════════════════════════════════════════

class _AuthTextField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const _AuthTextField({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: _kHeadingColor,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: _kFieldWidth,
          height: _kFieldHeight,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              fontSize: 16,
              color: _kHeadingColor,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'Inter',
                color: _kPlaceholderColor,
              ),
              suffixIcon: suffixIcon,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_kFieldRadius),
                borderSide: const BorderSide(color: _kBorderColor, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_kFieldRadius),
                borderSide: const BorderSide(color: _kGradientEnd, width: 1),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_kFieldRadius),
                borderSide: const BorderSide(color: _kBorderColor, width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool isLoading;

  const _GradientButton({
    required this.text,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: _kFieldWidth,
        height: _kFieldHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_kFieldRadius),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [_kGradientStart, _kGradientEnd],
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kFieldWidth,
      child: Row(
        children: const [
          Expanded(child: Divider(color: _kBorderColor, thickness: 1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'OR',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: _kPlaceholderColor,
              ),
            ),
          ),
          Expanded(child: Divider(color: _kBorderColor, thickness: 1)),
        ],
      ),
    );
  }
}

enum _SocialProvider { google, facebook, apple }

class _SocialButton extends StatelessWidget {
  final _SocialProvider provider;
  final VoidCallback onTap;
  final bool isLoading;

  const _SocialButton({
    required this.provider,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F1F1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _kHeadingColor,
                  ),
                )
              : _iconFor(provider),
        ),
      ),
    );
  }

  Widget _iconFor(_SocialProvider p) {
    switch (p) {
      case _SocialProvider.google:
        return const DynamicIcon(icon: AssetConstants.loginGoogleLogo, size: 26);
      case _SocialProvider.facebook:
        return const DynamicIcon(icon: AssetConstants.loginFacebookLogo, size: 26);
      case _SocialProvider.apple:
        return const DynamicIcon(icon: AssetConstants.loginAppleLogo, size: 26);
    }
  }
}