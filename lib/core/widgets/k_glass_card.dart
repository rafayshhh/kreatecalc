import 'package:flutter/material.dart';

import '../constants/k_radius.dart';
import '../theme/k_theme_extension.dart';

class KGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurAmount;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  const KGlassCard({
    super.key,
    required this.child,
    this.borderRadius = KRadius.lg,
    this.padding,
    this.blurAmount = 0.0,
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final radius = BorderRadius.circular(borderRadius);
    return Material(
      color: color ?? palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor ?? palette.glassBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        hoverColor: palette.primary.withValues(alpha: 0.06),
        focusColor: palette.primary.withValues(alpha: 0.12),
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );
  }
}
