import 'package:flutter/material.dart';

class SupabaseConfig {
  SupabaseConfig._();
  static const String url = 'https://xosybubbomfitothjckw.supabase.co';
  static const String publishableKey = 'sb_publishable_nnqX0i-aS_SkfWt0HBLHXg_KE5l60rd';
}

class LuxandConfig {
  LuxandConfig._();
  static const String apiToken = String.fromEnvironment(
    'LUXAND_API_TOKEN',
    defaultValue: '1a6e0caa94db4e90afec56b665dc8518',
  );
  static const bool useForTesting = bool.fromEnvironment(
    'USE_LUXAND_TEST',
    defaultValue: false,
  );
  static const String baseUrl = 'https://api.luxand.cloud';
  static const String detectEndpoint = 'https://api.luxand.cloud/photo/detect';
  static const String similarityEndpoint = 'https://api.luxand.cloud/photo/similarity';
}

class AssetConstants {
  AssetConstants._();

  // ── Login / Sign-up ──────────────────────────────────────────────────────────
  static const String loginGoogleLogo               = 'assets/images/Google__G__Logo_login_screen.svg';
  static const String loginAppleLogo                = 'assets/images/Icon awesome-apple.svg';
  static const String loginFacebookLogo             = 'assets/images/facebook_icon_for_login_and_signup_screen.svg';

  // ── Profile ───────────────────────────────────────────────────────────────────
  static const String profileAboutApp               = 'assets/images/about_app_profile_screen.svg';
  static const String profilePrivacyPolicy          = 'assets/images/privacy_policy_profile_screen.svg';
  static const String profileTermsOfService         = 'assets/images/terms_of_service_profile_screen.svg';

  // ── Paywall ───────────────────────────────────────────────────────────────────
  static const String paywallAdBlock                = 'assets/images/adds_block_logo_pawwall_screen.svg';
  static const String paywallDedicatedSupport       = 'assets/images/dedicated_support_paywall_screen.svg';
  static const String paywallPerformanceEnhancement = 'assets/images/performance_enhancement_paywall_screen.dart.svg';

  // ── Result screen ─────────────────────────────────────────────────────────────
  static const String resultBeautyScore             = 'assets/images/beauti_score_result_screen.svg';
  static const String resultCalendar                = 'assets/images/calendar_on_result_screen.svg';
  static const String resultCelebrityLookAlike      = 'assets/images/celebrty_look_a_like_result_screen.svg';
  static const String resultFaceResemblance         = 'assets/images/face_resemblence_result_screen.svg';
  static const String resultFacialSymmetry          = 'assets/images/facial_symetry_result_screen.svg';
  static const String resultFaceShape               = 'assets/images/face_shape_home_screen.svg';

  // ── Home screen ───────────────────────────────────────────────────────────────
  static const String homeCrownPro                  = 'assets/images/crown_icon_for_upgrade_to_pro_on_home_screen_top.svg';
  static const String homeMaleSymbol                = 'assets/images/male_symbol_home_screen.svg';
  static const String homeHeroWoman                 = 'assets/images/women_in_main_widget_home_screen.png';

  // ── Feature cards (home screen) ───────────────────────────────────────────────
  static const String featureCelebrity              = 'assets/images/celebrity_look_alike_image_home_screen.png';
  static const String featureFacialSymmetry         = 'assets/images/facial_symetry_home_screen.png';
  static const String featureAgeGender              = 'assets/images/age_and_gender_home_screen.png';
  static const String featureFaceResemblance        = 'assets/images/face_resemblemce_home_screen.png';
  static const String featureFaceShape              = 'assets/images/face_shape_home_screen.png';
  static const String featureBeautyScore            = 'assets/images/beauty_score_home_screen.svg';

  // ── Settings screen ───────────────────────────────────────────────────────────
  static const String settingsChooseTheme           = 'assets/images/chhose_a_theme_settings_screen.svg';
  static const String settingsDateTime              = 'assets/images/date_and_time_settings_screen.svg';
  static const String settingsChangePassword        = 'assets/images/lock_change_passsword_settings_screen.svg';
  static const String settingsNotifications         = 'assets/images/notifications_settings_settings_screen.svg';
  static const String settingsProfileInfo           = 'assets/images/profile_info_setting_screen.svg';
  static const String settingsSecurityShield        = 'assets/images/shield_security_settings_screen.svg';

  // ── Misc screens ──────────────────────────────────────────────────────────────
  static const String emailVerificationIcon         = 'assets/images/email_icon__email_verification_screen.svg';
  static const String onboardingGirlFace            = 'assets/images/girl_face_in_first_and_second_onboarding_screen.png';
  static const String onboardingLockIcon            = 'assets/images/lock_in_on_boarding_screen.svg';
  static const String cameraMainIcon                = 'assets/images/main_image_icon_camera_screen.png';
  static const String splashLogo                    = 'assets/images/splash_screen_main_logo.svg';
}



class AppColors {
  AppColors._();

  static const Color primaryTeal     = Color(0xFF00BFA5);
  static const Color primaryDark     = Color(0xFF00897B);
  static const Color secondaryBlue   = Color(0xFF2979FF);
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color backgroundDark  = Color(0xFF121212);
  static const Color textPrimary     = Color(0xFF212121);
  static const Color textSecondary   = Color(0xFF757575);
  static const Color textMuted       = Color(0xFF9E9E9E);
  static const Color success         = Color(0xFF4CAF50);
  static const Color warning         = Color(0xFFFF9800);
  static const Color error           = Color(0xFFF44336);

  static const Color chipBlue        = Color(0xFFE3ECFF);
  static const Color chipGreen       = Color(0xFFE1F5E9);
  static const Color chipPurple      = Color(0xFFEDE7F9);
  static const Color chipOrange      = Color(0xFFFFE9D6);
  static const Color chipTeal        = Color(0xFFDFF7F2);

  static const Color rowBackground   = Color(0xFFF5F6F8);
  static const Color divider         = Color(0xFFEDEDED);

  static const Color adBackgroundStart = Color(0xFFE0F7FA);
  static const Color adBackgroundEnd   = Color(0xFF80DEEA);
}

class AppTextStyles {
  AppTextStyles._();

  static const String _font = 'Poppins';

  static const TextStyle h1 = TextStyle(
    fontFamily: _font,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 40 / 32,
    color: AppColors.textPrimary,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: _font,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 32 / 24,
    color: AppColors.textPrimary,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: _font,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
    color: AppColors.textPrimary,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: _font,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 26 / 18,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 22 / 14,
    color: AppColors.textSecondary,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 18 / 12,
    color: AppColors.textMuted,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    color: AppColors.backgroundLight,
  );

  /// Used on the Result screen score display (e.g. "3.5")
  static const TextStyle scoreDisplay = TextStyle(
    fontFamily: _font,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 56 / 48,
    color: AppColors.textPrimary,
  );
}

class AppSpacing {
  AppSpacing._();

  static const double space4  = 4.0;
  static const double space8  = 8.0;
  static const double space12 = 12.0;
  static const double space16 = 16.0;
  static const double space20 = 20.0;
  static const double space24 = 24.0;
  static const double space32 = 32.0;
  static const double space48 = 48.0;
  static const double space64 = 64.0;
}

class AppRadius {
  AppRadius._();

  static const double card   = 16.0;
  static const double row    = 14.0;
  static const double button = 12.0;
  static const double avatar = 100.0;
}

class AppGradients {
  AppGradients._();

  static const LinearGradient adBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.primaryDark,
      Color(0xFFEFFFFB),
      Color(0xFF18D2E8),
    ],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient adIconSquare = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C4DFF), Color(0xFF29B6F6)],
  );

  static const LinearGradient resultBanner = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.primaryTeal],
  );

  /// Progress-ring sweep gradient used on the Scanning screen
  static const List<Color> scanRingSweep = [
    Color(0xFFE91E8C),
    Color(0xFFFF7A45),
  ];
}

enum AppEnvironment { dev, staging, prod }

class AppConfig {
  AppConfig._();

  static const String environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static AppEnvironment get environment {
    switch (environmentName) {
      case 'staging':
        return AppEnvironment.staging;
      case 'prod':
      case 'production':
        return AppEnvironment.prod;
      default:
        return AppEnvironment.dev;
    }
  }

  static String get apiBaseUrl {
    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) return override;

    switch (environment) {
      case AppEnvironment.dev:
        return 'http://localhost:8000';
      case AppEnvironment.staging:
        return 'https://api-staging.facescanner.app';
      case AppEnvironment.prod:
        return 'https://api.facescanner.app';
    }
  }

  static const int weeklyUsageLimit = 150;

  /// The 6 AI analysis features shown on the home screen cards.
  /// [id] maps to the route path and API endpoint slug.
  static const List<Map<String, dynamic>> features = [
    {
      'id': 'celebrity',
      'title': 'Celebrity Look Alike',
      'icon': Icons.star_outline,
      'chipColor': AppColors.chipOrange,
    },
    {
      'id': 'beauty-score',
      'title': 'Beauty Score',
      'icon': Icons.favorite_outline,
      'chipColor': AppColors.chipPurple,
    },
    {
      'id': 'face-shape',
      'title': 'Face Shape',
      'icon': Icons.face_outlined,
      'chipColor': AppColors.chipTeal,
    },
    {
      'id': 'resemblance',
      'title': 'Face Resemblance',
      'icon': Icons.people_outline,
      'chipColor': AppColors.chipBlue,
    },
    {
      'id': 'gender',
      'title': 'Age & Gender',
      'icon': Icons.person_outline,
      'chipColor': AppColors.chipGreen,
    },
    {
      'id': 'symmetry',
      'title': 'Facial Symmetry',
      'icon': Icons.balance_outlined,
      'chipColor': AppColors.chipBlue,
    },
  ];
}
