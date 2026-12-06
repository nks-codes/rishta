# Google Play Console Preparation Checklist — Pk Rishta (`pk.biah.ads`)

> Note: Implementing these screens and declarations prepares the app for review, but final Play Store approval depends on Google Play review, store listing accuracy, and Play Console policy declarations.

---

## 1. Technical & SDK Compliance (Verified in Project Config)
- **Application ID:** `pk.biah.ads` (`android/app/build.gradle.kts`)
- **Target & Compile SDK:** Android 16 / API Level `36` (meets Google Play's August 31, 2026 requirement for new apps and updates)
- **Minimum SDK:** API Level `24` (Android 7.0+)
- **Permissions (`AndroidManifest.xml`):** Only `INTERNET` and `ACCESS_NETWORK_STATE`. No Contacts, SMS, Call Logs, Location, Camera, Microphone, or Storage permissions.
- **Cleartext Traffic:** Disabled (`android:usesCleartextTraffic="false"`); all API and policy URLs use HTTPS.
- **Edge-to-Edge & Predictive Back:** `SafeArea` applied across screens and modal sheets; `android:enableOnBackInvokedCallback="true"` enabled.
- **Adaptive Launcher Icon & Splash:** Configured under `res/mipmap-anydpi-v26/`, `res/mipmap-*`, and `res/values-v31/styles.xml`. Play Store `512x512` icon available at `assets/store/play_store_icon_512.png`.

---

## 2. Target Audience & Content Rating
- **Target Age Group:** `18 and over` ONLY. Do **not** select children or mixed-age audiences in Play Console.
- **Matrimonial / User-Generated Content Disclosures:**
  - Disclose that users can submit short text matrimonial classifieds and contact phone numbers (moderated before publication on Biah.pk).
  - Highlight in-app **Report Ad** and **Hide Ad** controls plus Biah.pk moderation (`support@biah.pk`).
- **Account Deletion:** Not applicable because the app has no user account creation or login.

---

## 3. Data Safety Form Guidance (Verify Against Biah.pk Server Logs)
- **Data collected/transmitted by user action (Post Ad):**
  - Advertisement text, city, gender, age, marital status, phone number, optional contact name, optional email — transmitted over HTTPS to `https://biah.pk/ads/api/v1/submit.php` solely for classifieds moderation, publication, and optional expiry notices.
- **Device/on-device storage:**
  - Hidden ad IDs stored locally in Android `SharedPreferences` (never transmitted to a server).
- **Third-party SDKs:** None (no Firebase, no AdMob, no analytics SDKs).
- **Ads Declaration in Play Console:** Select **No, my app does not contain ads** (unless advertising SDKs are explicitly added in a future release).

---

## 4. Store Listing Assets & URLs Still Required Before Publishing
1. **Production Upload Keystore:** Generate `upload-keystore.jks` and configure GitHub Secrets to produce a release-signed AAB (`docs/RELEASE_SIGNING.md`).
2. **Feature Graphic (`1024 x 500` PNG/JPEG)** and **Phone Screenshots** (minimum 2 screenshots captured from a real Android emulator/device running `Pk Rishta`).
3. **Privacy Policy URL in Play Console:** `https://biah.pk/privacy` (verified HTTP 200).
4. **Developer Contact Email:** `support@biah.pk` (or publisher Google Play Console email).
5. **Short Description (<=80 chars) & Full Description** clearly stating 18+ Pakistani matrimonial classifieds by Biah.pk, with no misleading promises.
6. **Live End-to-End QA:** Run on a physical Android device or emulator against live `biah.pk` endpoints once approved ads are present in the backend database to test real pagination and `reveal-phone.php` positive responses.
