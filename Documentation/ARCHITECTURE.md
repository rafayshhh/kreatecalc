# Architecture

`main.dart` initializes Hive, legacy history migration and settings, then installs a history repository override in Riverpod. `app/router/app_router.dart` owns the four shell branches: calculator, tools, settings and history. `tool_routes.dart` owns existing tool routes. The desktop/web shell provides a wider layout. Calculator, equation, graph and table workspaces share pure engines under `features/calculator/domain/`.

Features contain domain engines, data repositories, Riverpod providers and widgets. Tool definitions are grouped under `features/tools/data/categories/`; the extended mathematical catalog already uses executable specs and a generic form screen. These are stable boundaries, not a new framework.

History is stored with manually maintained Hive adapters. Existing box names, adapter IDs and persisted routes remain unchanged. Failed history opens preserve bytes, fall back to session-only entries and show a recovery notice. Migration does not overwrite existing V2 IDs and flushes before deleting the legacy box.

## Future integration requirements — not implemented

| Feature | Integration point and constraints |
|---|---|
| Connected calculations | Pure domain results + stable tool IDs; introduce typed values/units, named variables and a dependency DAG with cycle detection before reactive recalculation. |
| Notebooks | New feature owning versioned block schemas for text, expressions, graphs, tables and tool state; repository abstraction and atomic local migrations. Reuse engines without importing screens. |
| Offline explanations | Domain result metadata for formula, variables, substitutions, intermediate steps, units and final answers; deterministic, tested explanations alongside engines. |
| Visual tools | Presentation adapters over pure engines; bounded computation, debounced updates, accessible textual equivalents and isolated expensive work. |
| Student workspace | Validated constants, unit metadata, significant figures and uncertainty rules; source references and domain tests. |
| Custom calculators | Parse through a restricted expression grammar, validate variables/units, cap resource use and version saved definitions. Never execute arbitrary source. |
| Natural-language calculations | Deterministic offline grammar converting to the existing expression model, explicit ambiguity handling and locale tests; no paid API dependency. |

No placeholder modules or speculative dependencies are added for these features.
