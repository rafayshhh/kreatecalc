# Tool registry

`lib/features/tools/data/tools_registry.dart` exposes an immutable aggregate of category lists in `data/categories/`. The 50 extended math tools remain in `math/presentation/extended/extended_math_tools_catalog.dart` and its six spec modules.

The aggregate contains 200 unique IDs and routes. The scientific, graph, equation and table workspaces are separate from that count. Identity lookup is exact and returns null for unknown IDs; human-friendly fuzzy search belongs only in `application/tool_search_engine.dart`.

To add a tool, implement/test a pure domain calculation, add its screen or extended spec, register metadata and a reachable route in `lib/app/router/tool_routes.dart`, and run registry/route tests. Preserve stored route compatibility. Do not delete similar finance/date tools without checking their actual routes and behavior.
