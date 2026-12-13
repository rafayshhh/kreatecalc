import 'dart:math' as math;

import '../../../calculator/domain/math_engine.dart';

/// Pure-Dart Trigonometry, Hyperbolic, Phasor, Error Function & Means engine.
class TrigSpecialFunctionsEngine {
  TrigSpecialFunctionsEngine._();

  /// Computes all 6 hyperbolic functions and applicable inverse hyperbolic values.
  static Map<String, dynamic> evaluateHyperbolic(double x) {
    if (x.abs() > 709.0) {
      throw ArgumentError(
        'Magnitude |x| ≤ 709 required to prevent floating-point overflow',
      );
    }
    final ex = math.exp(x);
    final emx = math.exp(-x);
    final sinhX = (ex - emx) / 2.0;
    final coshX = (ex + emx) / 2.0;
    final tanhX = x > 20.0 ? 1.0 : (x < -20.0 ? -1.0 : sinhX / coshX);
    final sechX = 1.0 / coshX;
    final cschX = x.abs() > 1e-15 ? 1.0 / sinhX : null;
    final cothX = x.abs() > 1e-15 ? coshX / sinhX : null;

    final asinhX = math.log(x + math.sqrt(x * x + 1.0));
    final acoshX = x >= 1.0 ? math.log(x + math.sqrt(x * x - 1.0)) : null;
    final atanhX = x.abs() < 1.0 ? 0.5 * math.log((1.0 + x) / (1.0 - x)) : null;

    return {
      'sinh': sinhX,
      'cosh': coshX,
      'tanh': tanhX,
      'sech': sechX,
      'csch': cschX,
      'coth': cothX,
      'asinh': asinhX,
      'acosh': acoshX,
      'atanh': atanhX,
      'identityCheck': coshX * coshX - sinhX * sinhX,
    };
  }

  /// Bidirectional Angle & DMS (Degrees, Minutes, Seconds) converter.
  static Map<String, dynamic> convertAngle({
    required String mode, // 'degToAll', 'radToAll', 'gradToAll', 'dmsToAll'
    required double value1,
    double minutes = 0.0,
    double seconds = 0.0,
  }) {
    double deg;
    switch (mode) {
      case 'degToAll':
        deg = value1;
        break;
      case 'radToAll':
        deg = value1 * 180.0 / math.pi;
        break;
      case 'gradToAll':
        deg = value1 * 0.9;
        break;
      case 'dmsToAll':
        if (minutes < 0 || seconds < 0) {
          throw ArgumentError('Minutes and seconds must be non-negative');
        }
        final sign = value1 < 0 ? -1.0 : 1.0;
        deg = sign * (value1.abs() + minutes / 60.0 + seconds / 3600.0);
        break;
      default:
        throw ArgumentError('Unsupported angle mode: $mode');
    }

    final signChar = deg < 0 ? '-' : '';
    final absDeg = deg.abs();
    final dInt = absDeg.floor();
    final remMin = (absDeg - dInt) * 60.0;
    final mInt = remMin.floor();
    final sVal = (remMin - mInt) * 60.0;

    final dmsString = "$signChar$dInt° $mInt' ${sVal.toStringAsFixed(2)}\"";

    return {
      'decimalDegrees': deg,
      'radians': deg * math.pi / 180.0,
      'gradians': deg / 0.9,
      'turns': deg / 360.0,
      'dmsString': dmsString,
    };
  }

  /// Reciprocal trig (sec, csc, cot) and inverse reciprocal trig (arcsec, arccsc, arccot).
  static Map<String, dynamic> reciprocalAndInverseTrig(
    double value,
    AngleMode angleMode,
  ) {
    double toRad(double x) {
      switch (angleMode) {
        case AngleMode.degrees:
          return x * math.pi / 180.0;
        case AngleMode.radians:
          return x;
        case AngleMode.gradians:
          return x * math.pi / 200.0;
      }
    }

    double fromRad(double r) {
      switch (angleMode) {
        case AngleMode.degrees:
          return r * 180.0 / math.pi;
        case AngleMode.radians:
          return r;
        case AngleMode.gradians:
          return r * 200.0 / math.pi;
      }
    }

    final rad = toRad(value);
    final s = math.sin(rad);
    final c = math.cos(rad);
    final secVal = c.abs() > 1e-12 ? 1.0 / c : null;
    final cscVal = s.abs() > 1e-12 ? 1.0 / s : null;
    final cotVal = s.abs() > 1e-12 ? c / s : null;

    final arcsec = value.abs() >= 1.0 ? fromRad(math.acos(1.0 / value)) : null;
    final arccsc = value.abs() >= 1.0 ? fromRad(math.asin(1.0 / value)) : null;
    final arccot = fromRad(
      value == 0 ? math.pi / 2.0 : (math.pi / 2.0 - math.atan(value)),
    );

    return {
      'sec': secVal,
      'csc': cscVal,
      'cot': cotVal,
      'arcsec': arcsec,
      'arccsc': arccsc,
      'arccot': arccot,
    };
  }

  /// Unit circle coterminal angle, quadrant, reference angle, and coordinates.
  static Map<String, dynamic> analyzeUnitCircle(
    double angle, {
    bool isRadians = false,
  }) {
    final deg = isRadians ? angle * 180.0 / math.pi : angle;
    double coterminal = deg % 360.0;
    if (coterminal < 0) coterminal += 360.0;
    if ((coterminal - 360.0).abs() < 1e-12) coterminal = 0.0;

    String quadrant;
    double refAngle;
    if (coterminal.abs() < 1e-9 || (coterminal - 180).abs() < 1e-9) {
      quadrant = 'X-Axis (Quadrantal)';
      refAngle = 0.0;
    } else if ((coterminal - 90).abs() < 1e-9 ||
        (coterminal - 270).abs() < 1e-9) {
      quadrant = 'Y-Axis (Quadrantal)';
      refAngle = 90.0;
    } else if (coterminal < 90) {
      quadrant = 'Quadrant I (+sin, +cos, +tan)';
      refAngle = coterminal;
    } else if (coterminal < 180) {
      quadrant = 'Quadrant II (+sin, -cos, -tan)';
      refAngle = 180.0 - coterminal;
    } else if (coterminal < 270) {
      quadrant = 'Quadrant III (-sin, -cos, +tan)';
      refAngle = coterminal - 180.0;
    } else {
      quadrant = 'Quadrant IV (-sin, +cos, -tan)';
      refAngle = 360.0 - coterminal;
    }

    final rad = deg * math.pi / 180.0;
    final cosX = math.cos(rad).abs() < 1e-14 ? 0.0 : math.cos(rad);
    final sinY = math.sin(rad).abs() < 1e-14 ? 0.0 : math.sin(rad);

    return {
      'degrees': deg,
      'coterminalDeg': coterminal,
      'referenceAngleDeg': refAngle,
      'quadrant': quadrant,
      'cosX': cosX,
      'sinY': sinY,
    };
  }

  /// Phasor superposition of A1*sin(wt + phi1) + A2*sin(wt + phi2).
  static Map<String, dynamic> addSinusoidsPhasor({
    required double amp1,
    required double phase1Deg,
    required double amp2,
    required double phase2Deg,
  }) {
    final p1 = phase1Deg * math.pi / 180.0;
    final p2 = phase2Deg * math.pi / 180.0;
    final x = amp1 * math.cos(p1) + amp2 * math.cos(p2);
    final y = amp1 * math.sin(p1) + amp2 * math.sin(p2);
    final resultantAmp = math.sqrt(x * x + y * y);
    final resultantPhaseDeg = math.atan2(y, x) * 180.0 / math.pi;

    return {
      'resultantAmplitude': resultantAmp,
      'resultantPhaseDeg': resultantPhaseDeg,
      'inPhaseComponent': x,
      'quadratureComponent': y,
    };
  }

  /// Gauss error function erf(x), complementary erfc(x), and inverse erf^-1(y).
  static Map<String, dynamic> errorFunctionAnalysis(
    double x, {
    double? inverseTargetY,
  }) {
    final erfX = _erf(x);
    final erfcX = 1.0 - erfX;
    double? invErf;
    if (inverseTargetY != null) {
      if (inverseTargetY <= -1.0 || inverseTargetY >= 1.0) {
        throw ArgumentError(
          'Inverse erf argument y must lie strictly in (-1, 1)',
        );
      }
      invErf = _invErf(inverseTargetY);
    }
    return {
      'erf': erfX,
      'erfc': erfcX,
      'invErf': invErf,
      'normalCdf': 0.5 * (1.0 + _erf(x / math.sqrt(2.0))),
    };
  }

  static double _erf(double x) {
    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;
    final sign = x < 0 ? -1.0 : 1.0;
    final absX = x.abs();
    final t = 1.0 / (1.0 + p * absX);
    final y =
        1.0 -
        (((((a5 * t + a4) * t + a3) * t + a2) * t + a1) * t) *
            math.exp(-absX * absX);
    return sign * y;
  }

  static double _invErf(double y) {
    if (y.abs() < 1e-15) return 0.0;
    final sign = y < 0 ? -1.0 : 1.0;
    final absY = y.abs();
    // Initial guess via Winitzki approximation + 5 Newton steps
    const a = 0.147;
    final lnTerm = math.log(1.0 - absY * absY);
    final part = 2.0 / (math.pi * a) + lnTerm / 2.0;
    double x = math.sqrt(math.sqrt(part * part - lnTerm / a) - part);
    final twoOverSqrtPi = 2.0 / math.sqrt(math.pi);
    for (int i = 0; i < 6; i++) {
      final err = _erf(x) - absY;
      final deriv = twoOverSqrtPi * math.exp(-x * x);
      if (deriv.abs() < 1e-15) break;
      x -= err / deriv;
    }
    return sign * x;
  }

  /// Pythagorean means (AM, GM, HM, RMS) and inequality verification.
  static Map<String, dynamic> pythagoreanMeans(List<double> values) {
    if (values.isEmpty) throw ArgumentError('Dataset cannot be empty');
    final n = values.length;
    final sum = values.reduce((a, b) => a + b);
    final am = sum / n;
    final rms = math.sqrt(values.map((v) => v * v).reduce((a, b) => a + b) / n);

    final allPositive = values.every((v) => v > 0);
    double? gm;
    double? hm;
    if (allPositive) {
      final logMean = values.map(math.log).reduce((a, b) => a + b) / n;
      gm = math.exp(logMean);
      final invSum = values.map((v) => 1.0 / v).reduce((a, b) => a + b);
      hm = n / invSum;
    }

    return {
      'count': n,
      'arithmeticMean': am,
      'geometricMean': gm,
      'harmonicMean': hm,
      'rms': rms,
      'allPositive': allPositive,
    };
  }
}
