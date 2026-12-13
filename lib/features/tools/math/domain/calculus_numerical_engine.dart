import 'dart:math' as math;

import '../../../calculator/domain/math_engine.dart';

/// Pure-Dart Calculus, Symbolic Numerical Integration, ODE Solvers (Euler/RK4),
/// Interpolation, and Series Convergence engine.
class CalculusNumericalEngine {
  CalculusNumericalEngine._();

  static double _evalFx(String expr, double x) {
    final val = CalculatorEngine.evaluateNumeric(
      expr,
      variables: {'x': x},
      angleMode: AngleMode.radians,
    );
    if (val.isNaN || val.isInfinite) {
      throw ArgumentError('Expression evaluated to undefined value at x=$x');
    }
    return val;
  }

  static double _evalFxy(String expr, double x, double y) {
    final val = CalculatorEngine.evaluateNumeric(
      expr,
      variables: {'x': x, 'y': y},
      angleMode: AngleMode.radians,
    );
    if (val.isNaN || val.isInfinite) {
      throw ArgumentError(
        'Expression evaluated to undefined value at ($x, $y)',
      );
    }
    return val;
  }

  /// Curve arc length ∫_a^b sqrt(1 + (f'(x))^2) dx & surface of revolution about x-axis.
  static Map<String, dynamic> curveArcLength({
    required String exprX,
    required double a,
    required double b,
    int intervals = 400,
  }) {
    if (exprX.trim().isEmpty)
      throw ArgumentError('Function f(x) cannot be empty');
    int n = intervals.isEven ? intervals : intervals + 1;
    if (n < 10) n = 10;
    final step = (b - a) / n;
    const hDiff = 1e-5;

    double arcIntegrand(double x) {
      final df =
          (_evalFx(exprX, x + hDiff) - _evalFx(exprX, x - hDiff)) / (2 * hDiff);
      return math.sqrt(1.0 + df * df);
    }

    double revIntegrand(double x) {
      return 2.0 * math.pi * _evalFx(exprX, x).abs() * arcIntegrand(x);
    }

    double simpson(double Function(double) g) {
      double sum = g(a) + g(b);
      for (int i = 1; i < n; i++) {
        sum += (i.isOdd ? 4.0 : 2.0) * g(a + i * step);
      }
      return (step / 3.0) * sum;
    }

    final arcLen = simpson(arcIntegrand).abs();
    final surfaceRev = simpson(revIntegrand).abs();

    return {
      'arcLength': arcLen,
      'surfaceOfRevolution': surfaceRev,
      'chordLength': math.sqrt(
        (b - a) * (b - a) + math.pow(_evalFx(exprX, b) - _evalFx(exprX, a), 2),
      ),
    };
  }

  /// Multivariable partial derivatives, gradient magnitude, and directional derivative.
  static Map<String, dynamic> partialDerivatives({
    required String exprXY,
    required double x,
    required double y,
    double dirX = 1.0,
    double dirY = 1.0,
    double h = 1e-4,
  }) {
    if (exprXY.trim().isEmpty)
      throw ArgumentError('Function f(x, y) cannot be empty');
    final f0 = _evalFxy(exprXY, x, y);
    final fx =
        (_evalFxy(exprXY, x + h, y) - _evalFxy(exprXY, x - h, y)) / (2 * h);
    final fy =
        (_evalFxy(exprXY, x, y + h) - _evalFxy(exprXY, x, y - h)) / (2 * h);
    final fxx =
        (_evalFxy(exprXY, x + h, y) - 2 * f0 + _evalFxy(exprXY, x - h, y)) /
        (h * h);
    final fyy =
        (_evalFxy(exprXY, x, y + h) - 2 * f0 + _evalFxy(exprXY, x, y - h)) /
        (h * h);
    final fxy =
        (_evalFxy(exprXY, x + h, y + h) -
            _evalFxy(exprXY, x + h, y - h) -
            _evalFxy(exprXY, x - h, y + h) +
            _evalFxy(exprXY, x - h, y - h)) /
        (4 * h * h);

    final gradMag = math.sqrt(fx * fx + fy * fy);
    final dirNorm = math.sqrt(dirX * dirX + dirY * dirY);
    final dirDeriv = dirNorm > 1e-12
        ? (fx * (dirX / dirNorm) + fy * (dirY / dirNorm))
        : 0.0;

    return {
      'fValue': f0,
      'dfDx': fx,
      'dfDy': fy,
      'd2fDx2': fxx,
      'd2fDy2': fyy,
      'd2fDxDy': fxy,
      'gradientMagnitude': gradMag,
      'directionalDerivative': dirDeriv,
    };
  }

  /// Side-by-side numerical integration comparison: Left/Right Riemann, Midpoint, Trapezoid, Simpson.
  static Map<String, dynamic> compareNumericalIntegration({
    required String exprX,
    required double a,
    required double b,
    int intervals = 20,
  }) {
    if (exprX.trim().isEmpty)
      throw ArgumentError('Function f(x) cannot be empty');
    if (intervals < 2 || intervals > 5000) {
      throw ArgumentError('Sub-intervals n must be between 2 and 5000');
    }
    final n = intervals.isEven ? intervals : intervals + 1;
    final h = (b - a) / n;

    double left = 0, right = 0, mid = 0, trap = 0, simpson = 0;
    final fa = _evalFx(exprX, a);
    final fb = _evalFx(exprX, b);
    trap = 0.5 * (fa + fb);
    simpson = fa + fb;

    for (int i = 0; i < n; i++) {
      final xi = a + i * h;
      final fxi = i == 0 ? fa : _evalFx(exprX, xi);
      final fxNext = i == n - 1 ? fb : _evalFx(exprX, xi + h);
      left += fxi;
      right += fxNext;
      mid += _evalFx(exprX, xi + 0.5 * h);
      if (i > 0) {
        trap += fxi;
        simpson += (i.isOdd ? 4.0 : 2.0) * fxi;
      }
    }

    return {
      'intervalsUsed': n,
      'leftRiemann': left * h,
      'rightRiemann': right * h,
      'midpoint': mid * h,
      'trapezoidal': trap * h,
      'simpson': (simpson * h) / 3.0,
    };
  }

  /// 1st-Order ODE y' = f(x, y) solved simultaneously with Euler and RK4.
  static Map<String, dynamic> solveFirstOrderOde({
    required String exprXY,
    required double x0,
    required double y0,
    required double xEnd,
    required int steps,
  }) {
    if (exprXY.trim().isEmpty)
      throw ArgumentError('ODE slope f(x, y) cannot be empty');
    if (steps < 1 || steps > 2000) {
      throw ArgumentError('Step count must be between 1 and 2000');
    }

    final h = (xEnd - x0) / steps;
    double x = x0;
    double yEuler = y0;
    double yRk4 = y0;

    for (int i = 0; i < steps; i++) {
      // Euler
      final fE = _evalFxy(exprXY, x, yEuler);
      yEuler += h * fE;

      // RK4
      final k1 = _evalFxy(exprXY, x, yRk4);
      final k2 = _evalFxy(exprXY, x + 0.5 * h, yRk4 + 0.5 * h * k1);
      final k3 = _evalFxy(exprXY, x + 0.5 * h, yRk4 + 0.5 * h * k2);
      final k4 = _evalFxy(exprXY, x + h, yRk4 + h * k3);
      yRk4 += (h / 6.0) * (k1 + 2 * k2 + 2 * k3 + k4);

      x += h;
    }

    return {
      'stepSize': h,
      'eulerFinal': yEuler,
      'rk4Final': yRk4,
      'discrepancy': (yRk4 - yEuler).abs(),
      'xEnd': xEnd,
    };
  }

  /// Lagrange polynomial interpolation P(targetX) through (xs[i], ys[i]).
  static Map<String, dynamic> lagrangeInterpolation({
    required String rawPoints,
    required double targetX,
  }) {
    final pairs = rawPoints
        .split(RegExp(r'[;\n]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (pairs.length < 2) {
      throw ArgumentError('Provide at least 2 points (e.g. "0,1; 1,3; 2,7")');
    }
    final xs = <double>[];
    final ys = <double>[];
    for (final p in pairs) {
      final nums = p
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .map(double.tryParse)
          .toList();
      if (nums.length != 2 || nums[0] == null || nums[1] == null) {
        throw ArgumentError('Invalid point "$p"');
      }
      xs.add(nums[0]!);
      ys.add(nums[1]!);
    }

    for (int i = 0; i < xs.length; i++) {
      for (int j = i + 1; j < xs.length; j++) {
        if ((xs[i] - xs[j]).abs() < 1e-12) {
          throw ArgumentError(
            'Duplicate x-coordinate ${xs[i]}; interpolation requires distinct x values',
          );
        }
      }
    }

    double result = 0.0;
    for (int i = 0; i < xs.length; i++) {
      double basis = 1.0;
      for (int j = 0; j < xs.length; j++) {
        if (i != j) {
          basis *= (targetX - xs[j]) / (xs[i] - xs[j]);
        }
      }
      result += ys[i] * basis;
    }

    final minX = xs.reduce(math.min);
    final maxX = xs.reduce(math.max);
    final isExtrapolation = targetX < minX || targetX > maxX;

    return {
      'interpolatedY': result,
      'degreeMax': xs.length - 1,
      'pointsCount': xs.length,
      'isExtrapolation': isExtrapolation,
    };
  }

  /// Evaluates partial sums and convergence for p-series, alternating p-series, and geometric series.
  static Map<String, dynamic> seriesConvergence({
    required String type, // 'pSeries', 'alternatingP', 'geometric'
    required double scaleA,
    required double param, // p or r
    required int nTerms,
  }) {
    if (nTerms < 1 || nTerms > 100000) {
      throw ArgumentError('Term count N must be between 1 and 100,000');
    }

    double partialSum = 0.0;
    bool converges = false;
    String infiniteLimitText;

    if (type == 'pSeries') {
      for (int n = 1; n <= nTerms; n++) {
        partialSum += scaleA / math.pow(n, param);
      }
      converges = param > 1.0;
      if (!converges) {
        infiniteLimitText = 'Diverges (p ≤ 1)';
      } else if ((param - 2.0).abs() < 1e-9) {
        infiniteLimitText = (scaleA * math.pi * math.pi / 6.0).toStringAsFixed(
          6,
        );
      } else {
        infiniteLimitText = 'Converges (p > 1)';
      }
    } else if (type == 'alternatingP') {
      for (int n = 1; n <= nTerms; n++) {
        final sign = n.isOdd ? 1.0 : -1.0;
        partialSum += sign * scaleA / math.pow(n, param);
      }
      converges = param > 0.0;
      infiniteLimitText = !converges
          ? 'Diverges (terms do not → 0)'
          : ((param - 1.0).abs() < 1e-9
                ? (scaleA * math.ln2).toStringAsFixed(6)
                : 'Converges (Error ≤ ${(scaleA.abs() / math.pow(nTerms + 1, param)).toStringAsExponential(3)})');
    } else if (type == 'geometric') {
      for (int n = 0; n < nTerms; n++) {
        partialSum += scaleA * math.pow(param, n);
      }
      converges = param.abs() < 1.0;
      infiniteLimitText = converges
          ? (scaleA / (1.0 - param)).toStringAsFixed(6)
          : 'Diverges (|r| ≥ 1)';
    } else {
      throw ArgumentError('Unsupported series type: $type');
    }

    return {
      'partialSum': partialSum,
      'converges': converges,
      'infiniteLimitText': infiniteLimitText,
      'termsCount': nTerms,
    };
  }

  /// Weighted arithmetic mean, unweighted mean, total weight, and weighted std dev.
  static Map<String, dynamic> weightedMean({
    required String rawValues,
    required String rawWeights,
  }) {
    final vals = rawValues
        .split(RegExp(r'[,\s]+'))
        .where((s) => s.isNotEmpty)
        .map(double.tryParse)
        .toList();
    final weights = rawWeights
        .split(RegExp(r'[,\s]+'))
        .where((s) => s.isNotEmpty)
        .map(double.tryParse)
        .toList();

    if (vals.isEmpty ||
        weights.isEmpty ||
        vals.any((v) => v == null) ||
        weights.any((w) => w == null)) {
      throw ArgumentError(
        'Enter valid numeric values and weights separated by commas',
      );
    }
    if (vals.length != weights.length) {
      throw ArgumentError(
        'Values (${vals.length}) and weights (${weights.length}) must have identical counts',
      );
    }

    final vList = vals.cast<double>();
    final wList = weights.cast<double>();
    if (wList.any((w) => w < 0)) {
      throw ArgumentError('Weights cannot be negative');
    }
    final weightSum = wList.reduce((a, b) => a + b);
    if (weightSum <= 0) {
      throw ArgumentError('Sum of weights must be strictly positive');
    }

    double weightedSum = 0.0;
    for (int i = 0; i < vList.length; i++) {
      weightedSum += vList[i] * wList[i];
    }
    final wMean = weightedSum / weightSum;
    final unweightedMean = vList.reduce((a, b) => a + b) / vList.length;

    double wVarNum = 0.0;
    for (int i = 0; i < vList.length; i++) {
      wVarNum += wList[i] * (vList[i] - wMean) * (vList[i] - wMean);
    }
    final wStdDev = math.sqrt(wVarNum / weightSum);

    return {
      'weightedMean': wMean,
      'unweightedMean': unweightedMean,
      'totalWeight': weightSum,
      'weightedStdDev': wStdDev,
      'count': vList.length,
    };
  }
}
