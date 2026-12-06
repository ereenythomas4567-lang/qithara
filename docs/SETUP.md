# QITHARA — Setup Guide

## 1. Prerequisites
- Flutter SDK 3.22+ (Dart 3.3+) — `flutter doctor` must pass for Android and/or iOS
- Android Studio / Xcode for platform tooling

## 2. Install

```bash
cd qithara
flutter pub get

# Generate android/ and ios/ platform folders (they are NOT committed;
# run this once after cloning):
flutter create . --org app.qithara --platforms android,ios
```

## 3. Platform permissions

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
<uses-permission android:name="android.permission.FOREGROUND_SERVICE"/>
<!-- inside <application> for background audio: -->
<service android:name="com.ryanheise.audioservice.AudioService"
         android:foregroundServiceType="mediaPlayback"
         android:exported="true">
  <intent-filter>
    <action android:name="android.media.browse.MediaBrowserService"/>
  </intent-filter>
</service>
<receiver android:name="com.ryanheise.audioservice.MediaButtonReceiver"
          android:exported="true">
  <intent-filter>
    <action android:name="android.intent.action.MEDIA_BUTTON"/>
  </intent-filter>
</receiver>
```
Also set the MainActivity to extend `AudioServiceActivity`
(`import com.ryanheise.audioservice.AudioServiceActivity;`) — required by
`just_audio_background` for lock-screen controls.

### iOS (`ios/Runner/Info.plist`)
```xml
<key>UIBackgroundModes</key>
<array><string>audio</string><string>fetch</string></array>
<key>NSAppTransportSecurity</key>
<dict><key>NSAllowsArbitraryLoads</key><false/></dict>
```
Serve media over HTTPS only.

## 4. Environment

Copy `.env.example` values into your run/build commands (see ENVIRONMENT.md):

```bash
flutter run \
  --dart-define=QITHARA_API_BASE_URL=https://api.qithara.example.com \
  --dart-define=QITHARA_FIREBASE_ENABLED=false \
  --dart-define=QITHARA_FLAVOR=dev
```

## 5. Build

```bash
# Android
flutter build apk --release --dart-define=...
flutter build appbundle --release --dart-define=...

# iOS
flutter build ios --release --dart-define=...
```

Signing: create `android/key.properties` (git-ignored) with your keystore
values; configure Xcode team for iOS. Never commit keystores or provisioning.

## 6. Run tests

```bash
flutter test
flutter analyze
```
