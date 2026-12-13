# Project status — 2026-12-13

KreateCalc+ foundation is implemented; store publication and complete visual redesign are not complete.

| Area | Evidence / status |
|---|---|
| Baseline | Commit `24b3fdd`: 268 tests passed; static analysis clean; 249 Dart files required formatting. |
| Functional checks | 272 tests passed after foundation changes, including all 200 route matches, exact IDs, history corruption and migration, and palette persistence. Final source: all 272 tests passed. |
| Formatting / analysis | Full repository formatting normalized; analyzer reported no issues. |
| Web | Release build passed with local rendering resources; final visual corrections rebuilt successfully. |
| Android | API 36 configuration, original application ID, R8/resource shrinking and explicit unsigned validation. Unsigned AAB and three split APKs built successfully; final visual corrections rebuilt successfully. |
| Security | Staged scan found no credential signatures or private local paths. Generated machine files removed from tracking. Historical scan found no credential signatures; historical paths remain without history rewriting. |
| Dependencies | OSV batch query for 78 locked hosted Pub packages returned no known advisories. This is a database check, not a security guarantee. Unused generator/font dependencies removed; Cupertino font retained after a build warning exposed its implicit use. |
| Native alignment | Six libraries in the inherited APK passed ELF LOAD alignment inspection. All six new AAB libraries also pass ELF alignment; all three new APKs pass zipalign 16 KB checks. Device testing remains pending. |
| Devices / UI | No Pixel 8 connected. Interactive automation helpers timed out. An isolated headless browser rendered calculator and About screens without runtime exceptions. Real-device testing remains unverified. |
| Other platforms | Incomplete pre-existing native runners preserved; Windows/macOS icon assets prepared. Native builds on these platforms are unverified. |
| Phase 2 | Private source-level screen inventory and component audit in `.local/PHASE2_DESIGN_AUDIT.md`; visual captures and accessibility/performance measurements remain pending. |

The ignored local signing-properties file references a missing keystore. The project never substitutes a debug key for production signing. No Google Play upload occurred. Review [release gates](ANDROID_RELEASE.md) before distribution.

Vulnerability lookup methodology: [OSV API](https://google.github.io/osv.dev/api/). Current Play requirements are linked in the release guide. Do not describe this build as production-ready.

## Final artifact sizes (unsigned)

- `app-release.aab`: 153,421,262 bytes
- `app-arm64-v8a-release-unsigned.apk`: 181,348,997 bytes
- `app-armeabi-v7a-release-unsigned.apk`: 165,017,961 bytes
- `app-x86_64-release-unsigned.apk`: 178,847,367 bytes
