# Development

Use Flutter 3.50.0 (Dart 3.14.0). Run `flutter doctor -v` to confirm Android SDK 36 and Java availability. Windows plugin development may require Developer Mode for symlinks. Run from the directory containing `pubspec.yaml`.

```sh
flutter pub get
flutter run -d chrome
flutter run -d <android-device-id>
dart format .
flutter analyze
flutter test
```

The lockfile pins resolved dependencies. Do not blindly upgrade major versions. `dart run flutter_launcher_icons` regenerates Android/web/Windows icons from `assets/brand/logo.png`; macOS needs a complete asset-catalog directory. Keep the supplied transparent original outside bundled runtime assets. Do not generate signing credentials in the repository.

Apple/Linux/Windows runners were incomplete before this phase. Restore their platform scaffolding and verify on suitable hosts before claiming support. Do not change platform bundle IDs merely to change display names.
