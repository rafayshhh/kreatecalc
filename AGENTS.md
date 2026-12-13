# Repository instructions

KreateCalc+ is KreateKode's free, ad-free, offline-first mathematical workspace, created by RafayShhh. Android is primary; web is the runnable secondary target. Preserve other platform scaffolding.

- Stack: Flutter/Dart, Riverpod, GoRouter, Hive. Run commands from this repository root.
- Sources: `lib/main.dart` initializes persistence; `lib/app/router/` owns routes; `lib/features/*/domain/` owns calculations; providers coordinate state; presentation owns widgets. Domain engines must not depend on widgets, navigation or storage.
- Tool identity: `lib/features/tools/data/tools_registry.dart` aggregates category definitions. Extended tools use `math/presentation/extended/` specs. IDs and persisted routes are stable contracts. Never use fuzzy lookup for identity.
- Math: preserve precedence, angle modes, domain errors and precision. Add regression tests for demonstrated defects, including boundaries. Do not claim universal correctness from passing tests or silently coerce invalid inputs.
- Persistence: preserve Hive names, adapter IDs, history, favorites and preferences. Never delete or truncate unreadable databases as automatic recovery. Migrations must be repeatable and flush before removing old data.
- Design: use `core/constants/`, `core/theme/` and `app/theme/`. Semantic colors come from the active palette. Respect 48dp touch targets, text scaling, reduced motion and existing haptic preferences. No screen-wide redesign without task scope.
- Style: `dart format .`; avoid speculative layers, empty future modules and redundant dependencies. Keep engines pure and public APIs small.
- Quality: `flutter pub get`; `dart format --output=none --set-exit-if-changed .`; `flutter analyze`; `flutter test`. Build with `flutter build web --release --no-web-resources-cdn` and `flutter build appbundle --release` when supported. Release signing is local; unsigned builds are validation only.
- Security: never commit credentials, keystores, local paths, databases, screenshots containing personal data, internal plans or session logs. Keep local audits in `.local/`. Review staged diff before each commit/push; never print secret values. No history rewriting without approval.
- Git: inspect status, branches and remotes first. Preserve unique work. Use focused conventional commits; no model/provider/agent attribution. Push only verified changes. Never publish to stores without explicit authorization.
- Done: relevant regressions, analyzer, formatter and supported builds pass; limitations are explicit; documentation reflects actual implementation. Update `Documentation/PROJECT_STATUS.md` with evidence, never invented counts.
- Efficient work: search once, read targeted files, retain concise findings, avoid repeated inspection and broad rewrites. `Documentation/INDEX.md` is the documentation entry point.
