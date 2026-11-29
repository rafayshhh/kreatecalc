import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/constants/k_spacing.dart';
import '../../../../core/services/feedback_service.dart';
import '../../../../core/theme/k_theme_extension.dart';
import '../../../share/domain/calculation_share_data.dart';
import '../../../share/presentation/dialogs/share_image_preview_dialog.dart';
import '../../domain/math_engine.dart';
import '../../providers/calculator_provider.dart';

/// Interactive, cursor-controlled calculator display with live expression preview,
/// memory indicator controls, undo/redo, and visual error badges.
class CalculatorDisplay extends ConsumerStatefulWidget {
  final CalculatorState state;
  final CalculatorNotifier notifier;
  final bool compactDesktop;

  const CalculatorDisplay({
    super.key,
    required this.state,
    required this.notifier,
    this.compactDesktop = false,
  });

  @override
  ConsumerState<CalculatorDisplay> createState() => _CalculatorDisplayState();
}

class _CalculatorDisplayState extends ConsumerState<CalculatorDisplay> {
  late TextEditingController _expressionController;
  final FocusNode _expressionFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _expressionController = TextEditingController(
      text: widget.state.expression,
    );
    _expressionController.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant CalculatorDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.expression != widget.state.expression) {
      if (_expressionController.text != widget.state.expression) {
        final previousSelection = _expressionController.selection;
        _expressionController.text = widget.state.expression;
        if (previousSelection.isValid) {
          final newOffset = previousSelection.baseOffset.clamp(
            0,
            widget.state.expression.length,
          );
          _expressionController.selection = TextSelection.collapsed(
            offset: newOffset,
          );
        } else {
          _expressionController.selection = TextSelection.collapsed(
            offset: widget.state.expression.length,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _expressionController.removeListener(_onControllerChanged);
    _expressionController.dispose();
    _expressionFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final text = _expressionController.text;
    if (text != widget.state.expression) {
      widget.notifier.setExpression(text);
    }
  }

  void _copyResult(BuildContext context, String text) {
    if (text.isEmpty) return;
    final feedback = ref.read(feedbackProvider);
    FeedbackService.selection(feedback);
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Result copied: $text'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pasteValidated(BuildContext context) async {
    final feedback = ref.read(feedbackProvider);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.trim().isEmpty) return;

    final sanitized = text.replaceAll(RegExp(r'\s+'), '');
    final validPattern = RegExp(r'^[0-9\.\+\-\*\/×÷\%\^\(\)a-zA-Z]+$');
    if (!validPattern.hasMatch(sanitized)) {
      if (context.mounted) {
        FeedbackService.error(feedback);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot paste: invalid mathematical content'),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    FeedbackService.selection(feedback);
    final currentSelection = _expressionController.selection;
    if (currentSelection.isValid &&
        currentSelection.start != currentSelection.end) {
      widget.notifier.replaceRange(
        currentSelection.start,
        currentSelection.end,
        sanitized,
      );
    } else {
      final offset = currentSelection.isValid
          ? currentSelection.baseOffset
          : _expressionController.text.length;
      widget.notifier.insertAt(offset, sanitized);
    }
  }

  void _shareAsImage(BuildContext context) {
    final feedback = ref.read(feedbackProvider);
    FeedbackService.toolSelect(feedback);

    final expression = widget.state.expression;
    final result = widget.state.result.isEmpty ? '0' : widget.state.result;

    final shareData = CalculationShareData.standard(
      expression: expression,
      result: result,
      isScientific: widget.state.isScientific,
      angleMode: widget.state.isScientific
          ? widget.state.angleMode.name.toUpperCase()
          : null,
      timestamp: DateTime.now(),
    );

    ShareImagePreviewDialog.show(context, shareData);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimaryColor = palette.textPrimary;
    final textSecondaryColor = palette.textSecondary;
    final errorColor = palette.error;
    final successColor = palette.success;

    final state = widget.state;
    final notifier = widget.notifier;
    final livePreview = notifier.computeLivePreview();

    return Container(
      padding: EdgeInsets.fromLTRB(
        KSpacing.lg,
        widget.compactDesktop ? KSpacing.xs : KSpacing.sm,
        KSpacing.lg,
        widget.compactDesktop ? KSpacing.sm : KSpacing.md,
      ),
      alignment: Alignment.bottomRight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Top Status & Quick Action Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      FeedbackService.toolSelect(ref.read(feedbackProvider));
                      notifier.toggleAngleMode();
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        state.angleMode == AngleMode.degrees
                            ? 'DEG'
                            : state.angleMode == AngleMode.radians
                                ? 'RAD'
                                : 'GRAD',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  if (state.memoryValue != null) ...[
                    const SizedBox(width: KSpacing.xs),
                    PopupMenuButton<String>(
                      tooltip: 'Memory Register Options',
                      onSelected: (action) {
                        if (action == 'recall') notifier.memoryRecall();
                        if (action == 'add') notifier.memoryAdd();
                        if (action == 'sub') notifier.memorySubtract();
                        if (action == 'clear') notifier.memoryClear();
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: 'recall',
                          child: Text('Recall (MR)'),
                        ),
                        const PopupMenuItem(
                          value: 'add',
                          child: Text('Memory Add (M+)'),
                        ),
                        const PopupMenuItem(
                          value: 'sub',
                          child: Text('Memory Sub (M-)'),
                        ),
                        const PopupMenuItem(
                          value: 'clear',
                          child: Text('Clear Memory (MC)'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: successColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: successColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'M = ${state.memoryValue! % 1 == 0 ? state.memoryValue!.toInt() : state.memoryValue!.toStringAsPrecision(4)}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: successColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Row(
                children: [
                  if (state.canUndo)
                    IconButton(
                      icon: const Icon(Icons.undo_rounded, size: 19),
                      color: textSecondaryColor,
                      tooltip: 'Undo (Ctrl+Z)',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        FeedbackService.buttonPress(
                          ref.read(feedbackProvider),
                        );
                        notifier.undo();
                      },
                    ),
                  if (state.canRedo)
                    IconButton(
                      icon: const Icon(Icons.redo_rounded, size: 19),
                      color: textSecondaryColor,
                      tooltip: 'Redo (Ctrl+Y)',
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        FeedbackService.buttonPress(
                          ref.read(feedbackProvider),
                        );
                        notifier.redo();
                      },
                    ),
                  IconButton(
                    icon: const Icon(Icons.paste_rounded, size: 19),
                    color: textSecondaryColor,
                    tooltip: 'Paste expression',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _pasteValidated(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 19),
                    color: primaryColor,
                    tooltip: 'Share Calculation as Image',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _shareAsImage(context),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          // Editable Expression Line with Selection & Cursor Control
          Container(
            alignment: Alignment.centerRight,
            child: TextField(
              controller: _expressionController,
              focusNode: _expressionFocusNode,
              textAlign: TextAlign.right,
              readOnly: true,
              showCursor: true,
              cursorColor: primaryColor,
              cursorWidth: 2.5,
              cursorRadius: const Radius.circular(2),
              style: GoogleFonts.inter(
                fontSize: widget.compactDesktop ? 22 : 25,
                color: textSecondaryColor,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              contextMenuBuilder: (context, editableTextState) {
                return AdaptiveTextSelectionToolbar.editableText(
                  editableTextState: editableTextState,
                );
              },
            ),
          ),

          if (livePreview != null && !state.hasError) ...[
            const SizedBox(height: 4),
            Text(
              '≈ $livePreview',
              style: GoogleFonts.inter(
                fontSize: 15,
                color: primaryColor.withValues(alpha: 0.85),
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: KSpacing.xs),

          if (state.hasError && state.errorType != null)
            Container(
              margin: const EdgeInsets.only(bottom: KSpacing.xs),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: errorColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: errorColor.withValues(alpha: 0.35)),
              ),
              child: Text(
                state.errorType!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: errorColor,
                ),
              ),
            )
                .animate(key: ValueKey(state.errorType))
                .fadeIn()
                .shakeX(amount: 3),

          // Result Line (Tap to Copy / Selectable)
          GestureDetector(
            onTap: () => _copyResult(
              context,
              state.result.isEmpty ? '0' : state.result,
            ),
            child: SingleChildScrollView(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: SelectableText(
                state.result.isEmpty ? '0' : state.result,
                textAlign: TextAlign.right,
                style: GoogleFonts.inter(
                  fontSize: widget.compactDesktop
                      ? (state.result.length > 12 ? 32 : 42)
                      : (state.result.length > 12 ? 38 : 50),
                  fontWeight: FontWeight.bold,
                  color: state.hasError ? errorColor : textPrimaryColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
