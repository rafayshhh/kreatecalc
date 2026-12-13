# Testing

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
flutter build appbundle --release
```

`flutter test` runs unit and widget tests. `test/core/foundation_regression_test.dart` checks exact IDs, all 200 routes, corrupt-history preservation, repeatable migration and legacy palette restoration. Existing engine tests remain authoritative for covered mathematics. GitHub Actions repeats formatter, analyzer, tests and unsigned Android/web build verification without signing secrets.

Real-device acceptance still requires startup, launcher masks/themed icons, splash, back navigation, history/favorites persistence, theme changes, scientific operations and sharing. Test Android 16 edge-to-edge, a 16 KB runtime, large text, small phone, tablet and desktop web. Builds alone do not establish visual accessibility, smooth performance or page-size compatibility.

See [project status](PROJECT_STATUS.md) for actual results and limitations.
