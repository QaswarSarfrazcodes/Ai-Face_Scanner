import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'storage_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/check_email_screen.dart';
import 'screens/set_new_password_screen.dart';
import 'screens/terms_acceptance_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_image_screen.dart';
import 'screens/camera_screen.dart';
import 'screens/crop_screen.dart';
import 'screens/ad_loading_screen.dart';
import 'screens/scanning_screen.dart';
import 'screens/result_screen.dart';
import 'screens/resemblance_add_image_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/saved_results_screen.dart';
import 'screens/history_screen.dart';
import 'screens/paywall_screen.dart';
import 'screens/profile_information_screen.dart';
import 'screens/change_password_screen.dart';
import 'screens/security_settings_screen.dart';
import 'screens/notifications_settings_screen.dart';
import 'screens/language_settings_screen.dart';
import 'screens/date_time_screen.dart';
import 'screens/theme_settings_screen.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/terms_of_service_screen.dart';
import 'screens/about_app_screen.dart';

class AppRoutes {
  AppRoutes._();
  static const onboarding      = '/onboarding';
  static const login           = '/login';
  static const signup          = '/signup';
  static const forgotPassword  = '/forgot-password';
  static const checkEmail      = '/check-email';
  static const setNewPassword  = '/set-new-password';
  static const termsAcceptance = '/terms-acceptance';
  static const home            = '/home';
  static const addImage        = '/add-image';
  static const camera          = '/camera';
  static const crop            = '/crop';
  static const adLoading       = '/ad-loading';
  static const scanning        = '/scanning';
  static const result          = '/result';
  static const settings        = '/settings';
  static const profile         = '/profile';
  static const savedResults    = '/saved-results';
  static const history         = '/history';
  static const paywall         = '/paywall';
  static const privacyPolicy   = '/privacy-policy';
  static const termsOfService  = '/terms';
  static const aboutApp        = '/about-app';
  static const profileInformation = '/settings/profile-information';
  static const changePassword     = '/settings/change-password';
  static const security           = '/settings/security';
  static const notifications      = '/settings/notifications';
  static const language           = '/settings/language';
  static const dateTime           = '/settings/date-time';
  static const theme              = '/settings/theme';
  // Face Resemblance dual-image flow
  static const resemblanceAddImage = '/add-image/resemblance';
  static const resemblanceCrop     = '/resemblance-crop';
}

// Routes reachable before the first-run flow (onboarding -> paywall ->
// terms) has been completed, and before the user is signed in. Every
// other route is implicitly protected — see the redirect logic below.
const _onboardingFlowRoutes = {
  AppRoutes.onboarding,
  AppRoutes.paywall,
  AppRoutes.termsAcceptance,
};

/// Routes that are always accessible regardless of authentication or onboarding status.
const _publicRoutes = {
  AppRoutes.privacyPolicy,
  AppRoutes.termsOfService,
  AppRoutes.aboutApp,
  AppRoutes.setNewPassword,
};

const _authRoutes = {
  AppRoutes.login,
  AppRoutes.signup,
  AppRoutes.forgotPassword,
  AppRoutes.checkEmail,
};

/// go_router's `redirect` only re-runs on an actual navigation call. This
/// notifies it to re-check the guard when Supabase's auth state changes
/// on its own (sign-in/out, token refresh) — go_router doesn't ship this
/// wrapper itself, so it's the standard hand-rolled version from its docs.
class _GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  _GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

String? _guardRedirect(BuildContext context, GoRouterState state) {
  final path = state.matchedLocation;

  // Always allow public routes (privacy policy, terms, about app, password reset)
  if (_publicRoutes.contains(path)) return null;

  if (!StorageService.instance.isOnboardingDone) {
    return _onboardingFlowRoutes.contains(path) ? null : AppRoutes.onboarding;
  }

  final loggedIn = Supabase.instance.client.auth.currentSession != null ||
      StorageService.instance.isLoggedIn;
  if (!loggedIn) {
    return _authRoutes.contains(path) ? null : AppRoutes.login;
  }

  // Paywall stays reachable even when logged in (e.g. tapping the crown
  // icon on Home to upsell Pro) — only bounce the other pre-auth routes.
  if (path == AppRoutes.paywall) return null;

  final onPreAuthRoute =
      _onboardingFlowRoutes.contains(path) || _authRoutes.contains(path);
  return onPreAuthRoute ? AppRoutes.home : null;
}

final appRouter = GoRouter(
  // MyApp displays the single Flutter splash while bootstrapping. Start the
  // router at a guarded real destination to avoid a second splash route.
  initialLocation: AppRoutes.home,
  debugLogDiagnostics: false,
  // appRouter is a lazily-initialized top-level final, so this stream
  // (and the StorageService/Supabase reads in _guardRedirect) only start
  // once something first reads `appRouter` — from MyApp.build() in
  // main.dart, i.e. after Supabase.initialize()/StorageService.init()
  // have both already completed. Don't force-construct appRouter earlier.
  refreshListenable:
      _GoRouterRefreshStream(Supabase.instance.client.auth.onAuthStateChange),
  redirect: (context, state) => _guardRedirect(context, state),
  routes: [
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.termsAcceptance,
      builder: (context, state) => const TermsAcceptanceScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkEmail,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return CheckEmailScreen(
          email: extra['email'] as String? ?? '',
          purpose: extra['purpose'] as String? ?? 'reset',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.setNewPassword,
      builder: (context, state) => const SetNewPasswordScreen(),
    ),

    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.profile,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.history,
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: AppRoutes.savedResults,
      builder: (context, state) => const SavedResultsScreen(),
    ),
    GoRoute(
      path: AppRoutes.paywall,
      builder: (context, state) => const UpgradeToProScreen(),
    ),

    GoRoute(
      path: AppRoutes.addImage,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return AddImageScreen(
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.camera,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return CameraScreen(
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.crop,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return CropScreen(
          imagePath: extra['imagePath'] as String? ?? '',
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.adLoading,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return AdLoadingScreen(
          imagePath: extra['imagePath'] as String? ?? '',
          imagePath2: extra['imagePath2'] as String?,
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.scanning,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return ScanningScreen(
          imagePath: extra['imagePath'] as String? ?? '',
          imagePath2: extra['imagePath2'] as String?,
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),
    GoRoute(
      path: AppRoutes.result,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return ResultScreen(
          featureType: extra['featureType'] as String? ?? '',
        );
      },
    ),

    // ── Face Resemblance — dual-image pick + crop ───────────────────────
    GoRoute(
      path: AppRoutes.resemblanceAddImage,
      builder: (context, state) => const ResemblanceAddImageScreen(),
    ),
    GoRoute(
      path: AppRoutes.resemblanceCrop,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return ResemblanceCropScreen(
          imagePath: extra['imagePath'] as String? ?? '',
          isPersonA: extra['isPersonA'] as bool? ?? true,
        );
      },
    ),

    GoRoute(
      path: AppRoutes.privacyPolicy,
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: AppRoutes.termsOfService,
      builder: (context, state) => const TermsOfServiceScreen(),
    ),
    GoRoute(
      path: AppRoutes.aboutApp,
      builder: (context, state) => const AboutAppScreen(),
    ),

    GoRoute(
      path: AppRoutes.profileInformation,
      builder: (context, state) => const ProfileInformationScreen(),
    ),
    GoRoute(
      path: AppRoutes.changePassword,
      builder: (context, state) => const ChangePasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.security,
      builder: (context, state) => const SecuritySettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.language,
      builder: (context, state) => const LanguageSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.dateTime,
      builder: (context, state) => const DateTimeSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.theme,
      builder: (context, state) => const ThemeSettingsScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Text('Page not found: ${state.error}'),
    ),
  ),
);
