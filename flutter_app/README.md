# Student Innovation & Startup Collaboration App (Flutter)

Flutter conversion of your full-stack collaboration app with:

- Firebase Auth (email/password)
- Firestore real-time feeds (projects, chat, requests, notifications)
- Event/resource streams
- Role-based profile fields (Student, Mentor, Investor)
- Web (Chrome) + Android APK support

## Run on Web (Chrome)

```bash
cd flutter_app
flutter pub get
flutter run -d chrome
```

## Run on Android

```bash
cd flutter_app
flutter run -d android
```

## Build APK

```bash
cd flutter_app
flutter build apk --release
```

APK output:

- `flutter_app/build/app/outputs/flutter-apk/app-release.apk`

## Build Web

```bash
cd flutter_app
flutter build web --release
```

Web output:

- `flutter_app/build/web/`

## Firebase config location

Configured in:

- `lib/firebase/firebase_config.dart`

If needed, override keys without editing source:

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_API_KEY=YOUR_KEY \
  --dart-define=FIREBASE_AUTH_DOMAIN=YOUR_DOMAIN \
  --dart-define=FIREBASE_PROJECT_ID=YOUR_PROJECT_ID \
  --dart-define=FIREBASE_APP_ID=YOUR_APP_ID
```

## Firestore collections expected

- `users`
- `projects`
- `requests`
- `messages`
- `notifications`
- `events`
- `resources`
