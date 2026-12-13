import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/math_engine.dart';

class GraphCanvas extends StatelessWidget {
  final String expression;
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;
  final AngleMode angleMode;
  final Color? curveColor;
  final double? traceX;
  final double? traceY;

  const GraphCanvas({
    super.key,
    required this.expression,
    this.xMin = -10,
    this.xMax = 10,
    this.yMin = -10,
    this.yMax = 10,
    this.angleMode = AngleMode.radians,
    this.curveColor,
    this.traceX,
    this.traceY,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeCurveColor =
        curveColor ?? Theme.of(context).colorScheme.primary;
    return ClipRect(
      child: CustomPaint(
        painter: _GraphPainter(
          expression: expression,
          xMin: xMin,
          xMax: xMax,
          yMin: yMin,
          yMax: yMax,
          angleMode: angleMode,
          curveColor: activeCurveColor,
          isDark: isDark,
          traceX: traceX,
          traceY: traceY,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final String expression;
  final double xMin;
  final double xMax;
  final double yMin;
  final double yMax;
  final AngleMode angleMode;
  final Color curveColor;
  final bool isDark;
  final double? traceX;
  final double? traceY;

  _GraphPainter({
    required this.expression,
    required this.xMin,
    required this.xMax,
    required this.yMin,
    required this.yMax,
    required this.angleMode,
    required this.curveColor,
    required this.isDark,
    this.traceX,
    this.traceY,
  });

  double _niceStep(double span) {
    if (span <= 0) return 1.0;
    final raw = span / 8.0;
    final exp = (math.log(raw) / math.ln10).floorToDouble();
    final pow10 = math.pow(10.0, exp).toDouble();
    final norm = raw / pow10;
    if (norm < 1.5) return pow10;
    if (norm < 3.5) return 2.0 * pow10;
    if (norm < 7.5) return 5.0 * pow10;
    return 10.0 * pow10;
  }

  String _formatTick(double val) {
    if (val.abs() < 1e-9) return '0';
    if ((val - val.roundToDouble()).abs() < 1e-6) {
      return val.round().toString();
    }
    return val.toStringAsPrecision(3);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0 || xMax <= xMin || yMax <= yMin) return;

    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF101520) : const Color(0xFFF4F7FB);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    final gridPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;

    final axisPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.38)
          : Colors.black.withValues(alpha: 0.42)
      ..strokeWidth = 1.5;

    final curvePaint = Paint()
      ..color = curveColor
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    double toScreenX(double x) => ((x - xMin) / (xMax - xMin)) * w;
    double toScreenY(double y) => h - (((y - yMin) / (yMax - yMin)) * h);

    final screenOriginX = toScreenX(0);
    final screenOriginY = toScreenY(0);

    final xStep = _niceStep(xMax - xMin);
    final yStep = _niceStep(yMax - yMin);

    final labelStyle = TextStyle(
      fontSize: 10,
      color: isDark ? Colors.white54 : Colors.black54,
      fontFamily: 'monospace',
    );

    final xStartTick = (xMin / xStep).ceil() * xStep;
    for (double x = xStartTick; x <= xMax + 1e-9; x += xStep) {
      final sx = toScreenX(x);
      canvas.drawLine(Offset(sx, 0), Offset(sx, h), gridPaint);
      if (x.abs() > xStep * 0.25) {
        final tp = TextPainter(
          text: TextSpan(text: _formatTick(x), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        final ly = (screenOriginY >= 12 && screenOriginY <= h - 18)
            ? screenOriginY + 4
            : h - 16;
        tp.paint(
          canvas,
          Offset((sx - tp.width / 2).clamp(2.0, w - tp.width - 2), ly),
        );
      }
    }

    final yStartTick = (yMin / yStep).ceil() * yStep;
    for (double y = yStartTick; y <= yMax + 1e-9; y += yStep) {
      final sy = toScreenY(y);
      canvas.drawLine(Offset(0, sy), Offset(w, sy), gridPaint);
      if (y.abs() > yStep * 0.25) {
        final tp = TextPainter(
          text: TextSpan(text: _formatTick(y), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        final lx = (screenOriginX >= 8 && screenOriginX <= w - tp.width - 8)
            ? screenOriginX + 5
            : 6.0;
        tp.paint(
          canvas,
          Offset(lx, (sy - tp.height / 2).clamp(2.0, h - tp.height - 2)),
        );
      }
    }

    if (screenOriginX >= 0 && screenOriginX <= w) {
      canvas.drawLine(
        Offset(screenOriginX, 0),
        Offset(screenOriginX, h),
        axisPaint,
      );
    }
    if (screenOriginY >= 0 && screenOriginY <= h) {
      canvas.drawLine(
        Offset(0, screenOriginY),
        Offset(w, screenOriginY),
        axisPaint,
      );
    }

    if (expression.trim().isNotEmpty) {
      final path = Path();
      bool isFirst = true;
      double? prevSy;
      final samples = math.max(240, math.min(600, w.round()));
      final step = (xMax - xMin) / samples;
      final yCenter = (yMin + yMax) / 2;
      final yHalfBound = (yMax - yMin) * 2.5;

      for (int i = 0; i <= samples; i++) {
        final x = xMin + (i * step);
        try {
          final y = CalculatorEngine.evaluateNumeric(
            expression,
            variables: {'x': x, 'X': x},
            angleMode: angleMode,
          );

          if (!y.isNaN && !y.isInfinite && (y - yCenter).abs() <= yHalfBound) {
            final sx = toScreenX(x);
            final sy = toScreenY(y);
            if (prevSy != null && (sy - prevSy).abs() > h * 0.85) {
              isFirst = true;
            }
            if (isFirst) {
              path.moveTo(sx, sy);
              isFirst = false;
            } else {
              path.lineTo(sx, sy);
            }
            prevSy = sy;
          } else {
            isFirst = true;
            prevSy = null;
          }
        } catch (_) {
          isFirst = true;
          prevSy = null;
        }
      }

      canvas.drawPath(path, curvePaint);
    }

    if (traceX != null && traceY != null && traceY!.isFinite) {
      final sx = toScreenX(traceX!);
      final sy = toScreenY(traceY!);
      if (sx >= 0 && sx <= w && sy >= -20 && sy <= h + 20) {
        final guidePaint = Paint()
          ..color = curveColor.withValues(alpha: 0.35)
          ..strokeWidth = 1.0;
        canvas.drawLine(Offset(sx, 0), Offset(sx, h), guidePaint);
        canvas.drawCircle(
          Offset(sx, sy.clamp(0.0, h)),
          5.5,
          Paint()..color = curveColor,
        );
        canvas.drawCircle(
          Offset(sx, sy.clamp(0.0, h)),
          2.5,
          Paint()..color = isDark ? Colors.black : Colors.white,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) {
    return oldDelegate.expression != expression ||
        oldDelegate.xMin != xMin ||
        oldDelegate.xMax != xMax ||
        oldDelegate.yMin != yMin ||
        oldDelegate.yMax != yMax ||
        oldDelegate.angleMode != angleMode ||
        oldDelegate.curveColor != curveColor ||
        oldDelegate.isDark != isDark ||
        oldDelegate.traceX != traceX ||
        oldDelegate.traceY != traceY;
  }
}
