# Project Atlas — Play Store release checklist

This guide keeps production secrets and Android signing keys out of Git.

## 1. Set ATLAS_JWT_SECRET in Railway

The backend reads `ATLAS_JWT_SECRET` from its environment. Generate a fresh random value on your own computer. Do not use the example below as a secret and do not paste the generated value into GitHub, source code, or chat.

### Windows PowerShell

Open PowerShell and run:

```powershell
$bytes = New-Object byte[] 32
$rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$secret = [Convert]::ToBase64String($bytes)
$rng.Dispose()
$secret
```

Copy the long value printed by the last line.

### Add it to Railway

1. Sign in to Railway.
2. Open the Project Atlas project.
3. Select the service that runs the Spring Boot backend (not PostgreSQL).
4. Open the **Variables** tab.
5. Choose **New Variable**.
6. Set the name to exactly `ATLAS_JWT_SECRET`.
7. Paste the generated value as the variable value. Do not add quotation marks or spaces.
8. Save/add the variable. Railway may automatically redeploy; if it does not, trigger a deployment of the backend service.
9. Open the backend deployment logs and confirm the application starts successfully.

Keep the existing `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD` variables. Do not replace them.

**Important:** changing the JWT secret invalidates tokens signed with the old secret, so users may need to sign in again. Generate it once for production and keep it safe.

## 2. Android upload keystore

The release Gradle configuration now refuses to build a release if signing is missing. It will never silently sign a Play Store build with the debug key.

If you already uploaded an app to Google Play, use the same upload keystore as before. Do not create a replacement unless you have confirmed that Google Play App Signing and your upload-key reset situation allow it.

The expected local files are:

- `frontend/android/key.properties`
- Your private `.jks` or `.keystore` file

Both are ignored by Git. Never commit or send them to anyone.

Create `frontend/android/key.properties` on your computer with these entries (replace the example values locally):

```properties
storePassword=YOUR_KEYSTORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=YOUR_KEY_ALIAS
storeFile=YOUR_KEYSTORE_FILE_PATH
```

For example, if the keystore is saved at `frontend/android/app/upload-keystore.jks`, set:

```properties
storeFile=app/upload-keystore.jks
```

The path is relative to the `frontend/android` folder's app module. Keep the file private.

## 3. Build the Android App Bundle

From the repository's `frontend` folder, run:

```powershell
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build appbundle --release
```

The Play Store bundle should be created at:

```text
frontend/build/app/outputs/bundle/release/app-release.aab
```

If the release build says signing is missing, stop and configure the original upload keystore. Do not work around this by using the debug key.

## 4. Before uploading

- Confirm the Play Console app uses application ID `com.projectatlas.project_atlas`.
- Check the current Play Console version code and increase the Flutter version in `frontend/pubspec.yaml` (for example, `1.0.0+2`) only when that code is unused.
- Test registration, login, logout, data creation, and account-to-account data isolation against the production backend.
- Complete the Play Console privacy policy, Data Safety, account deletion, financial features, store listing, and testing requirements.
- Back up the production database before any schema or legacy-data migration.

## 5. Keep secrets out of Git

Never commit `ATLAS_JWT_SECRET`, database passwords, `key.properties`, or the upload keystore. The repository's `frontend/.gitignore` already excludes `key.properties` and keystore files.
