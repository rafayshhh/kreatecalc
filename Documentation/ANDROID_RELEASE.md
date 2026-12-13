# Android release preparation

- Application ID and namespace remain `com.kreatekode.kreate_calculator`.
- Display name: KreateCalc+. Version: 1.1.0, code 2; verify against Play Console's highest code before upload.
- Compile/target SDK: 36. Minimum SDK follows pinned Flutter 3.50.0 (24).
- R8/resource shrinking enabled. Native libraries use modern uncompressed packaging for aligned delivery. Use split APKs or AAB distribution rather than judging universal-APK size alone.
- No debug-signing fallback. Without `android/key.properties`, release artifacts are unsigned validation outputs. Copy the sanitized example locally and supply an externally stored upload key for distribution. Never commit or generate real credentials here.
- Android launcher, adaptive and API 33 monochrome resources, plus API 31 splash resources, are prepared. Android backup is disabled for local calculation privacy. Main release manifest adds no runtime permissions; inspect the merged manifest for every release.

```sh
flutter build appbundle --release
flutter build apk --release --split-per-abi
```

As checked on 2026-12-13, [Google Play's target API policy](https://support.google.com/googleplay/android-developer/answer/11926878) requires API 36 for new phone/tablet apps and updates. [Android's 16 KB guide](https://developer.android.com/guide/practices/page-sizes) requires both ELF and packaging alignment: inspect every native library, validate bundle alignment, and test on a 16 KB runtime. A successful build is insufficient evidence. Recheck official requirements on the actual submission date.

## Remaining release gates

Owner-controlled upload signing and Play Console setup; merged permission/Data Safety review; privacy-policy hosting; content rating/store listing; native alignment and 16 KB device validation; edge-to-edge/back/accessibility QA; performance measurements and pre-launch report. Do not upload or publish as part of foundation work.

The old universal release APK was 140,529,776 bytes, mostly compressed Flutter engines for three ABIs. The old debug APK was 1,466,033,852 bytes, mostly uncompressed engines and Vulkan validation. Mathematical tools were not removed to reduce size.

For explicit unsigned validation when a local signing file exists but its key is unavailable, run from `android/` with JDK 17:

```sh
./gradlew :app:bundleRelease -PunsignedRelease=true -Ptarget-platform=android-arm,android-arm64,android-x64
./gradlew :app:assembleRelease -PunsignedRelease=true -Ptarget-platform=android-arm,android-arm64,android-x64 -Psplit-per-abi=true
```

Use `gradlew.bat` on Windows. The environment-only override did not take effect on the validation host; the explicit Gradle property was verified. Do not distribute unsigned outputs.

Inspect native alignment with `python scripts/verify_native_alignment.py <artifact.aab>`. For an APK, also run the SDK's `zipalign -c -P 16 -v 4 <artifact.apk>`. This checks artifact structure, not runtime correctness.

The inherited AGP 9.1.1 / Kotlin 2.4.10 setup currently emits Flutter deprecation warnings. Migrate to built-in Kotlin and supported newer AGP before a future Flutter upgrade; this phase does not suppress those warnings or certify that migration.
