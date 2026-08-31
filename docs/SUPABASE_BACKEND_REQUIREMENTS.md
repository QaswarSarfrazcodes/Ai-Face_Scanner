# Supabase Backend Integration — Requirements Draft

This document lists everything needed to connect Login/Signup/Forgot-Password/Email-Verification and the rest of the app's backend calls (history, saved results, usage limits, profile) to Supabase. Fill in each section and send it back — that's all I need to wire the real backend in.

## 0. Where the app stands today

- The app currently has **no real backend** — `lib/api_service.dart` is a Dio client pointed at `AppConfig.apiBaseUrl` (`http://localhost:8000` in dev), and every screen (login, signup, forgot-password, etc.) has its API call stubbed with a `// TODO(api_service)` comment. Nothing is actually being sent anywhere yet.
- Supabase is *already* used, but only for one thing: public **Storage** URLs for static app images (`lib/config.dart`'s `AssetConstants`, project ref `xosybubbomfitothjckw`). Auth and Database are not set up yet.
- So this is a from-scratch setup for Auth + Database, plus (optionally) migrating the storage bucket under the same project structure.

## 1. Important scope decision — please read first

Supabase gives you **Auth**, **Database (Postgres)**, and **Storage** out of the box. It does **not** run AI models. This app's 7 analysis features (Age, Gender, Celebrity Look-Alike, Face Shape, Face Resemblance, Facial Symmetry, Beauty Score) need actual face-analysis inference from somewhere.

**You need to tell me:** where will the AI analysis happen?

- (a) You already have (or are building) a separate AI backend/API for this — Supabase just handles auth/users/history, and that other service handles `/analyze/*`. → Give me that service's base URL and API contract.
- (b) You want the analysis done via a **Supabase Edge Function** that calls a third-party AI API (e.g. an existing face-analysis API, or a hosted model). → Tell me which third-party service, and give me its API key.
- (c) Analysis isn't ready yet — **wire up Auth + history/profile/usage only for now**, and leave `/analyze/*` stubbed as-is until you decide. (Recommended if you're not sure yet — this alone unblocks login/signup/profile/history, which is what you asked for.)

## 2. Supabase project credentials (required)

From your Supabase project dashboard → Settings → API:

| Item | Value |
|---|---|
| Project URL | e.g. `https://xxxxxxxx.supabase.co` |
| `anon` public API key | (safe to embed in the Flutter app) |
| `service_role` key | **only if** you want me to also write an admin script/seed data — normally NOT put in the app itself |

If you want to keep using the same Supabase project that already hosts `app-assets` storage (`xosybubbomfitothjckw`), just say so and I'll reuse that project ref — otherwise give me the new project's URL/key above.

## 3. Auth configuration (Supabase Dashboard → Authentication)

Please confirm/set these in your Supabase dashboard, and tell me what you chose:

- [ ] **Email/Password provider** — enabled (this is the main one, needed for Login/Signup).
- [ ] **Email confirmation** — do you want Supabase's built-in "confirm your email" flow, or should signup go straight to a logged-in state with no verification step? (The app's `check_email_screen.dart` is already built for a "we sent you a link" screen — I'll wire it to Supabase's confirmation email if you want that step.)
- [ ] **Redirect URLs** — for email confirmation / password reset links to open back into the app, I'll need a deep link scheme (e.g. `aifacescanner://` ) registered in Supabase Auth → URL Configuration. Tell me if you already have a custom URL scheme, or I'll set one up.
- [ ] **Email templates** — default Supabase templates are fine to start, or send me custom copy/branding if you want the confirmation/reset emails styled.
- [ ] **Password reset** — uses Supabase's `resetPasswordForEmail` — no extra setup needed beyond redirect URL above.
- [ ] **Social login (Google / Facebook / Apple)** — the Login/Signup screens already have Google/Facebook/Apple buttons in the UI, currently disabled (`// TODO(auth): hook up Google/Facebook/Apple sign-in SDK`). Do you want these turned on now, or leave email/password only for now?
  - If yes: for each provider you want, you'll need to create OAuth credentials (Google Cloud Console / Facebook Developer / Apple Developer) and give me the Client ID/Secret for each, then enable that provider in Supabase Auth → Providers.

## 4. Database schema (tables Supabase needs)

Based on what the app's screens already expect (from `lib/models.dart`), here's the schema I'll create — **let me know if you want anything added/changed** before I build it:

**`profiles`** (extends Supabase's built-in `auth.users`)
| column | type | notes |
|---|---|---|
| id | uuid | = auth.users.id |
| name | text | |
| avatar_url | text | nullable |
| is_pro | boolean | default false — subscription status |
| created_at | timestamptz | default now() |

**`scan_results`** (a completed analysis / history entry)
| column | type | notes |
|---|---|---|
| id | uuid | |
| user_id | uuid | → profiles.id |
| image_path | text | |
| scanned_at | timestamptz | |
| overall_score | float | |
| overall_label | text | |
| overall_summary | text | |
| age | jsonb | `{age, is_pending}` |
| gender | jsonb | `{gender, confidence}` |
| celebrity_match | jsonb | `{celebrity_name, similarity, image_url, verdict}` |
| face_shape | jsonb | `{shape, confidence}` |
| resemblance | jsonb | `{similarity, verdict}` |
| symmetry | jsonb | `{symmetry_score, verdict, is_pending}` |
| beauty_score | jsonb | `{score}` |
| is_saved | boolean | default false — powers "Saved Results" screen |

**`usage_limits`** (weekly per-feature usage, powers the free-tier cap)
| column | type | notes |
|---|---|---|
| user_id | uuid | |
| feature | text | e.g. `'beauty-score'` |
| count | int | |
| week_start | date | |

RLS (Row Level Security) will be turned on for all three tables so users can only read/write their own rows — standard Supabase practice, no action needed from you unless you want admin/staff access too (tell me if so).

## 5. Storage (photos)

- Confirmed already working: the public `app-assets` bucket for static app images.
- **New question:** should user-uploaded scan photos be stored in Supabase Storage at all, or are they only ever sent to the analysis backend and discarded (per the Privacy Policy I wrote, which currently says photos aren't retained beyond generating results, unless saved)? Tell me your preference:
  - (a) Never store user photos — only `scan_results` metadata is kept, photo is discarded after analysis.
  - (b) Store a thumbnail/copy in a **private** Supabase Storage bucket (`user-photos`) only when the user taps "Save Report", so History/Saved Results can show a real image.

## 6. Subscription / Paywall (related, optional right now)

The app has a paywall screen (`paywall_screen.dart`) with a "Upgrade to Pro" flow, but no real billing wired — this is a separate integration (Google Play Billing / Apple StoreKit, usually via `RevenueCat` or `in_app_purchase`) and is **not** a Supabase thing. Flag separately if/when you want this built — not required to make login/signup/backend work.

## 7. What I'll do on my side once I have the above

- [ ] Add `supabase_flutter` package to `pubspec.yaml`.
- [ ] Initialize Supabase in `main.dart` with your URL/anon key.
- [ ] Replace the stubbed calls in `login_screen.dart`, `signup_screen.dart`, `forgot_password_screen.dart`, `check_email_screen.dart` with real Supabase Auth calls.
- [ ] Rewrite `api_service.dart`'s auth methods to use Supabase Auth instead of the custom Dio `/auth/*` endpoints.
- [ ] Wire `history_screen.dart`, `saved_results_screen.dart`, `profile_screen.dart`, and usage-limit checks to the new `scan_results` / `usage_limits` tables.
- [ ] Leave `/analyze/*` (the actual AI calls) as-is until you answer Section 1, then wire those too.

---

## Quick checklist — what to send back

1. Supabase Project URL + anon key (new project, or reuse the existing `xosybubbomfitothjckw` one?)
2. Answer to Section 1 (where does AI analysis run — a/b/c)
3. Email confirmation: on or off for signup?
4. Social login: wire up now, or skip for now?
5. Photo storage: discard after analysis, or keep a copy on Save (Section 5, a/b)?
6. Any changes to the database schema in Section 4?
