# 📱 AI Face Scanner — Production Mobile Application

[![Flutter](https://img.shields.io/badge/Flutter-3.12.2%2B-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5%2B-0175C2?logo=dart)](https://dart.dev)
[![State Management](https://img.shields.io/badge/State-Riverpod%202.5.1-blue)](https://riverpod.dev)
[![Navigation](https://img.shields.io/badge/Router-GoRouter%2014.6.3-teal)](https://pub.dev/packages/go_router)
[![Backend](https://img.shields.io/badge/Backend-Supabase%202.8.0-green?logo=supabase)](https://supabase.com)
[![Testing](https://img.shields.io/badge/Tests-26%20Passing-success)]()
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-orange)]()

An enterprise-grade, high-performance Flutter mobile application for AI-powered facial analysis. The application delivers **6 core facial analysis modules**, dual-image resemblance comparison, native social authentication (Google, Facebook, Apple), Supabase PostgreSQL integration with strict Row Level Security (RLS), local caching with Hive, Google AdMob monetization, and a custom design system.

---

## 📑 Table of Contents
1. [Core Features](#-core-features)
2. [Application Architecture](#-application-architecture)
3. [Technology Stack](#-technology-stack)
4. [Project Structure](#-project-structure)
5. [31 Screens Directory & Routing](#-31-screens-directory--routing)
6. [Design System & UI Specs](#-design-system--ui-specs)
7. [Authentication & Security](#-authentication--security)
8. [AI Inference & API Flow](#-ai-inference--api-flow)
9. [Local Development & Setup](#-local-development--setup)
10. [Testing & Quality Assurance](#-testing--quality-assurance)
11. [Build & Release Commands](#-build--release-commands)
12. [Production Readiness & Documentation](#-production-readiness--documentation)

---

## 📸 Core Features

| Feature | Description | Key Metrics / Output |
| :--- | :--- | :--- |
| **1. 🎂 Age & Gender** | Deep learning age estimation and gender classification with high confidence. | Predicted Age, Gender, Confidence Score (0-100%). |
| **2. 💄 Beauty Score** | Objective facial harmony and aesthetic proportion evaluation. | Rating on 1.0–5.0 scale, facial harmony summary. |
| **3. 👯 Face Resemblance** | Dual-image comparison between two distinct portraits (Person A & Person B). | Similarity %, Overlap Index, Match Verdict. |
| **4. 🔷 Face Shape** | Precise geometric categorization (Oval, Round, Square, Heart, Diamond, Oblong). | Shape classification, Confidence %, Styling tips. |
| **5. 📐 Facial Symmetry** | Bilateral structural symmetry measurement across eyes, nose, and jawline. | Symmetry Index (0.00–1.00), High/Moderate/Low rating. |
| **6. ⭐ Celebrity Look-Alike** | Feature embedding matching against global celebrity databases. | Top celebrity match, similarity %, match verdict. |
| **7. 📊 Unified Scan Report** | Consolidated analysis card synthesising all 6 feature metrics in one overview. | Overall Potential Score, Visual Radar, Detailed Breakdown. |

---

## 🏛️ Application Architecture

The application adopts a clean, reactive MVVM architecture leveraging **Riverpod 2.5** for unidirectional data flow and state management, coupled with **GoRouter** for declarative, guarded routing.

```mermaid
graph TD
    UI[Flutter UI Screens & Widgets] -->|Watch / Read| Prov[Riverpod State Providers]
    Prov -->|Invoke| Service[Service Layer: ApiService & StorageService]
    Service -->|OAuth / RLS DB| Supa[(Supabase Cloud)]
    Service -->|AI Inference| AIBackend[AI Analysis Server / Edge Functions]
    Service -->|Local Cache| HiveDB[(Hive DB & Secure Storage)]
    UI -->|Navigate| Router[GoRouter Guards & Deep Links]
```

### Key Architectural Layers:
1. **Presentation Layer (`lib/screens/`, `lib/screens/widgets/`)**: 31 responsive screens with atomic, reusable UI components.
2. **State Management Layer (`lib/providers.dart`, `lib/controllers/`)**: Riverpod Notifiers managing Auth, Analysis, History, Theme, and Preferences.
3. **Data & Network Layer (`lib/api_service.dart`, `lib/models.dart`)**: Robust Dio HTTP clients with timeouts, multipart form handlers, and type-safe JSON serialization.
4. **Local Persistence Layer (`lib/storage_service.dart`)**: Encrypted token storage with `flutter_secure_storage` and fast offline scan history with `hive_flutter`.
5. **Deep Linking (`lib/deep_link_handler.dart`)**: Custom scheme handling (`aifacescanner://`) for email verification and password reset flows.

---

## 🛠️ Technology Stack

| Component | Library / Framework | Version | Functionality |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter SDK | `^3.12.2+` | Cross-platform mobile development (Android & iOS) |
| **Language** | Dart SDK | `^3.5.0+` | Sound null-safe client runtime |
| **State Management** | `flutter_riverpod` | `^2.5.1` | Reactive provider state management |
| **Navigation** | `go_router` | `^14.6.3` | Declarative routing & auth state redirects |
| **Backend & DB** | `supabase_flutter` | `^2.8.0` | PostgreSQL, Auth, Row Level Security (RLS) |
| **Networking** | `dio` | `^5.4.3+1` | HTTP/2 multipart upload & API client |
| **Local Cache** | `hive_flutter` | `^1.1.0` | Fast on-device database for offline history |
| **Secure Storage** | `flutter_secure_storage` | `^9.2.4` | Keychain/Keystore encrypted token persistence |
| **Social Auth** | `google_sign_in`, `flutter_facebook_auth`, `sign_in_with_apple` | Latest | Native Android & iOS identity providers |
| **Image Processing** | `image_picker`, `image_cropper` | Latest | Camera capture and uCrop aspect ratio cropping |
| **Monetization** | `google_mobile_ads` | `^9.0.0` | Google AdMob rewarded video ads |
| **Deep Links** | `app_links` | `^6.3.0` | Custom scheme (`aifacescanner://`) linking |
| **Vector Graphics** | `flutter_svg` | `^2.3.0` | Scalable SVG rendering across all resolutions |

---

## 📁 Project Structure

```
Ai-Face_Scanner-main/
├── android/                   # Native Android configuration (Manifest, Gradle, Splash, Styles)
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── res/values*/       # Android 12+ zero-flash splash styles
├── assets/                    # Static vector graphics, icons, and onboarding illustrations
│   └── images/
├── ios/                       # Native iOS project configuration & Info.plist
├── lib/
│   ├── api_service.dart       # REST API client, Supabase auth wrapper, and AI fallback handlers
│   ├── config.dart            # AppConfig, SupabaseConfig, AppColors, AppTextStyles, AppGradients
│   ├── deep_link_handler.dart # Deep link interceptor for auth callbacks
│   ├── main.dart              # Application entrypoint & dependency initialization
│   ├── models.dart            # Complete data models with toJson/fromJson serializers
│   ├── providers.dart         # Riverpod global state providers (Auth, Scan, History, Theme)
│   ├── routes.dart            # GoRouter route definitions & authentication guards
│   ├── storage_service.dart   # Hive local database interface & preferences store
│   ├── controllers/
│   │   └── social_auth_controller.dart # Native Google, Facebook, and Apple sign-in flows
│   ├── utils/
│   │   └── input_sanitizer.dart        # XSS prevention, email normalization, and password validation
│   └── screens/               # 31 Screen implementations
│       ├── splash_screen.dart
│       ├── onboarding_screen.dart
│       ├── terms_acceptance_screen.dart
│       ├── login_screen.dart
│       ├── signup_screen.dart
│       ├── forgot_password_screen.dart
│       ├── check_email_screen.dart
│       ├── set_new_password_screen.dart
│       ├── home_screen.dart
│       ├── add_image_screen.dart
│       ├── camera_screen.dart
│       ├── crop_screen.dart
│       ├── resemblance_add_image_screen.dart
│       ├── ad_loading_screen.dart
│       ├── scanning_screen.dart
│       ├── result_screen.dart
│       ├── history_screen.dart
│       ├── saved_results_screen.dart
│       ├── profile_screen.dart
│       ├── profile_information_screen.dart
│       ├── settings_screen.dart
│       ├── change_password_screen.dart
│       ├── security_settings_screen.dart
│       ├── notifications_settings_screen.dart
│       ├── language_settings_screen.dart
│       ├── date_time_screen.dart
│       ├── theme_settings_screen.dart
│       ├── paywall_screen.dart
│       ├── privacy_policy_screen.dart
│       ├── terms_of_service_screen.dart
│       ├── about_app_screen.dart
│       └── widgets/
│           ├── common_widgets.dart      # Reusable buttons, badges, dialogs, custom painters
│           └── legal_page_widgets.dart  # Formatted legal text sections
├── supabase/
│   └── schema.sql             # Production SQL schema, RLS policies, triggers, constraints
├── test/
│   ├── fixtures/              # JSON test fixtures
│   ├── unit/                  # Unit tests (models, usecases, repositories, security)
│   ├── widget/                # Widget tests (splash, home, results, buttons)
│   └── integration/           # Integration tests (app flow, state changes, analysis pipeline)
├── pubspec.yaml               # Flutter package configuration & asset registry
├── README.md                  # Master project documentation
├── REMAINING.md               # Production checklist & deployment tracker
└── FINAL_TESTING.md           # Comprehensive testing audit & QA report
```

---

## 🗺️ 31 Screens Directory & Routing

| # | Screen File | Route Path | Purpose |
| :-: | :--- | :--- | :--- |
| 1 | `splash_screen.dart` | `/` | Cold start splash with custom grid canvas & seamless native handoff |
| 2 | `onboarding_screen.dart` | `/onboarding` | 3-step interactive onboarding with animated scanline frame |
| 3 | `terms_acceptance_screen.dart` | `/terms-acceptance` | Mandatory Terms & Privacy agreement screen |
| 4 | `login_screen.dart` | `/login` | Email/password login & Social Sign-In buttons |
| 5 | `signup_screen.dart` | `/signup` | User registration with input sanitization |
| 6 | `forgot_password_screen.dart` | `/forgot-password` | Password recovery via email reset link |
| 7 | `check_email_screen.dart` | `/check-email` | Email verification wait screen with resend timer |
| 8 | `set_new_password_screen.dart` | `/set-new-password` | Set new password screen from deep link token |
| 9 | `home_screen.dart` | `/home` | Main dashboard with 6 feature cards, hero banner, Pro crown |
| 10 | `add_image_screen.dart` | `/add-image` | Single photo selection (Camera / Gallery / Samples) |
| 11 | `camera_screen.dart` | `/camera` | Fullscreen live camera capture with face alignment guides |
| 12 | `crop_screen.dart` | `/crop` | Aspect ratio cropping & rotate tool via uCrop |
| 13 | `resemblance_add_image_screen.dart` | `/resemblance-add-image` | Dual photo selector for Person A & Person B comparison |
| 14 | `ad_loading_screen.dart` | `/ad-loading` | Interstitial rewarded ad player with 3s fallback timer |
| 15 | `scanning_screen.dart` | `/scanning` | Radar sweep animation, decoupled from network timeouts |
| 16 | `result_screen.dart` | `/result` | Modular cards displaying scores, similarity, and breakdowns |
| 17 | `history_screen.dart` | `/history` | Chronological scan log with search & date filters |
| 18 | `saved_results_screen.dart` | `/saved-results` | Bookmarked reports with quick offline recall |
| 19 | `profile_screen.dart` | `/profile` | User avatar, account details, and settings gateway |
| 20 | `profile_information_screen.dart` | `/profile-information` | Edit user display name and profile picture |
| 21 | `settings_screen.dart` | `/settings` | Central preferences menu |
| 22 | `change_password_screen.dart` | `/change-password` | In-app secure password update |
| 23 | `security_settings_screen.dart` | `/security-settings` | Biometric lock and security toggle settings |
| 24 | `notifications_settings_screen.dart` | `/notifications-settings` | Push & email notification preferences |
| 25 | `language_settings_screen.dart` | `/language-settings` | Multilingual interface selection |
| 26 | `date_time_screen.dart` | `/date-time` | Custom date formatting preference (`MM/dd/yyyy`) |
| 27 | `theme_settings_screen.dart` | `/theme-settings` | Light, Dark, or System mode selector |
| 28 | `paywall_screen.dart` | `/paywall` | Pro subscription upgrade plans & feature comparison |
| 29 | `privacy_policy_screen.dart` | `/privacy-policy` | Formatted privacy notice and data handling terms |
| 30 | `terms_of_service_screen.dart` | `/terms-of-service` | User terms of service and usage rights |
| 31 | `about_app_screen.dart` | `/about-app` | App version info, licenses, and acknowledgments |

---

## 🎨 Design System & UI Specs

The UI utilizes a modern, high-contrast dark/light design system:

- **Primary Colors**: Dark Teal (`#0D4F4A`), Vivid Teal (`#00BFA5`), Deep Teal (`#00897B`), Electric Blue (`#2979FF`).
- **Surface & Backgrounds**: OLED Dark (`#121212`), Light Surface (`#FFFFFF`), Soft Slate (`#F8FAFC`).
- **Typography**: Poppins (Regular 400, Medium 500, SemiBold 600, Bold 700).
- **Gradients**: Custom `adBackground`, `resultBanner`, and `scanRingSweep` sweep gradients.
- **Micro-Animations**: Custom painted corner brackets, animated radar scanline, and pulse effects.

---

## 🔒 Authentication & Security

### 1. Multi-Provider OAuth
- **Google Sign-In**: Native Google Sign-In SDK (`google_sign_in`) configured with SHA-1 fingerprint and OAuth Client ID.
- **Facebook Sign-In**: Native Meta SDK (`flutter_facebook_auth`) with App ID `1577817974005525`.
- **Apple Sign-In**: Native Apple Authentication on iOS / Web OAuth fallback.
- **Email/Password**: Secure Supabase Auth with custom deep linking (`aifacescanner://login-callback/`).

### 2. Database Security (Supabase PostgreSQL)
- **Parameterized Queries**: Zero SQL Injection vulnerability via PostgREST JSON payloads.
- **Row Level Security (RLS)**: Enforced across `profiles`, `scan_results`, and `usage_limits` (`auth.uid() = id`).
- **Privilege Escalation Protection**: Server-side trigger `prevent_is_pro_client_update` prevents free users from modifying `is_pro` status without `service_role`.
- **Search Path Hardening**: `SET search_path = public` on all `SECURITY DEFINER` functions.
- **Client-Side Input Sanitization**: [InputSanitizer](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/lib/utils/input_sanitizer.dart) strips HTML/XSS control characters and normalizes emails.

---

## ⚡ AI Inference & API Flow

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Flutter Mobile App
    participant AdMob as Google AdMob
    participant Backend as AI Backend / Edge Function
    participant DB as Supabase DB

    User->>App: Captures/Selects Face Image & Crop
    App->>App: Navigates to /ad-loading
    App->>Backend: Dispatches Multipart Image Payload in Background
    alt Free User
        App->>AdMob: Loads & Displays Rewarded Video Ad
        AdMob-->>App: Ad Completed / Skipped
    end
    App->>App: Navigates to /scanning (Progress Animation)
    Backend-->>App: Returns JSON Analysis Matrix
    App->>DB: Stores Scan Metadata in scan_results
    App->>User: Navigates to /result (Visual Score Cards)
```

---

## 🚀 Local Development & Setup

### Prerequisites
- **Flutter SDK**: `^3.12.2` or latest stable release.
- **Dart SDK**: `^3.5.0`
- **Android Studio** (with Android SDK 34+) or **Xcode** (for iOS).

### Setup Steps

1. **Clone the repository**:
   ```bash
   git clone https://github.com/your-org/ai_face_scanner_application.git
   cd ai_face_scanner_application
   ```

2. **Install Flutter packages**:
   ```bash
   flutter pub get
   ```

3. **Configure Environment Variables**:
   In `lib/config.dart` or via `--dart-define`:
   ```dart
   class SupabaseConfig {
     static const String url = 'https://xosybubbomfitothjckw.supabase.co';
     static const String publishableKey = 'sb_publishable_...';
   }
   ```

4. **Run Application**:
   ```bash
   # Run on connected Android device / emulator
   flutter run -d android

   # Run with specific environment
   flutter run --dart-define=APP_ENV=dev -d android
   ```

---

## 🧪 Testing & Quality Assurance

The project includes an automated test suite spanning unit, widget, and integration tests:

```bash
# Execute entire test suite (26 passing tests)
flutter test

# Run static code analysis (0 lint errors)
flutter analyze
```

### Test Suite Structure
- **Unit Tests (`test/unit/`)**: Data models serialization, domain scoring logic, input sanitizer security.
- **Widget Tests (`test/widget/`)**: SplashUI brand rendering, common buttons, error views, progress circles, result cards.
- **Integration Tests (`test/integration/`)**: State transitions, user profile upgrades, full scan report synthesis pipeline.

For detailed testing reports and QA checklists, consult [FINAL_TESTING.md](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/FINAL_TESTING.md).

---

## 📦 Build & Release Commands

### Android Per-ABI Release APKs (Optimized file size)
```bash
flutter build apk --release --split-per-abi
```
Generated APKs in `build/app/outputs/flutter-apk/`:
- `app-arm64-v8a-release.apk` (~30.5 MB) — **Target for 99% of modern Android devices**
- `app-armeabi-v7a-release.apk` (~28.3 MB) — 32-bit legacy devices
- `app-x86_64-release.apk` (~31.9 MB) — Emulators

### Production Android App Bundle (.aab) for Google Play Store
```bash
flutter build appbundle --release
```

### iOS Release Build
```bash
flutter build ipa --release
```

---

## 📄 Production Readiness & Documentation

- 📋 **Production Checklist & Remaining Tasks**: [REMAINING.md](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/REMAINING.md)
- 🧪 **Comprehensive QA & Testing Audit**: [FINAL_TESTING.md](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/FINAL_TESTING.md)
- 🛡️ **Supabase SQL Security Audit**: [SQL.REPORT.md](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/SQL.REPORT.md)
- 📊 **Database Schema**: [supabase/schema.sql](file:///c:/Users/hp/Downloads/Ai-Face_Scanner-main/Ai-Face_Scanner-main/supabase/schema.sql)
