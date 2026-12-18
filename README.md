# WholeMarket

CS310 Mobile Application Development - Group 24

WholeMarket helps small retailers manage inventory, compare competitor prices and plan promotions to reduce product waste and improve pricing decisions.

## Core features

- Product and inventory management with stock quantities, costs and expiry dates
- Expiration date tracking and filtering
- Rules-based discount recommendations
- Manual competitor price comparison
- Seasonal promotion planning
- Dashboard with live inventory, active promotions and pricing summaries
- Email/password accounts, editable store profiles and saved theme preferences

## Technology and data

- Flutter and Dart
- Firebase Authentication (email/password)
- Cloud Firestore (`users/{uid}` profile documents)
- SQLite for products, categories, promotions and competitor observations
- Provider for shared app state; SharedPreferences for theme and inventory filters

The SQLite tables separate records by the Firebase UID. Store records persist on the device; they are not synced between devices. Existing anonymous Step 2 records are preserved by the migration but are not assigned to a signed-in account.

## Requirements

- Flutter 3.50.1 (Dart 3.14.0), the version used by the project's CI configuration
- Android Studio and an Android emulator (Android API 23 or newer)
- Internet access for Firebase Authentication and Firestore
- For iOS, macOS, Xcode and a separately registered iOS Firebase app

## Run the app

```bash
git clone https://github.com/HomerTheRoamer/WholeMarket-CS310.git
cd WholeMarket-CS310
flutter pub get
flutter devices
flutter run
```

Start an Android emulator or connect an Android device before running the last command. The application requires valid Firebase client configuration.

## Firebase setup

If the team has already committed its Firebase client configuration, no new Firebase project is necessary for grading. Otherwise:

1. Create a project in the [Firebase console](https://console.firebase.google.com/).
2. Enable Email/Password in Authentication > Sign-in method.
3. Create a Cloud Firestore database in production mode. Publish the contents of `firestore.rules` in its Rules tab.
4. Register an Android app with package name `com.example.wholemarket` and download `google-services.json` to `android/app/`.
5. From the project root, generate the Android Firebase options:

   ```bash
   python3 scripts/configure_firebase_android.py
   ```

   Alternatively, with Firebase CLI and FlutterFire CLI installed, run `firebase login` followed by `flutterfire configure --platforms=android`. For iOS, register the iOS app and configure both platforms using FlutterFire (`flutterfire configure --platforms=android,ios`).
6. Commit the actual generated `lib/firebase_options.dart` and Android `google-services.json` (plus iOS client configuration if configured). These are app identifiers, not service-account credentials.

Do not commit service account files, private keys, or the grading test account password. The test account details are provided in the submission PDF only. To deploy rules with Firebase CLI, use `firebase deploy --only firestore:rules --project YOUR_PROJECT_ID`.

## Data flow

The session gate uses Firebase's authentication stream. Each signed-in user's data providers are created with their UID and are disposed on logout. The dashboard, inventory, pricing and promotions share those providers. Services own access to SQLite and Firebase, while widgets render typed model objects. The profile document is loaded after sign-in and created on registration. Password recovery uses Firebase email links, and signed-in users can change their password after entering their current password.

## Checks

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --debug
```

The GitHub Actions workflow runs analysis, tests and the Android debug build. Live Firebase functionality is checked separately with the configured project and a real device/emulator.

## Group members

- Can Aksoy
- Zeynep Yağmur Demir
- Yasin Berkay Narin
