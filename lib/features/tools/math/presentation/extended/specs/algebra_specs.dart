import 'package:flutter/material.dart';

import '../../../../domain/tool_definition.dart';
import '../../../domain/algebra_polynomial_engine.dart';
import '../math_tool_spec.dart';

/// Group B: 8 Algebra & Polynomial Systems Tools (#9 - #16).
final List<MathToolSpec> algebraSpecs = [
  // 9. Cubic Equation Solver
  MathToolSpec(
    id: 'cubic_solver',
    title: 'Cubic Equation Solver',
    description: 'Solves ax³ + bx² + cx + d = 0 using Cardano & Vieta trigonometric formulas.',
    icon: Icons.show_chart_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['cubic', 'polynomial', 'cardano', 'roots', 'algebra'],
    formula: 'ax³ + bx² + cx + d = 0  (x = t - b/(3a))',
    fields: [
      MathFieldSpec.number(
        key: 'a',
        label: 'Coefficient a (x³)',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'b',
        label: 'Coefficient b (x²)',
        defaultValue: '-6',
      ),
      MathFieldSpec.number(
        key: 'c',
        label: 'Coefficient c (x)',
        defaultValue: '11',
      ),
      MathFieldSpec.number(key: 'd', label: 'Constant d', defaultValue: '-6'),
    ],
    presets: const [
      MathPreset('Roots 1, 2, 3', {'a': '1', 'b': '-6', 'c': '11', 'd': '-6'}),
      MathPreset('Complex Roots', {'a': '1', 'b': '0', 'c': '1', 'd': '-2'}),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.solveCubic(
        MathToolSpec.reqNum(v, 'a', 'a'),
        MathToolSpec.reqNum(v, 'b', 'b'),
        MathToolSpec.reqNum(v, 'c', 'c'),
        MathToolSpec.reqNum(v, 'd', 'd'),
      );
      final roots = res['roots'] as List<String>;
      return MathToolOutput(
        primaryLabel: res['rootType'] as String,
        primaryValue: roots.join(', '),
        stats: [
          MathStatItem('x₁', roots[0], highlighted: true),
          MathStatItem('x₂', roots[1]),
          MathStatItem('x₃', roots[2]),
          MathStatItem(
            'Depressed Δ',
            MathToolSpec.fmt(res['discriminant'] as double),
          ),
        ],
      );
    },
  ),

  // 10. Biquadratic Equation Solver
  MathToolSpec(
    id: 'biquadratic_solver',
    title: 'Biquadratic Equation Solver',
    description: 'Solves quartic equations of the form ax⁴ + bx² + c = 0 across real and complex roots.',
    icon: Icons.functions_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['biquadratic', 'quartic', 'polynomial', 'roots', 'complex'],
    formula: 'a(x²)² + b(x²) + c = 0',
    fields: [
      MathFieldSpec.number(
        key: 'a',
        label: 'Coefficient a (x⁴)',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'b',
        label: 'Coefficient b (x²)',
        defaultValue: '-5',
      ),
      MathFieldSpec.number(key: 'c', label: 'Constant c', defaultValue: '4'),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.solveBiquadratic(
        MathToolSpec.reqNum(v, 'a', 'a'),
        MathToolSpec.reqNum(v, 'b', 'b'),
        MathToolSpec.reqNum(v, 'c', 'c'),
      );
      return MathToolOutput(
        primaryLabel: '4 Roots of ax⁴ + bx² + c = 0',
        primaryValue: res['rootsFormatted'] as String,
        stats: [
          MathStatItem(
            'Inner Quadratic Δ',
            MathToolSpec.fmt(res['quadraticDiscriminant'] as double),
          ),
        ],
      );
    },
  ),

  // 11. Polynomial Synthetic Division
  MathToolSpec(
    id: 'synthetic_division',
    title: 'Polynomial Synthetic Division',
    description: 'Divides polynomial P(x) by binomial (x - c), yielding quotient Q(x) and remainder P(c).',
    icon: Icons.call_split_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: [
      'synthetic division',
      'polynomial',
      'remainder theorem',
      'factor theorem',
    ],
    formula: 'P(x) = (x - c) · Q(x) + R',
    fields: [
      MathFieldSpec.text(
        key: 'coeffs',
        label: 'Coefficients (highest power → constant)',
        defaultValue: '2, -6, 2, -4',
      ),
      MathFieldSpec.number(
        key: 'c',
        label: 'Divisor Root c in (x - c)',
        defaultValue: '3',
      ),
    ],
    compute: (v) {
      final coeffs = AlgebraPolynomialEngine.parseCoefficients(
        v['coeffs'] ?? '',
      );
      final c = MathToolSpec.reqNum(v, 'c', 'Divisor root c');
      final res = AlgebraPolynomialEngine.syntheticDivision(coeffs, c);
      final rem = res['remainder'] as double;
      final isFactor = res['isFactor'] as bool;
      return MathToolOutput(
        primaryLabel: 'Quotient Q(x)',
        primaryValue: res['quotientString'] as String,
        secondaryLabel: 'Remainder P(${MathToolSpec.fmt(c)})',
        secondaryValue: MathToolSpec.fmt(rem),
        stats: [
          MathStatItem(
            '(x - ${MathToolSpec.fmt(c)}) Factor?',
            isFactor ? 'Yes (Remainder = 0)' : 'No (Remainder ≠ 0)',
          ),
        ],
      );
    },
  ),

  // 12. Complete the Square (Vertex Form)
  MathToolSpec(
    id: 'completing_the_square',
    title: 'Complete the Square (Vertex Form)',
    description:
        'Rewrites ax² + bx + c into canonical vertex form a(x - h)² + k.',
    icon: Icons.crop_square_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['complete the square', 'vertex form', 'parabola', 'quadratic'],
    formula: 'ax² + bx + c = a(x - h)² + k',
    fields: [
      MathFieldSpec.number(key: 'a', label: 'Coefficient a', defaultValue: '2'),
      MathFieldSpec.number(
        key: 'b',
        label: 'Coefficient b',
        defaultValue: '-8',
      ),
      MathFieldSpec.number(key: 'c', label: 'Constant c', defaultValue: '11'),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.completeTheSquare(
        MathToolSpec.reqNum(v, 'a', 'a'),
        MathToolSpec.reqNum(v, 'b', 'b'),
        MathToolSpec.reqNum(v, 'c', 'c'),
      );
      return MathToolOutput(
        primaryLabel: 'Vertex Form',
        primaryValue: res['vertexForm'] as String,
        secondaryLabel: 'Vertex (h, k)',
        secondaryValue:
            '(${MathToolSpec.fmt(res['h'] as double)}, ${MathToolSpec.fmt(res['k'] as double)})',
        stats: [
          MathStatItem('Axis of Symmetry', res['axisOfSymmetry'] as String),
          MathStatItem(
            res['extremaType'] as String,
            MathToolSpec.fmt(res['extremaValue'] as double),
            highlighted: true,
          ),
        ],
      );
    },
  ),

  // 13. Partial Fraction Decomposition
  MathToolSpec(
    id: 'partial_fractions',
    title: 'Partial Fraction Decomposition',
    description: 'Decomposes (Px + Q) / ((x - r₁)(x - r₂)) into sum of elementary rational fractions.',
    icon: Icons.alt_route_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: [
      'partial fractions',
      'rational',
      'algebra',
      'calculus integration',
    ],
    formula: '(Px + Q) / [(x - r₁)(x - r₂)] = A/(x - r₁) + B/(x - r₂)',
    fields: [
      MathFieldSpec.number(
        key: 'p',
        label: 'Numerator P (x coeff)',
        defaultValue: '5',
      ),
      MathFieldSpec.number(
        key: 'q',
        label: 'Numerator Q (constant)',
        defaultValue: '-1',
      ),
      MathFieldSpec.number(
        key: 'r1',
        label: 'Denominator Root r₁',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'r2',
        label: 'Denominator Root r₂',
        defaultValue: '-2',
      ),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.partialFractionsLinear(
        MathToolSpec.reqNum(v, 'p', 'P'),
        MathToolSpec.reqNum(v, 'q', 'Q'),
        MathToolSpec.reqNum(v, 'r1', 'r₁'),
        MathToolSpec.reqNum(v, 'r2', 'r₂'),
      );
      return MathToolOutput(
        primaryLabel: 'Partial Fraction Expansion',
        primaryValue: res['decomposition'] as String,
        stats: [
          MathStatItem(
            'Coefficient A',
            MathToolSpec.fmt(res['A'] as double),
            highlighted: true,
          ),
          MathStatItem(
            'Coefficient B',
            MathToolSpec.fmt(res['B'] as double),
            highlighted: true,
          ),
          MathStatItem(
            'Root Multiplicity',
            (res['isRepeated'] as bool)
                ? 'Repeated Root (r₁ = r₂)'
                : 'Distinct Linear Roots',
          ),
        ],
      );
    },
  ),

  // 14. Absolute Value Equation & Inequality
  MathToolSpec(
    id: 'absolute_value_equation',
    title: 'Absolute Value Equation & Inequality',
    description: 'Solves |ax + b| = c, < c, ≤ c, > c, or ≥ c with interval solution output.',
    icon: Icons.vertical_align_center_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['absolute value', 'inequality', 'interval notation', 'equation'],
    formula: '|ax + b| <op> c',
    fields: [
      MathFieldSpec.choice(
        key: 'op',
        label: 'Relation Operator',
        defaultValue: '<=',
        choices: const [
          MathFieldChoice('=', '='),
          MathFieldChoice('<', '<'),
          MathFieldChoice('<=', '≤'),
          MathFieldChoice('>', '>'),
          MathFieldChoice('>=', '≥'),
        ],
      ),
      MathFieldSpec.number(key: 'a', label: 'Coefficient a', defaultValue: '2'),
      MathFieldSpec.number(key: 'b', label: 'Constant b', defaultValue: '-4'),
      MathFieldSpec.number(
        key: 'c',
        label: 'Right-Hand Value c',
        defaultValue: '6',
      ),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.solveAbsoluteValue(
        a: MathToolSpec.reqNum(v, 'a', 'a'),
        b: MathToolSpec.reqNum(v, 'b', 'b'),
        c: MathToolSpec.reqNum(v, 'c', 'c'),
        op: v['op'] ?? '=',
      );
      return MathToolOutput(
        primaryLabel: 'Solution Set',
        primaryValue: res['intervalString'] as String,
        secondaryLabel: 'Feasibility',
        secondaryValue: (res['hasSolution'] as bool)
            ? 'Non-Empty Solution Set'
            : 'No Real Solutions (Empty Set)',
      );
    },
  ),

  // 15. Exponential & Log Equation Solver
  MathToolSpec(
    id: 'logarithmic_equations',
    title: 'Exponential & Log Equation Solver',
    description: 'Solves exponential equations a·b^(kx) = c and logarithmic equations log_b(ax + c) = d.',
    icon: Icons.trending_up_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['exponential', 'logarithm', 'growth', 'solver', 'equation'],
    formula: 'a · b^(kx) = c  |  log_b(ax + c) = d',
    fields: [
      MathFieldSpec.choice(
        key: 'mode',
        label: 'Equation Family',
        defaultValue: 'exponential',
        choices: const [
          MathFieldChoice('exponential', 'Exponential'),
          MathFieldChoice('logarithmic', 'Logarithmic'),
        ],
      ),
      MathFieldSpec.number(
        key: 'a',
        label: 'Scale / Coeff a',
        defaultValue: '5',
      ),
      MathFieldSpec.number(
        key: 'b',
        label: 'Base b (> 0, ≠ 1)',
        defaultValue: '2',
      ),
      MathFieldSpec.number(
        key: 'kOrD',
        label: 'Exponent k / Target d',
        defaultValue: '1',
        dynamicLabel: (v) => v['mode'] == 'logarithmic'
            ? 'Right-Hand Target d'
            : 'Exponent Factor k',
      ),
      MathFieldSpec.number(
        key: 'c',
        label: 'Target c',
        defaultValue: '40',
        dynamicLabel: (v) =>
            v['mode'] == 'logarithmic' ? 'Inner Shift c' : 'Target Value c',
      ),
    ],
    compute: (v) {
      final mode = v['mode'] ?? 'exponential';
      final a = MathToolSpec.reqNum(v, 'a', 'a');
      final b = MathToolSpec.reqNum(v, 'b', 'Base b');
      final kOrD = MathToolSpec.reqNum(
        v,
        'kOrD',
        mode == 'logarithmic' ? 'd' : 'k',
      );
      final c = MathToolSpec.reqNum(v, 'c', 'c');
      final res = AlgebraPolynomialEngine.solveExpLog(
        mode: mode,
        a: a,
        b: b,
        c: c,
        kOrD: kOrD,
      );
      final x = res['x'] as double;
      return MathToolOutput(
        primaryLabel: 'Solution x',
        primaryValue: 'x = ${MathToolSpec.fmt(x)}',
        substitution: res['equation'] as String,
      );
    },
  ),

  // 16. De Moivre Powers & Complex Roots
  MathToolSpec(
    id: 'complex_polar_roots',
    title: 'De Moivre Powers & Complex Roots',
    description: 'Computes polar form r∠θ, power zⁿ, and all m principal complex roots z^(1/m).',
    icon: Icons.blur_circular_rounded,
    subcategory: ToolSubcategory.algebra,
    keywords: ['de moivre', 'complex', 'polar', 'nth roots', 'roots of unity'],
    formula: 'zⁿ = rⁿ(cos nθ + i sin nθ) | z^(1/m) = r^(1/m)e^(i(θ+2πk)/m)',
    fields: [
      MathFieldSpec.number(
        key: 'real',
        label: 'Real Part a',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'imag',
        label: 'Imaginary Part b',
        defaultValue: '1',
      ),
      MathFieldSpec.integer(
        key: 'powerN',
        label: 'Power Exponent n',
        defaultValue: '4',
      ),
      MathFieldSpec.integer(
        key: 'rootM',
        label: 'Root Degree m (1–12)',
        defaultValue: '3',
      ),
    ],
    compute: (v) {
      final res = AlgebraPolynomialEngine.deMoivrePowersAndRoots(
        real: MathToolSpec.reqNum(v, 'real', 'Real part'),
        imag: MathToolSpec.reqNum(v, 'imag', 'Imaginary part'),
        powerN: MathToolSpec.reqInt(v, 'powerN', 'Exponent n'),
        rootM: MathToolSpec.reqInt(v, 'rootM', 'Root degree m'),
      );
      return MathToolOutput(
        primaryLabel: 'Power zⁿ',
        primaryValue: res['powerComplex'] as String,
        secondaryLabel: 'Polar Form',
        secondaryValue:
            '${MathToolSpec.fmt(res['modulus'] as double)} ∠ ${MathToolSpec.fmt(res['argumentDeg'] as double)}°',
        details: 'Principal m-th Roots:\n${res['rootsSummary']}',
      );
    },
  ),
];
