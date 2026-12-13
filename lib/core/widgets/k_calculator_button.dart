import '../constants/k_design.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/k_radius.dart';
import '../theme/k_theme_extension.dart';

class KCalculatorButton extends ConsumerStatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool isOperator;
  final bool isAction;
  final bool isEqual;
  final bool isSecondary;
  final double? fontSize;
  final String? semanticLabel;

  const KCalculatorButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isOperator = false,
    this.isAction = false,
    this.isEqual = false,
    this.isSecondary = false,
    this.fontSize,
    this.semanticLabel,
  });

  @override
  ConsumerState<KCalculatorButton> createState() => _KCalculatorButtonState();
}

class _KCalculatorButtonState extends ConsumerState<KCalculatorButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final borderColor = _hovered
        ? palette.primary.withValues(alpha: 0.55)
        : palette.glassBorder;

    Color bgColor;
    Color textColor;

    if (widget.isOperator) {
      bgColor = palette.operatorBg;
      textColor = palette.operatorText;
    } else if (widget.isAction) {
      bgColor = palette.actionBg;
      textColor = palette.actionText;
    } else if (widget.isEqual) {
      bgColor = palette.equalsBg;
      textColor = palette.equalsText;
    } else if (widget.isSecondary) {
      bgColor = palette.secondaryButtonBg;
      textColor = palette.secondaryButtonText;
    } else {
      bgColor = palette.numButtonBg;
      textColor = palette.numButtonText;
    }

    if (_hovered && !widget.isEqual) {
      bgColor = Color.lerp(bgColor, palette.primary, 0.08) ?? bgColor;
    }

    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(KRadius.lg),
            child: AnimatedContainer(
              duration: KDesign.motion(context, KDesign.quick),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(KRadius.lg),
                border: Border.all(
                  color: borderColor,
                  width: _hovered ? 1.4 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: widget.fontSize ?? 26,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    fontWeight: widget.isOperator || widget.isEqual
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: textColor,
                  ),
                  semanticsLabel: widget.semanticLabel ?? widget.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
