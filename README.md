# Pk Rishta (`pk.biah.ads`)

**Pk Rishta** is a native Flutter Android application for browsing and submitting short Pakistani matrimonial classified advertisements via the existing [Biah.pk](https://biah.pk) Rishta Classifieds REST API.

- **Application Name:** Pk Rishta
- **Android Application ID:** `pk.biah.ads`
- **Flutter Version:** `3.50.1` (stable channel, Dart `3.14.0`, released November 20, 2026)
- **Android SDK Targets:** `compileSdk = 36`, `targetSdk = 36` (Android 16), `minSdk = 24`
- **Backend:** Existing Biah.pk PHP REST API (`https://biah.pk/ads/api/v1/`)
- **Audience:** Adults 18+ only (no accounts/login, no Firebase, no AdMob/ads SDKs)

---

## Key Features

1. **Browse (`lib/screens/browse_screen.dart`)**
   - Newspaper-classified styled advertisement cards showing Ad ID, gender, age, marital status, city, ad text, posted/expiry dates, and remaining days.
   - Server-preserving ordering (no client-side ranking/reordering).
   - Pull-to-refresh and paginated Load More (`limit=20`, max `50`).
   - Filter bottom sheet (`City` loaded dynamically from `cities.php`, `Gender`, `Min Age`, `Max Age`, `Marital Status`) fetching only when **Apply Filters** or **Clear Filters** is tapped.
   - **Reveal Phone** button calling `POST reveal-phone.php` with `{"ad_id": ...}` only when explicitly pressed, followed by user-initiated **Open Dialer** (`tel:`) or **Copy**.
   - Local **Hide Ad** persisted on-device via `SharedPreferences` (honestly noting it does not remove ads from Biah.pk).
   - Honest **Report Ad** flow using `mailto:support@biah.pk` or `https://biah.pk/contact` because the v1 REST API does not expose a report submission endpoint.

2. **Post Ad (`lib/screens/post_ad_screen.dart`)**
   - Validated form (`ad_text` 1–300 chars with live remaining counter, dynamic `city` from `cities.php` with manual fallback when empty, `gender`, `age` 18–100, `marital_status`, `phone_number`, optional `contact_name`, optional `email`).
   - Explicit `phone_consent` checkbox required before submission.
   - Confirmation dialog before sending `POST submit.php`, duplicate-tap guard, and clear moderation notice after submission.

3. **More (`lib/screens/more_screen.dart`)**
   - Native Flutter informational screens for **About Pk Rishta**, **Privacy Policy**, **Terms and Conditions**, **Safety Guidelines**, and **Contact Biah.pk**, plus verified external links (`https://biah.pk/`, `/ads/about.php`, `/ads/safety.php`, `/privacy`, `/terms`, `/contact`), **Share App**, **Restore Hidden Ads**, and **App Version**.

---

## Project Structure

```text
pk_rishta/
├── .github/workflows/android-build.yml
├── .gitignore
├── .metadata
├── analysis_options.yaml
├── pubspec.yaml
├── README.md
├── docs/
│   ├── API_INTEGRATION.md
│   ├── GOOGLE_PLAY_CHECKLIST.md
│   └── RELEASE_SIGNING.md
├── assets/
│   ├── images/pk_rishta_mark.png
│   └── store/play_store_icon_512.png
├── android/
│   ├── build.gradle.kts
│   ├── gradle.properties
│   ├── settings.gradle.kts
│   ├── gradle/wrapper/gradle-wrapper.properties
│   └── app/
│       ├── build.gradle.kts
│       ├── proguard-rules.pro
│       └── src/main/...
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/...
│   ├── models/...
│   ├── services/...
│   ├── widgets/...
│   └── screens/...
└── test/
    ├── models/rishta_models_test.dart
    ├── services/rishta_api_service_test.dart
    ├── utils/validators_test.dart
    └── widgets/pk_rishta_app_test.dart
```

---

## Local Build Instructions

### Prerequisites
- Flutter SDK `3.50.1` (`stable` channel, Dart `3.14.0`)
- Java JDK `17`
- Android SDK Platform `36` (`compileSdk 36` / `targetSdk 36`) and Build-Tools `36.0.0`
- Gradle `9.5.0` (if `android/gradlew` is not yet generated locally)

### Setup & Run
```bash
# 1. Bootstrap Android Gradle wrapper if gradle-wrapper.jar is absent
cd android && gradle wrapper --gradle-version 9.5.0 && cd ..

# 2. Fetch dependencies
flutter pub get

# 3. Verify formatting, lints, and tests
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test

# 4. Run on a connected Android device or emulator
flutter run

# 5. Build APK / AAB (see docs/RELEASE_SIGNING.md for Play Store signing)
flutter build apk --release
flutter build appbundle --release
```

---

## Additional Documentation

- [API Integration & Empirical Verification](docs/API_INTEGRATION.md)
- [Android Release Signing Guide](docs/RELEASE_SIGNING.md)
- [Google Play Console Preparation Checklist](docs/GOOGLE_PLAY_CHECKLIST.md)
