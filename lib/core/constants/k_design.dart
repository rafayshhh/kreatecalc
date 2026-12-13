import 'package:flutter/material.dart';

/// Cross-cutting tokens. Palette, typography, spacing and radii have dedicated files.
abstract final class KDesign {
  static const touchTarget = 48.0;
  static const iconSmall = 18.0;
  static const icon = 24.0;
  static const iconLarge = 32.0;
  static const tablet = 600.0;
  static const desktop = 900.0;
  static const elevation = 0.0;
  static const raisedElevation = 3.0;
  static const quick = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 240);
  static const deliberate = Duration(milliseconds: 360);
  static const curve = Curves.easeOutCubic;
  static const minimumTextContrast = 4.5;
  static const minimumControlContrast = 3.0;

  static Duration motion(
    BuildContext context, [
    Duration duration = standard,
  ]) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  static LinearGradient highlight(Color primary, Color secondary) =>
      LinearGradient(colors: [primary, secondary]);

  static List<BoxShadow> shadow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.12),
      blurRadius: 12,
      offset: const Offset(0, 3),
    ),
  ];
}
