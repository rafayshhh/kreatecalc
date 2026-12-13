# Mathematical engines

The scientific parser/evaluator is `lib/features/calculator/domain/math_engine.dart`; functions are in `functions_registry.dart`, equation solving in `equation_solver_engine.dart`, output formatting in `smart_formatter.dart`. Graph and table presentation reuse expression evaluation. Domain engines under `features/tools/*/domain/` handle category calculations; unit definitions and conversions live under `unit_converter/`.

Existing tests cover precedence, trigonometric modes/asymptotes, fractions, domain failures, equation behavior, finance, physics, chemistry, statistics, numerical algorithms and unit conversion. See `test/features/calculator/` and `test/features/tools/`. These are finite regression samples, not a proof of all 200 tools.

Use tolerance-based comparisons for floating-point results. Explicitly test division by zero, undefined values, overflow/underflow and invalid inputs when changing an engine. Numerical roots/integration/derivatives require convergence and domain safeguards. Significant-figure and uncertainty behavior is not a universal system-wide contract yet. Keep exact integer/rational methods where existing tools provide them. Never silently turn non-finite outputs into plausible results.
