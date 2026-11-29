import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/k_spacing.dart';
import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/k_page_container.dart';
import '../../history/presentation/history_sheet.dart';
import '../providers/calculator_provider.dart';
import 'widgets/calculator_display.dart';
import 'widgets/morphing_keypad.dart';
import 'widgets/web_calculator_workbench.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  final String? initialStateJson;
  const CalculatorScreen({super.key, this.initialStateJson});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialStateJson != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(calculatorProvider.notifier)
            .restoreState(widget.initialStateJson!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calculatorProvider);
    final notifier = ref.read(calculatorProvider.notifier);
    final feedback = ref.watch(feedbackProvider);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): () {
          FeedbackService.buttonPress(feedback);
          notifier.undo();
        },
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): () {
          FeedbackService.buttonPress(feedback);
          notifier.redo();
        },
        const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): () {
          FeedbackService.buttonPress(feedback);
          notifier.undo();
        },
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          final focusContext = FocusManager.instance.primaryFocus?.context;
          final editable = focusContext?.widget is EditableText
              ? focusContext!.widget as EditableText
              : focusContext?.findAncestorWidgetOfExactType<EditableText>();
          if (editable != null && !editable.readOnly) {
            return KeyEventResult.ignored;
          }

          if (event is KeyDownEvent || event is KeyRepeatEvent) {
            final logicalKey = event.logicalKey;
            final char = event.character;

            if (logicalKey == LogicalKeyboardKey.enter ||
                logicalKey == LogicalKeyboardKey.numpadEnter ||
                logicalKey == LogicalKeyboardKey.equal) {
              FeedbackService.operatorPress(feedback);
              notifier.calculate();
              return KeyEventResult.handled;
            } else if (logicalKey == LogicalKeyboardKey.backspace) {
              FeedbackService.buttonPress(feedback);
              notifier.delete();
              return KeyEventResult.handled;
            } else if (logicalKey == LogicalKeyboardKey.escape) {
              FeedbackService.buttonPress(feedback);
              notifier.clear();
              return KeyEventResult.handled;
            } else if (char != null) {
              if (RegExp(r'[0-9\.]').hasMatch(char)) {
                FeedbackService.buttonPress(feedback);
                notifier.append(char);
                return KeyEventResult.handled;
              } else if (RegExp(r'[\+\-\*\/\%\^\(\)]').hasMatch(char)) {
                FeedbackService.operatorPress(feedback);
                notifier.append(char);
                return KeyEventResult.handled;
              } else if (char.toLowerCase() == 's') {
                FeedbackService.operatorPress(feedback);
                notifier.appendFunction('sin');
                return KeyEventResult.handled;
              } else if (char.toLowerCase() == 'c') {
                FeedbackService.operatorPress(feedback);
                notifier.appendFunction('cos');
                return KeyEventResult.handled;
              } else if (char.toLowerCase() == 't') {
                FeedbackService.operatorPress(feedback);
                notifier.appendFunction('tan');
                return KeyEventResult.handled;
              } else if (char.toLowerCase() == 'l') {
                FeedbackService.operatorPress(feedback);
                notifier.appendFunction('log');
                return KeyEventResult.handled;
              }
            }
          }
          return KeyEventResult.ignored;
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (useWebWorkspace(ref, constraints.maxWidth)) {
              return KPageContainer(
                child: WebCalculatorWorkbench(
                  state: state,
                  notifier: notifier,
                  feedback: feedback,
                ),
              );
            }
            return _buildMobileLayout(context, state, notifier, feedback);
          },
        ),
      ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    CalculatorState state,
    CalculatorNotifier notifier,
    FeedbackIntensity feedback,
  ) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textSecondaryColor = palette.textSecondary;
    final keypadContainerBg = palette.backgroundElevated;

    return KPageContainer(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            children: [
              // Top Bar: History + Direct One-Tap Quick Mode Pills + Sci Toggle
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KSpacing.sm,
                  vertical: KSpacing.xs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.history_rounded),
                      color: textSecondaryColor,
                      tooltip: 'History',
                      onPressed: () {
                        FeedbackService.toolSelect(feedback);
                        HistorySheet.show(context);
                      },
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _MobileModeChip(
                              icon: Icons.show_chart_rounded,
                              label: 'Graph',
                              color: palette.success,
                              onTap: () {
                                FeedbackService.toolSelect(feedback);
                                GoRouter.maybeOf(context)
                                    ?.push('/calculator/graph');
                              },
                            ),
                            const SizedBox(width: 6),
                            _MobileModeChip(
                              icon: Icons.functions_rounded,
                              label: 'Solve',
                              color: primaryColor,
                              onTap: () {
                                FeedbackService.toolSelect(feedback);
                                GoRouter.maybeOf(context)
                                    ?.push('/calculator/equation');
                              },
                            ),
                            const SizedBox(width: 6),
                            _MobileModeChip(
                              icon: Icons.table_chart_rounded,
                              label: 'Table',
                              color: palette.warning,
                              onTap: () {
                                FeedbackService.toolSelect(feedback);
                                GoRouter.maybeOf(context)
                                    ?.push('/calculator/table');
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        state.isScientific
                            ? Icons.calculate_rounded
                            : Icons.science_rounded,
                        color:
                            state.isScientific ? primaryColor : textSecondaryColor,
                      ),
                      tooltip: state.isScientific
                          ? 'Switch to Basic'
                          : 'Switch to Scientific',
                      onPressed: () {
                        FeedbackService.settingChange(feedback);
                        notifier.toggleScientific();
                      },
                    ),
                  ],
                ),
              ),

              // Calculator Display
              Expanded(
                flex: state.isScientific ? 3 : 4,
                child: CalculatorDisplay(
                  state: state,
                  notifier: notifier,
                ),
              ),

              // Keypad Area
              Expanded(
                flex: state.isScientific ? 7 : 6,
                child: Container(
                  padding: const EdgeInsets.all(KSpacing.md),
                  decoration: BoxDecoration(
                    color: keypadContainerBg,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    border: Border.all(color: palette.glassBorder),
                  ),
                  child: MorphingKeypad(
                    state: state,
                    notifier: notifier,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MobileModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MobileModeChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: palette.surfaceElevated.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
