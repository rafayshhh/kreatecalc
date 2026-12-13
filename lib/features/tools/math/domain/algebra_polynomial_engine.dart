import 'dart:math' as math;

/// Pure-Dart Algebra & Polynomial Systems engine for cubic/biquadratic
/// equations, synthetic division, completing the square, partial fractions,
/// absolute value inequalities, exponential/log equations, and De Moivre roots.
class AlgebraPolynomialEngine {
  AlgebraPolynomialEngine._();

  static double _cbrt(double x) {
    if (x == 0) return 0.0;
    return x < 0
        ? -math.pow(-x, 1.0 / 3.0).toDouble()
        : math.pow(x, 1.0 / 3.0).toDouble();
  }

  /// Solves ax^3 + bx^2 + cx + d = 0 via Cardano / depressed cubic method.
  static Map<String, dynamic> solveCubic(
    double a,
    double b,
    double c,
    double d,
  ) {
    if (a.abs() < 1e-12) {
      throw ArgumentError(
        'Leading coefficient a cannot be 0 for a cubic equation',
      );
    }

    final p = b / a;
    final q = c / a;
    final r = d / a;

    // Depressed cubic: t^3 + P*t + Q = 0 where x = t - p/3
    final bigP = q - (p * p) / 3.0;
    final bigQ = (2.0 * p * p * p) / 27.0 - (p * q) / 3.0 + r;
    final disc = (bigQ * bigQ) / 4.0 + (bigP * bigP * bigP) / 27.0;
    final shift = -p / 3.0;

    final List<String> roots;
    final List<double> realRoots;
    final String rootType;

    if (disc > 1e-11) {
      final sqrtDisc = math.sqrt(disc);
      final u = _cbrt(-bigQ / 2.0 + sqrtDisc);
      final v = _cbrt(-bigQ / 2.0 - sqrtDisc);
      final t1 = u + v;
      final x1 = t1 + shift;
      final realPart = -(t1) / 2.0 + shift;
      final imagPart = (math.sqrt(3.0) / 2.0) * (u - v).abs();

      rootType = '1 Real & 2 Complex Conjugate Roots';
      realRoots = [x1];
      roots = [
        _fmt(x1),
        '${_fmt(realPart)} + ${_fmt(imagPart)}i',
        '${_fmt(realPart)} - ${_fmt(imagPart)}i',
      ];
    } else if (disc < -1e-11) {
      // Three distinct real roots (Casus irreducibilis -> Vieta trig)
      final rho = math.sqrt(-(bigP * bigP * bigP) / 27.0);
      final cosPhi = ((-bigQ / 2.0) / rho).clamp(-1.0, 1.0);
      final phi = math.acos(cosPhi);
      final factor = 2.0 * math.sqrt(-bigP / 3.0);

      final x1 = factor * math.cos(phi / 3.0) + shift;
      final x2 = factor * math.cos((phi + 2.0 * math.pi) / 3.0) + shift;
      final x3 = factor * math.cos((phi + 4.0 * math.pi) / 3.0) + shift;

      rootType = '3 Distinct Real Roots';
      realRoots = [x1, x2, x3]..sort();
      roots = realRoots.map(_fmt).toList();
    } else {
      // Discriminant ~ 0: repeated roots
      if (bigP.abs() < 1e-11 && bigQ.abs() < 1e-11) {
        rootType = 'Triple Real Root';
        realRoots = [shift];
        roots = [_fmt(shift), _fmt(shift), _fmt(shift)];
      } else {
        final u = _cbrt(-bigQ / 2.0);
        final x1 = 2.0 * u + shift;
        final x2 = -u + shift;
        rootType = 'Repeated Real Roots';
        realRoots = [x1, x2];
        roots = [_fmt(x1), _fmt(x2), _fmt(x2)];
      }
    }

    return {
      'discriminant': disc,
      'rootType': rootType,
      'roots': roots,
      'realRoots': realRoots,
      'depressedP': bigP,
      'depressedQ': bigQ,
    };
  }

  /// Solves biquadratic ax^4 + bx^2 + c = 0.
  static Map<String, dynamic> solveBiquadratic(double a, double b, double c) {
    if (a.abs() < 1e-12) {
      throw ArgumentError('Leading coefficient a cannot be 0');
    }
    final disc = b * b - 4 * a * c;
    final List<String> roots = [];

    if (disc >= 0) {
      final u1 = (-b + math.sqrt(disc)) / (2 * a);
      final u2 = (-b - math.sqrt(disc)) / (2 * a);
      for (final u in [u1, u2]) {
        if (u > 1e-12) {
          final r = math.sqrt(u);
          roots.addAll([_fmt(r), _fmt(-r)]);
        } else if (u.abs() <= 1e-12) {
          roots.add('0');
        } else {
          final r = math.sqrt(-u);
          roots.addAll(['${_fmt(r)}i', '-${_fmt(r)}i']);
        }
      }
    } else {
      // u = alpha ± beta*i -> x = sqrt(r*e^(±i theta))
      final alpha = -b / (2 * a);
      final beta = math.sqrt(-disc) / (2 * a).abs();
      final r = math.sqrt(alpha * alpha + beta * beta);
      final halfTheta = math.atan2(beta, alpha) / 2.0;
      final re = math.sqrt(r) * math.cos(halfTheta);
      final im = math.sqrt(r) * math.sin(halfTheta);
      roots.addAll([
        '${_fmt(re)} + ${_fmt(im)}i',
        '${_fmt(re)} - ${_fmt(im)}i',
        '-${_fmt(re)} + ${_fmt(im)}i',
        '-${_fmt(re)} - ${_fmt(im)}i',
      ]);
    }

    return {
      'quadraticDiscriminant': disc,
      'roots': roots,
      'rootsFormatted': roots.join(', '),
    };
  }

  /// Divides polynomial (coefficients descending: a_n .. a_0) by (x - c).
  static Map<String, dynamic> syntheticDivision(
    List<double> coefficientsDescending,
    double c,
  ) {
    if (coefficientsDescending.length < 2) {
      throw ArgumentError(
        'Polynomial must have degree at least 1 (≥ 2 coefficients)',
      );
    }
    final out = <double>[coefficientsDescending[0]];
    for (int i = 1; i < coefficientsDescending.length; i++) {
      out.add(coefficientsDescending[i] + out[i - 1] * c);
    }
    final remainder = out.last;
    final quotient = out.sublist(0, out.length - 1);

    return {
      'quotient': quotient,
      'remainder': remainder,
      'isFactor': remainder.abs() < 1e-9,
      'quotientString': _formatPolyDesc(quotient),
      'divisorRoot': c,
    };
  }

  /// Converts ax^2 + bx + c into vertex form a(x - h)^2 + k.
  static Map<String, dynamic> completeTheSquare(double a, double b, double c) {
    if (a.abs() < 1e-12) {
      throw ArgumentError('Coefficient a cannot be 0');
    }
    final h = -b / (2.0 * a);
    final k = c - (b * b) / (4.0 * a);
    final hSign = h >= 0 ? '- ${_fmt(h)}' : '+ ${_fmt(h.abs())}';
    final kSign = k >= 0 ? '+ ${_fmt(k)}' : '- ${_fmt(k.abs())}';
    final vertexForm = '${_fmt(a)}(x $hSign)² $kSign';

    return {
      'h': h,
      'k': k,
      'vertexForm': vertexForm,
      'axisOfSymmetry': 'x = ${_fmt(h)}',
      'extremaType': a > 0 ? 'Global Minimum' : 'Global Maximum',
      'extremaValue': k,
    };
  }

  /// Decomposes (P*x + Q) / ((x - r1)(x - r2)) into A/(x - r1) + B/(x - r2).
  static Map<String, dynamic> partialFractionsLinear(
    double p,
    double q,
    double r1,
    double r2,
  ) {
    if ((r1 - r2).abs() < 1e-12) {
      // Repeated root: (Px + Q) / (x - r1)^2 = A/(x - r1) + B/(x - r1)^2
      final capA = p;
      final capB = p * r1 + q;
      final factor = _linearFactor(r1);
      return {
        'isRepeated': true,
        'A': capA,
        'B': capB,
        'decomposition': '${_fmt(capA)}/$factor + ${_fmt(capB)}/$factor²',
      };
    }

    final capA = (p * r1 + q) / (r1 - r2);
    final capB = (p * r2 + q) / (r2 - r1);
    final f1 = _linearFactor(r1);
    final f2 = _linearFactor(r2);

    return {
      'isRepeated': false,
      'A': capA,
      'B': capB,
      'decomposition': '${_fmt(capA)}/$f1 + ${_fmt(capB)}/$f2',
    };
  }

  /// Solves `|ax + b| <op> c` where op is one of '=', '<', '<=', '>', '>='.
  static Map<String, dynamic> solveAbsoluteValue({
    required double a,
    required double b,
    required double c,
    required String op,
  }) {
    if (a.abs() < 1e-12) {
      throw ArgumentError('Coefficient a cannot be 0');
    }

    if (c < 0) {
      final allReals = op == '>' || op == '>=';
      return {
        'hasSolution': allReals,
        'intervalString': allReals
            ? '(-∞, +∞) (All Real Numbers)'
            : '∅ (No Solution)',
        'bounds': <double>[],
      };
    }

    // Roots of ax + b = ±c
    final r1 = (c - b) / a;
    final r2 = (-c - b) / a;
    final low = math.min(r1, r2);
    final high = math.max(r1, r2);

    String interval;
    bool hasSol = true;
    switch (op) {
      case '=':
        interval = c == 0
            ? 'x = ${_fmt(low)}'
            : 'x = ${_fmt(low)}, x = ${_fmt(high)}';
        break;
      case '<':
        if (c == 0) {
          hasSol = false;
          interval = '∅ (No Solution)';
        } else {
          interval = '(${_fmt(low)}, ${_fmt(high)})';
        }
        break;
      case '<=':
        interval = c == 0 ? '{${_fmt(low)}}' : '[${_fmt(low)}, ${_fmt(high)}]';
        break;
      case '>':
        interval = c == 0
            ? '(-∞, ${_fmt(low)}) ∪ (${_fmt(low)}, +∞)'
            : '(-∞, ${_fmt(low)}) ∪ (${_fmt(high)}, +∞)';
        break;
      case '>=':
        interval = c == 0
            ? '(-∞, +∞) (All Real Numbers)'
            : '(-∞, ${_fmt(low)}] ∪ [${_fmt(high)}, +∞)';
        break;
      default:
        throw ArgumentError('Unsupported operator: $op');
    }

    return {
      'hasSolution': hasSol,
      'intervalString': interval,
      'bounds': c == 0 ? [low] : [low, high],
    };
  }

  /// Solves exponential (a * b^(k*x) = c) or log (log_b(a*x + c) = d) equations.
  static Map<String, dynamic> solveExpLog({
    required String mode, // 'exponential' or 'logarithmic'
    required double a,
    required double b,
    required double c,
    required double kOrD,
  }) {
    if (b <= 0 || (b - 1.0).abs() < 1e-12) {
      throw ArgumentError('Base b must be positive and not equal to 1');
    }

    if (mode == 'exponential') {
      if (a.abs() < 1e-12) throw ArgumentError('Multiplier a cannot be 0');
      if (kOrD.abs() < 1e-12)
        throw ArgumentError('Exponent factor k cannot be 0');
      final ratio = c / a;
      if (ratio <= 0) {
        throw ArgumentError('Target ratio c/a must be strictly positive');
      }
      final x = math.log(ratio) / (kOrD * math.log(b));
      return {
        'x': x,
        'equation': '${_fmt(a)} · ${_fmt(b)}^(${_fmt(kOrD)}x) = ${_fmt(c)}',
        'checkValue': a * math.pow(b, kOrD * x),
      };
    } else if (mode == 'logarithmic') {
      if (a.abs() < 1e-12) throw ArgumentError('Coefficient a cannot be 0');
      final rhs = math.pow(b, kOrD).toDouble();
      final x = (rhs - c) / a;
      return {
        'x': x,
        'equation': 'log_${_fmt(b)}(${_fmt(a)}x + ${_fmt(c)}) = ${_fmt(kOrD)}',
        'argumentCheck': a * x + c,
      };
    }
    throw ArgumentError('Unsupported mode: $mode');
  }

  /// De Moivre's Theorem: polar form, z^n, and all m principal m-th roots.
  static Map<String, dynamic> deMoivrePowersAndRoots({
    required double real,
    required double imag,
    required int powerN,
    required int rootM,
  }) {
    if (rootM < 1 || rootM > 12) {
      throw ArgumentError('Root degree m must be between 1 and 12');
    }

    final r = math.sqrt(real * real + imag * imag);
    final theta = math.atan2(imag, real);
    final thetaDeg = theta * 180.0 / math.pi;

    if (r < 1e-15 && powerN < 0) {
      throw ArgumentError('Cannot raise 0 + 0i to a negative power');
    }

    final powMag = math.pow(r, powerN).toDouble();
    final powAngle = powerN * theta;
    final powReal = powMag * math.cos(powAngle);
    final powImag = powMag * math.sin(powAngle);

    final rootMag = math.pow(r, 1.0 / rootM).toDouble();
    final rootsFormatted = <String>[];
    for (int k = 0; k < rootM; k++) {
      final ang = (theta + 2.0 * math.pi * k) / rootM;
      final re = rootMag * math.cos(ang);
      final im = rootMag * math.sin(ang);
      rootsFormatted.add('w$k = ${_formatComplex(re, im)}');
    }

    return {
      'modulus': r,
      'argumentDeg': thetaDeg,
      'powerComplex': _formatComplex(powReal, powImag),
      'powerModulus': powMag,
      'powerReal': powReal,
      'powerImag': powImag,
      'rootModulus': rootMag,
      'rootsList': rootsFormatted,
      'rootsSummary': rootsFormatted.join('\n'),
    };
  }

  static List<double> parseCoefficients(String raw) {
    final parts = raw
        .split(RegExp(r'[,\s]+'))
        .where((s) => s.isNotEmpty)
        .map(double.tryParse)
        .toList();
    if (parts.isEmpty || parts.any((v) => v == null)) {
      throw ArgumentError(
        'Enter valid numeric coefficients separated by commas',
      );
    }
    return parts.cast<double>();
  }

  static String _linearFactor(double r) {
    if (r == 0) return 'x';
    return r > 0 ? '(x - ${_fmt(r)})' : '(x + ${_fmt(r.abs())})';
  }

  static String _formatComplex(double re, double im) {
    final cleanRe = re.abs() < 1e-11 ? 0.0 : re;
    final cleanIm = im.abs() < 1e-11 ? 0.0 : im;
    final sign = cleanIm >= 0 ? '+' : '-';
    return '${_fmt(cleanRe)} $sign ${_fmt(cleanIm.abs())}i';
  }

  static String _formatPolyDesc(List<double> coeffsDesc) {
    final deg = coeffsDesc.length - 1;
    final terms = <String>[];
    for (int i = 0; i < coeffsDesc.length; i++) {
      final c = coeffsDesc[i];
      if (c.abs() < 1e-11 && coeffsDesc.length > 1) continue;
      final p = deg - i;
      if (p == 0) {
        terms.add(_fmt(c));
      } else if (p == 1) {
        terms.add('${_fmt(c)}x');
      } else {
        terms.add('${_fmt(c)}x^$p');
      }
    }
    return terms.isEmpty ? '0' : terms.join(' + ');
  }

  static String _fmt(double v) {
    if (v.abs() < 1e-11) return '0';
    if ((v - v.roundToDouble()).abs() < 1e-9) return v.round().toString();
    return v
        .toStringAsFixed(4)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}
