import '../../../domain/tool_definition.dart';
import 'math_tool_spec.dart';
import 'specs/algebra_specs.dart';
import 'specs/calculus_specs.dart';
import 'specs/geometry_specs.dart';
import 'specs/linear_algebra_specs.dart';
import 'specs/number_theory_specs.dart';
import 'specs/trig_specs.dart';

/// Aggregated registry of all 50 extended mathematics tools.
class ExtendedMathToolsCatalog {
  ExtendedMathToolsCatalog._();

  static final List<MathToolSpec> allSpecs = [
    ...linearAlgebraSpecs,
    ...algebraSpecs,
    ...geometrySpecs,
    ...numberTheorySpecs,
    ...trigSpecs,
    ...calculusSpecs,
  ];

  static final Map<String, MathToolSpec> _byId = {
    for (final s in allSpecs) s.id: s,
  };

  static MathToolSpec byId(String id) {
    final spec = _byId[id];
    if (spec == null) {
      throw ArgumentError('Unknown extended math tool id: $id');
    }
    return spec;
  }

  static List<ToolDefinition> toToolDefinitions() =>
      allSpecs.map((s) => s.toToolDefinition()).toList(growable: false);
}
