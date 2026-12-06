# Release Signing Guide — Pk Rishta (`pk.biah.ads`)

Never commit `.jks`, `.keystore`, `key.properties`, or signing passwords to Git.

---

## 1. Generate an Android Upload Keystore

```bash
keytool -genkey -v \
  -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload
```

Store `upload-keystore.jks` and its passwords in a secure password manager. Back up your upload key; with Google Play App Signing enabled, Google manages the app signing key and you use this upload key to publish releases.

---

## 2. Local Signed Release Build

1. Copy `upload-keystore.jks` to `android/app/upload-keystore.jks` (ignored by `.gitignore`).
2. Create `android/key.properties` (also ignored by `.gitignore`):
   ```properties
   storePassword=YOUR_STORE_PASSWORD
   keyPassword=YOUR_KEY_PASSWORD
   keyAlias=upload
   storeFile=upload-keystore.jks
   ```
3. Build the Play-ready signed App Bundle:
   ```bash
   flutter clean
   flutter pub get
   flutter build appbundle --release
   ```
4. Output path:
   `build/app/outputs/bundle/release/app-release.aab`

If `android/key.properties` is absent, `android/app/build.gradle.kts` falls back to the Android debug key so local/CI compilation tests can run. **Debug-signed builds are rejected by Google Play Console.**

---

## 3. GitHub Actions CI Release Signing

In your GitHub repository, open **Settings -> Secrets and variables -> Actions** and add these four secrets:

| Secret Name | Value |
| :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | Base64 string of `upload-keystore.jks` (`base64 -w 0 upload-keystore.jks`) |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password (`storePassword`) |
| `ANDROID_KEY_PASSWORD` | Key password (`keyPassword`) |
| `ANDROID_KEY_ALIAS` | Key alias (e.g. `upload`) |

When all four secrets are set, `.github/workflows/android-build.yml` produces `pk-rishta-aab-release-signed` and `pk-rishta-apk-release-signed` artifacts and deletes the temporary keystore/properties files after the build step.
