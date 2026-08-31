# Luxand Removal Detail Prompt

## Purpose

Use this prompt to remove the temporary Luxand integration from the Flutter application before final deployment.

The final application must use the FastAPI backend for all six Home screen purposes. Luxand was used only for temporary testing and must not remain as a runtime dependency, fallback provider, credential source, endpoint, or hidden code path.

## Important Security Requirement

The Luxand token was exposed in chat and source-related documentation. Treat it as compromised.

Before final deployment:

1. Revoke the exposed Luxand token in the Luxand dashboard.
2. Generate a new token only if Luxand is still needed for a separate development project.
3. Do not place any Luxand token in Flutter source code, assets, Git history, APK files, release `--dart-define` values, logs, screenshots, or documentation intended for deployment.
4. Do not place the six FastAPI model-provider keys in Flutter source, an APK, or release `--dart-define` values.
5. Keep all final provider keys only on the FastAPI server, using server environment variables or a secrets manager.

## Copyable Implementation Prompt

> Remove the temporary Luxand integration from this Flutter project completely and prepare the app for final FastAPI deployment.
>
> Preserve the six Home screen purposes and their FastAPI behavior:
>
> - Celebrity Look-Alike
> - Facial Symmetry
> - Age and Gender
> - Face Resemblance
> - Face Shape
> - Beauty Score
>
> Luxand must not be called in production or remain available through a hidden fallback. The FastAPI backend must become the only analysis provider used by the Flutter app.
>
> ### Required code changes
>
> 1. Search the entire workspace for all Luxand references, including case variations:
>
>    ```text
>    Luxand
>    luxand
>    LUXAND_API_TOKEN
>    USE_LUXAND_TEST
>    api.luxand.cloud
>    detectEndpoint
>    similarityEndpoint
>    ```
>
> 2. In `lib/config.dart`, remove the complete `LuxandConfig` class, including:
>
>    - `apiToken`
>    - `useForTesting`
>    - `baseUrl`
>    - `detectEndpoint`
>    - `similarityEndpoint`
>    - any Luxand token default value
>
> 3. In `lib/api_service.dart`, remove:
>
>    - the direct Luxand Dio client if it is used only for Luxand;
>    - direct calls to `/photo/detect`;
>    - direct calls to `/photo/similarity`;
>    - Luxand request headers such as `token`;
>    - Luxand-specific response parsing;
>    - `NoFaceDetectedException` if it is used only by Luxand, or replace it with a provider-neutral `NoFaceDetectedException` if the FastAPI contract still needs it;
>    - all `USE_LUXAND_TEST` branches;
>    - all comments describing Luxand as an active application provider.
>
> 4. Make `analyzeAll()` use FastAPI for all required values. Do not allow a Luxand result to populate age, gender, or resemblance.
>
> 5. Preserve the FastAPI endpoint mapping unless the backend contract explicitly changes it:
>
>    ```text
>    POST /analyze/celebrity-look-alike
>    POST /analyze/facial-symmetry
>    POST /analyze/age
>    POST /analyze/gender
>    POST /analyze/face-resemblance
>    POST /analyze/face-shape
>    POST /analyze/beauty-score
>    ```
>
> 6. Keep the two-image requirement for Face Resemblance. The FastAPI request must receive both images using the backend-approved field names, currently documented in the client as:
>
>    ```text
>    image_a
>    image_b
>    ```
>
> 7. Decide whether the production contract is:
>
>    - one selected-feature request;
>    - one full-scan request; or
>    - a job-based request with an analysis ID.
>
>    Implement the chosen contract consistently. Do not leave the old seven-request behavior accidentally mixed with a new full-scan endpoint.
>
> 8. Remove any Luxand-specific imports, comments, constants, tests, fixtures, and documentation references that are no longer accurate.
>
> 9. Do not remove unrelated packages such as `dio`, `flutter_secure_storage`, `hive_flutter`, or `supabase_flutter` unless a separate dependency audit proves they are unused. Luxand removal should be narrow and should not break authentication, storage, routing, or local report saving.
>
> ### Required configuration changes
>
> 1. Keep the backend URL configurable through compile-time configuration or a secure build configuration.
>
> 2. Do not use `localhost` in a physical-device or release build.
>
> 3. Use an emulator host alias such as `10.0.2.2` only for standard Android emulator testing.
>
> 4. Use the Windows computer LAN IP only for local physical-device testing, for example:
>
>    ```text
>    http://192.168.1.25:8000
>    ```
>
> 5. Use an HTTPS FastAPI staging or production URL for release testing.
>
> 6. Remove `LUXAND_API_TOKEN` and `USE_LUXAND_TEST` from all release commands and CI/CD configuration.
>
> 7. A final release command must look conceptually like this, without any provider keys:
>
>    ```powershell
>    flutter build apk --release `
>      --dart-define=APP_ENV=prod `
>      --dart-define=API_BASE_URL=https://api.example.com
>    ```
>
> ### Required behavior changes
>
> 1. The Flutter app must call FastAPI for the six final purposes.
>
> 2. The FastAPI server must call each model provider using server-side credentials.
>
> 3. The Flutter app must never know or receive the six model-provider API keys.
>
> 4. Model-provider failures must return safe, structured FastAPI errors. Do not silently substitute Luxand or fabricated fallback values in production.
>
> 5. A no-face response must be represented by a provider-neutral error or a documented result state.
>
> 6. The app must not remain visually stuck at 90% forever. Keep a bounded timeout and show a user-safe error with Retry when FastAPI fails.
>
> 7. Replace fake numeric progress with named stages or an indeterminate progress indicator unless the FastAPI backend provides real progress.
>
> 8. Keep successful `ScanReport` creation and navigation to `/result` working after Luxand removal.
>
> ### Required FastAPI contract checks
>
> Confirm every FastAPI route defines:
>
> - exact HTTP method and path;
> - authentication requirements;
> - multipart field names;
> - supported JPG, PNG, and BMP formats;
> - maximum upload size;
> - timeout behavior;
> - success response JSON;
> - no-face response;
> - invalid-image response;
> - unauthorized response;
> - rate-limit response;
> - model-provider failure response;
> - request or correlation ID.
>
> The response must match the Flutter model factories exactly. For example:
>
> ```json
> {"score": 4.2}
> ```
>
> ```json
> {"shape": "Oval", "confidence": 0.85}
> ```
>
> ```json
> {"gender": "Female", "confidence": 0.95}
> ```
>
> Do not return raw provider responses unless the Flutter client is intentionally written to parse them.
>
> ## Verification Checklist
>
> ### Source verification
>
> After implementation, search again and confirm these produce no active-code results:
>
> ```text
> Luxand
> luxand
> LUXAND_API_TOKEN
> USE_LUXAND_TEST
> api.luxand.cloud
> ```
>
> Historical documentation may mention that Luxand was removed, but no executable Flutter or Android code should reference it.
>
> ### Configuration verification
>
> - No Luxand token remains in Dart, YAML, JSON, Gradle, Android resources, iOS resources, CI, or local release scripts.
> - No six-model provider key remains in Flutter code or build arguments.
> - Release configuration uses HTTPS.
> - Physical-device testing uses a reachable FastAPI host.
> - FastAPI binds to `0.0.0.0` for LAN testing when appropriate.
> - Windows Firewall permits the local development port when appropriate.
>
> ### Runtime verification
>
> Test each Home feature separately:
>
> 1. Celebrity Look-Alike
> 2. Facial Symmetry
> 3. Age and Gender
> 4. Face Resemblance with two images
> 5. Face Shape
> 6. Beauty Score
>
> For every feature verify:
>
> - the request reaches FastAPI;
> - the correct route is called;
> - the correct image field is received;
> - the correct server-side model key is selected;
> - the model provider returns a valid result;
> - FastAPI normalizes the response;
> - Flutter parses the response;
> - `AsyncData<ScanReport>` is published;
> - the app navigates to the output screen;
> - the result card displays the returned value.
>
> ### Failure verification
>
> Test and confirm a visible bounded error for:
>
> - FastAPI unavailable;
> - wrong base URL;
> - invalid Supabase access token;
> - invalid image;
> - no face detected;
> - model provider timeout;
> - model provider unauthorized;
> - HTTP 404;
> - HTTP 422 multipart mismatch;
> - HTTP 429 rate limit;
> - malformed JSON;
> - analysis timeout.
>
> The user must see Retry or Back/Home. The user must not remain indefinitely at 90%.
>
> ## Required Tests
>
> Add or update tests for:
>
> 1. API service requests and multipart field names.
> 2. FastAPI success response parsing for all six purposes.
> 3. Face Resemblance two-image validation.
> 4. No-face and structured provider errors.
> 5. Network failure and timeout behavior.
> 6. Scanning provider success transition:
>
>    ```text
>    AsyncLoading -> AsyncData<ScanReport>
>    ```
>
> 7. Scanning provider failure transition:
>
>    ```text
>    AsyncLoading -> AsyncError
>    ```
>
> 8. Navigation from completed scanning to `/result`.
> 9. Retry after failed analysis.
> 10. Source scan proving no active Luxand references remain.
>
> ## Required Validation Commands
>
> Run from the Flutter project root:
>
> ```powershell
> flutter pub get
> flutter analyze
> flutter test
> flutter build apk --debug --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://api.example.com
> flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.com
> ```
>
> If a real staging URL is not available, do not claim that the end-to-end API test passed. Run static analysis and mocked tests, and clearly record that device/network validation remains pending.
>
> ## Completion Report Format
>
> When the removal is complete, report:
>
> 1. Every file changed.
> 2. Every Luxand symbol removed.
> 3. The final FastAPI route mapping.
> 4. The final request/response contract.
> 5. The environment/build commands used.
> 6. Tests run and their results.
> 7. Any remaining backend or deployment blockers.
> 8. Confirmation that the exposed Luxand token was revoked or rotated.
> 9. Confirmation that no provider keys are included in the APK or release build arguments.
>
> Do not claim Luxand removal or final FastAPI readiness until source search, tests, analyzer, and the appropriate build checks have passed.
