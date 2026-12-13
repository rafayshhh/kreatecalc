import 'package:flutter/material.dart';

import '../../../../domain/tool_definition.dart';
import '../../../domain/calculus_numerical_engine.dart';
import '../math_tool_spec.dart';

/// Group F: 7 Calculus, Numerical Analysis & Series Tools (#44 - #50).
final List<MathToolSpec> calculusSpecs = [
  // 44. Curve Arc Length & Surface of Revolution
  MathToolSpec(
    id: 'arc_length_calculus',
    title: 'Curve Arc Length & Surface Area',
    description: 'Integrates arc length ∫ √(1 + (f′(x))²) dx and surface area of revolution about the x-axis.',
    icon: Icons.timeline_rounded,
    subcategory: ToolSubcategory.calculus,
    keywords: [
      'arc length',
      'surface of revolution',
      'calculus',
      'simpson integration',
    ],
    formula: 'L = ∫_a^b √(1 + [f′(x)]²) dx',
    fields: [
      MathFieldSpec.text(
        key: 'expr',
        label: 'Function f(x) (x in radians)',
        defaultValue: 'x^2',
      ),
      MathFieldSpec.number(key: 'a', label: 'Lower Bound a', defaultValue: '0'),
      MathFieldSpec.number(key: 'b', label: 'Upper Bound b', defaultValue: '2'),
    ],
    presets: const [
      MathPreset('Parabola x²', {'expr': 'x^2', 'a': '0', 'b': '2'}),
      MathPreset('Sine Wave sin(x)', {
        'expr': 'sin(x)',
        'a': '0',
        'b': '3.14159',
      }),
      MathPreset('Catenary cosh(x)', {'expr': 'cosh(x)', 'a': '-1', 'b': '1'}),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.curveArcLength(
        exprX: MathToolSpec.reqStr(v, 'expr', 'f(x)'),
        a: MathToolSpec.reqNum(v, 'a', 'Lower bound a'),
        b: MathToolSpec.reqNum(v, 'b', 'Upper bound b'),
      );
      return MathToolOutput(
        primaryLabel: 'Arc Length L',
        primaryValue: MathToolSpec.fmt(res['arcLength'] as double),
        secondaryLabel: 'Surface of Revolution (x-axis)',
        secondaryValue: MathToolSpec.fmt(res['surfaceOfRevolution'] as double),
        stats: [
          MathStatItem(
            'Straight Chord Distance',
            MathToolSpec.fmt(res['chordLength'] as double),
          ),
        ],
      );
    },
  ),

  // 45. Partial Derivatives & Gradient
  MathToolSpec(
    id: 'partial_derivatives',
    title: 'Partial Derivatives & Gradient ∇f',
    description: 'Evaluates numerical ∂f/∂x, ∂f/∂y, second partials, gradient ||∇f||, and directional derivative.',
    icon: Icons.alt_route_outlined,
    subcategory: ToolSubcategory.calculus,
    keywords: [
      'partial derivative',
      'gradient',
      'multivariable calculus',
      'hessian',
      'directional',
    ],
    formula: '∇f(x, y) = (∂f/∂x, ∂f/∂y)',
    fields: [
      MathFieldSpec.text(
        key: 'expr',
        label: 'Function f(x, y)',
        defaultValue: 'x^2 * y + sin(x)',
      ),
      MathFieldSpec.number(key: 'x', label: 'Point x₀', defaultValue: '2'),
      MathFieldSpec.number(key: 'y', label: 'Point y₀', defaultValue: '3'),
      MathFieldSpec.number(
        key: 'dx',
        label: 'Direction u_x',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'dy',
        label: 'Direction u_y',
        defaultValue: '0',
      ),
    ],
    presets: const [
      MathPreset('x²y + sin(x)', {
        'expr': 'x^2 * y + sin(x)',
        'x': '2',
        'y': '3',
      }),
      MathPreset('exp(-x^2 - y^2)', {
        'expr': 'exp(-x^2 - y^2)',
        'x': '1',
        'y': '1',
      }),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.partialDerivatives(
        exprXY: MathToolSpec.reqStr(v, 'expr', 'f(x, y)'),
        x: MathToolSpec.reqNum(v, 'x', 'x₀'),
        y: MathToolSpec.reqNum(v, 'y', 'y₀'),
        dirX: MathToolSpec.reqNum(v, 'dx', 'u_x'),
        dirY: MathToolSpec.reqNum(v, 'dy', 'u_y'),
      );
      final fx = res['dfDx'] as double;
      final fy = res['dfDy'] as double;
      return MathToolOutput(
        primaryLabel: 'Gradient Vector ∇f(x₀, y₀)',
        primaryValue:
            '(${MathToolSpec.fmt(fx, decimals: 4)}, ${MathToolSpec.fmt(fy, decimals: 4)})',
        secondaryLabel: 'Gradient Magnitude ||∇f||',
        secondaryValue: MathToolSpec.fmt(res['gradientMagnitude'] as double),
        stats: [
          MathStatItem('f(x₀, y₀)', MathToolSpec.fmt(res['fValue'] as double)),
          MathStatItem('∂f/∂x', MathToolSpec.fmt(fx), highlighted: true),
          MathStatItem('∂f/∂y', MathToolSpec.fmt(fy), highlighted: true),
          MathStatItem('∂²f/∂x²', MathToolSpec.fmt(res['d2fDx2'] as double)),
          MathStatItem('∂²f/∂y²', MathToolSpec.fmt(res['d2fDy2'] as double)),
          MathStatItem(
            'Mixed ∂²f/∂x∂y',
            MathToolSpec.fmt(res['d2fDxDy'] as double),
          ),
          MathStatItem(
            'Directional D_u f',
            MathToolSpec.fmt(res['directionalDerivative'] as double),
          ),
        ],
      );
    },
  ),

  // 46. Numerical Integration Comparator (Riemann vs Trapezoid vs Simpson)
  MathToolSpec(
    id: 'trapezoidal_rule',
    title: 'Numerical Integration Comparator',
    description: 'Compares Left/Right Riemann, Midpoint, Trapezoidal, and Simpson 1/3 integration side-by-side.',
    icon: Icons.stacked_bar_chart_rounded,
    subcategory: ToolSubcategory.calculus,
    keywords: [
      'trapezoidal rule',
      'riemann sum',
      'midpoint rule',
      'simpson rule',
      'numerical integration',
    ],
    formula: 'T_n = (h/2)[f(x₀) + 2Σf(xᵢ) + f(xₙ)]',
    fields: [
      MathFieldSpec.text(
        key: 'expr',
        label: 'Integrand f(x) (radians)',
        defaultValue: 'exp(-x^2)',
      ),
      MathFieldSpec.number(key: 'a', label: 'Lower Bound a', defaultValue: '0'),
      MathFieldSpec.number(key: 'b', label: 'Upper Bound b', defaultValue: '1'),
      MathFieldSpec.integer(
        key: 'n',
        label: 'Sub-Intervals n (even)',
        defaultValue: '20',
      ),
    ],
    presets: const [
      MathPreset('Gaussian e^(-x²)', {
        'expr': 'exp(-x^2)',
        'a': '0',
        'b': '1',
        'n': '20',
      }),
      MathPreset('sin(x) [0, π]', {
        'expr': 'sin(x)',
        'a': '0',
        'b': '3.14159265',
        'n': '20',
      }),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.compareNumericalIntegration(
        exprX: MathToolSpec.reqStr(v, 'expr', 'f(x)'),
        a: MathToolSpec.reqNum(v, 'a', 'Lower bound a'),
        b: MathToolSpec.reqNum(v, 'b', 'Upper bound b'),
        intervals: MathToolSpec.reqInt(v, 'n', 'Sub-intervals n'),
      );
      return MathToolOutput(
        primaryLabel: "Simpson's 1/3 Rule (Most Accurate)",
        primaryValue: MathToolSpec.fmt(res['simpson'] as double, decimals: 7),
        secondaryLabel: 'Trapezoidal Rule',
        secondaryValue: MathToolSpec.fmt(
          res['trapezoidal'] as double,
          decimals: 7,
        ),
        stats: [
          MathStatItem(
            'Midpoint Rule',
            MathToolSpec.fmt(res['midpoint'] as double, decimals: 7),
          ),
          MathStatItem(
            'Left Riemann Sum',
            MathToolSpec.fmt(res['leftRiemann'] as double, decimals: 6),
          ),
          MathStatItem(
            'Right Riemann Sum',
            MathToolSpec.fmt(res['rightRiemann'] as double, decimals: 6),
          ),
          MathStatItem('Sub-Intervals Used', '${res['intervalsUsed']}'),
        ],
      );
    },
  ),

  // 47. 1st-Order ODE Solver (Euler vs RK4)
  MathToolSpec(
    id: 'ode_euler_rk4',
    title: '1st-Order ODE Solver (Euler vs RK4)',
    description: 'Solves y′ = f(x, y) with initial value y(x₀) = y₀ comparing Euler and 4th-Order Runge-Kutta (RK4).',
    icon: Icons.ssid_chart_rounded,
    subcategory: ToolSubcategory.calculus,
    keywords: [
      'ode',
      'differential equation',
      'runge kutta',
      'rk4',
      'euler method',
    ],
    formula: "dy/dx = f(x, y),  y(x₀) = y₀  (RK4 4th-order)",
    fields: [
      MathFieldSpec.text(
        key: 'expr',
        label: "Derivative f(x, y) in y' = f(x, y)",
        defaultValue: 'x + y',
      ),
      MathFieldSpec.number(key: 'x0', label: 'Initial x₀', defaultValue: '0'),
      MathFieldSpec.number(key: 'y0', label: 'Initial y₀', defaultValue: '1'),
      MathFieldSpec.number(
        key: 'xEnd',
        label: 'Target x_end',
        defaultValue: '1',
      ),
      MathFieldSpec.integer(
        key: 'steps',
        label: 'Step Count N',
        defaultValue: '20',
      ),
    ],
    presets: const [
      MathPreset("y' = y (e^x)", {
        'expr': 'y',
        'x0': '0',
        'y0': '1',
        'xEnd': '1',
        'steps': '20',
      }),
      MathPreset("y' = x + y", {
        'expr': 'x + y',
        'x0': '0',
        'y0': '1',
        'xEnd': '1',
        'steps': '20',
      }),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.solveFirstOrderOde(
        exprXY: MathToolSpec.reqStr(v, 'expr', "f(x, y)"),
        x0: MathToolSpec.reqNum(v, 'x0', 'x₀'),
        y0: MathToolSpec.reqNum(v, 'y0', 'y₀'),
        xEnd: MathToolSpec.reqNum(v, 'xEnd', 'x_end'),
        steps: MathToolSpec.reqInt(v, 'steps', 'Step count'),
      );
      return MathToolOutput(
        primaryLabel: 'RK4 Solution y(${v['xEnd']})',
        primaryValue: MathToolSpec.fmt(res['rk4Final'] as double, decimals: 7),
        secondaryLabel: 'Euler Method y(${v['xEnd']})',
        secondaryValue: MathToolSpec.fmt(
          res['eulerFinal'] as double,
          decimals: 7,
        ),
        stats: [
          MathStatItem(
            'Method Discrepancy |RK4 - Euler|',
            MathToolSpec.fmt(res['discrepancy'] as double),
          ),
          MathStatItem(
            'Step Size h',
            MathToolSpec.fmt(res['stepSize'] as double),
          ),
        ],
      );
    },
  ),

  // 48. Lagrange Polynomial Interpolation
  MathToolSpec(
    id: 'lagrange_interpolation',
    title: 'Lagrange Polynomial Interpolation',
    description: 'Evaluates exact interpolating polynomial P(x) passing through (xᵢ, yᵢ) data points.',
    icon: Icons.insights_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: [
      'lagrange',
      'interpolation',
      'polynomial fit',
      'numerical analysis',
    ],
    formula: 'P(x) = Σ yᵢ · Π_{j≠i} (x - xⱼ)/(xᵢ - xⱼ)',
    fields: [
      MathFieldSpec.text(
        key: 'points',
        label: 'Points (x, y separated by ;)',
        defaultValue: '0, 1; 1, 2; 2, 5; 3, 10',
      ),
      MathFieldSpec.number(
        key: 'target',
        label: 'Evaluate P(x*) at x*',
        defaultValue: '1.5',
      ),
    ],
    compute: (v) {
      final targetX = MathToolSpec.reqNum(v, 'target', 'x*');
      final res = CalculusNumericalEngine.lagrangeInterpolation(
        rawPoints: v['points'] ?? '',
        targetX: targetX,
      );
      final extrap = res['isExtrapolation'] as bool;
      return MathToolOutput(
        primaryLabel: 'Interpolated Value P(${v['target']})',
        primaryValue: MathToolSpec.fmt(res['interpolatedY'] as double),
        secondaryLabel: 'Range Mode',
        secondaryValue: extrap
            ? 'Extrapolation (Outside Data Span)'
            : 'Interpolation (Within Data Span)',
        stats: [
          MathStatItem('Data Points', '${res['pointsCount']}'),
          MathStatItem('Max Polynomial Degree', '${res['degreeMax']}'),
        ],
      );
    },
  ),

  // 49. Infinite Series Convergence & p-Series
  MathToolSpec(
    id: 'harmonic_infinite_series',
    title: 'Series Convergence & p-Series',
    description: 'Evaluates partial sums and convergence tests for p-series Σ a/nᵖ, alternating series, and geometric series.',
    icon: Icons.all_inclusive_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: [
      'p-series',
      'harmonic series',
      'geometric series',
      'convergence',
      'infinite limit',
    ],
    formula: 'Σ 1/nᵖ converges ⟺ p > 1  |  Σ arⁿ = a/(1-r) for |r| < 1',
    fields: [
      MathFieldSpec.choice(
        key: 'type',
        label: 'Series Family',
        defaultValue: 'pSeries',
        choices: const [
          MathFieldChoice('pSeries', 'p-Series (a/nᵖ)'),
          MathFieldChoice('alternatingP', 'Alternating'),
          MathFieldChoice('geometric', 'Geometric (arⁿ)'),
        ],
      ),
      MathFieldSpec.number(
        key: 'a',
        label: 'Leading Scale a',
        defaultValue: '1',
      ),
      MathFieldSpec.number(
        key: 'param',
        label: 'Parameter p',
        defaultValue: '2',
        dynamicLabel: (v) =>
            v['type'] == 'geometric' ? 'Common Ratio r' : 'Exponent p',
      ),
      MathFieldSpec.integer(
        key: 'nTerms',
        label: 'Partial Sum Terms N',
        defaultValue: '1000',
      ),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.seriesConvergence(
        type: v['type'] ?? 'pSeries',
        scaleA: MathToolSpec.reqNum(v, 'a', 'Scale a'),
        param: MathToolSpec.reqNum(v, 'param', 'Parameter'),
        nTerms: MathToolSpec.reqInt(v, 'nTerms', 'Terms N'),
      );
      return MathToolOutput(
        primaryLabel: 'Partial Sum S_${v['nTerms']}',
        primaryValue: MathToolSpec.fmt(
          res['partialSum'] as double,
          decimals: 7,
        ),
        secondaryLabel: 'Asymptotic Behavior',
        secondaryValue: res['infiniteLimitText'] as String,
        stats: [
          MathStatItem(
            'Convergent Series?',
            (res['converges'] as bool) ? 'Yes (Converges)' : 'No (Diverges)',
          ),
        ],
      );
    },
  ),

  // 50. Weighted Average & GPA Calculator
  MathToolSpec(
    id: 'weighted_moving_average',
    title: 'Weighted Average & Weighted StdDev',
    description: 'Computes weighted mean Σ wᵢxᵢ / Σ wᵢ, unweighted mean comparison, and weighted standard deviation.',
    icon: Icons.scale_rounded,
    subcategory: ToolSubcategory.arithmetic,
    keywords: ['weighted average', 'gpa', 'weighted mean', 'grades', 'weights'],
    formula: 'x̄_w = (Σ wᵢ xᵢ) / (Σ wᵢ)',
    fields: [
      MathFieldSpec.text(
        key: 'values',
        label: 'Values xᵢ (comma-separated)',
        defaultValue: '92, 85, 78, 96',
      ),
      MathFieldSpec.text(
        key: 'weights',
        label: 'Weights wᵢ (comma-separated)',
        defaultValue: '4, 3, 3, 2',
      ),
    ],
    compute: (v) {
      final res = CalculusNumericalEngine.weightedMean(
        rawValues: v['values'] ?? '',
        rawWeights: v['weights'] ?? '',
      );
      return MathToolOutput(
        primaryLabel: 'Weighted Mean x̄_w',
        primaryValue: MathToolSpec.fmt(
          res['weightedMean'] as double,
          decimals: 5,
        ),
        secondaryLabel: 'Unweighted Arithmetic Mean',
        secondaryValue: MathToolSpec.fmt(
          res['unweightedMean'] as double,
          decimals: 5,
        ),
        stats: [
          MathStatItem(
            'Total Weight Σ wᵢ',
            MathToolSpec.fmt(res['totalWeight'] as double),
          ),
          MathStatItem(
            'Weighted Std Dev',
            MathToolSpec.fmt(res['weightedStdDev'] as double, decimals: 5),
          ),
          MathStatItem('Items Count', '${res['count']}'),
        ],
      );
    },
  ),
];
