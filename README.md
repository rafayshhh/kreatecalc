<p align="center"><img src="assets/brand/logo.png" width="144" alt="KreateCalc+ logo"></p>
<h1 align="center">KreateCalc+</h1>
<p align="center"><strong>More than a calculator.</strong><br>By KreateKode · Created by RafayShhh</p>

[![License: MIT](https://img.shields.io/badge/License-MIT-teal.svg)](LICENSE)

A free, ad-free mathematical workspace with **200 registered tools**, scientific calculation, graphs, equation solving and function tables. Calculations and preferences live on your device; no account is required.

## Choose a workspace

| Task | Where to start |
| --- | --- |
| Evaluate `sin(30)` | Open the scientific calculator and choose degrees. The result should be `0.5`. |
| Explore a function | Graph `x²` to see its shape, then use the table to compare values at specific inputs. |
| Find an unknown | Use the equation solver and check the result by substitution. |
| Repeat a conversion | Search the tool directory for the unit converter and add it to favorites. |

The [tool registry](Documentation/TOOL_REGISTRY.md) covers the 200 directory entries. The scientific calculator, graph, solver and table are separate workspaces.

## Capabilities

- Scientific expression parser with precedence, degree/radian/gradian modes and fractions.
- Graphing, equation solving and tabular exploration.
- Mathematics (101), statistics (14), physics (14), engineering (14), chemistry (8), finance (22), everyday tools (5), date/time (15), developer tools (6), and a universal unit converter (1).
- Search, favorites, recent tools, local calculation history and optional user-initiated sharing.
- Light, dark, AMOLED and alternate color palettes.

Floating-point and numerical methods have limits. See [how the math engine is tested](Documentation/MATH_ENGINE.md) for details.

## Screenshots

These screenshots predate the KreateCalc+ rebrand. The current interface may look different.

<p><img src="docs/screenshots/screen_scientific.png" width="220" alt="Scientific calculator before rebranding"> <img src="docs/screenshots/screen_graphing.png" width="220" alt="Graph workspace before rebranding"> <img src="docs/screenshots/screen_tools_directory.png" width="220" alt="Tool directory before rebranding"></p>

## Platforms and installation

Android is the primary target; web is secondary. Apple, Linux and Windows files are preserved, but their existing runners are incomplete and are not claimed as verified release targets.

Historical APKs are in [GitHub Releases](https://github.com/rafayshhh/kreatecalc/releases). They predate this foundation. KreateCalc+ is **not yet published on Google Play**. Do not install unsigned validation artifacts as a production release.

## Develop

Use Flutter 3.50.0 / Dart 3.14.0, Android SDK 36 and the Java version required by the Android toolchain.

```sh
git clone https://github.com/rafayshhh/kreatecalc.git
cd kreatecalc
flutter pub get
flutter devices
flutter run -d chrome
```

For Android, start an emulator or connect a device and run `flutter run`. Use `flutter run -d <device-id>` if several targets are connected.

### Checks and release builds

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
flutter build appbundle --release
flutter build apk --release --split-per-abi
```

See [Android release preparation](Documentation/ANDROID_RELEASE.md) before distributing a build. No signing secrets are included.

## Architecture and contribution

`lib/app/` composes navigation and themes. `lib/core/` provides shared tokens and components. `lib/features/` separates domain calculations, state, persistence and presentation. Registry categories and extended tool specs retain stable IDs and routes.

Start with [documentation](Documentation/INDEX.md), [contribution guidelines](CONTRIBUTING.md), [agent instructions](AGENTS.md) and the [verified project status](Documentation/PROJECT_STATUS.md). Read the [privacy policy](Documentation/PRIVACY.md) and [security reporting policy](SECURITY.md).

## License

[MIT](LICENSE). The original enclosing project's license is preserved unchanged, including its copyright notice. KreateCalc+ is developed by **KreateKode**, created by **RafayShhh**.
