import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/k_radius.dart';
import '../../../../core/constants/k_spacing.dart';
import '../../../../core/services/feedback_service.dart';
import '../../../../core/theme/k_theme_extension.dart';
import '../../../../core/utils/web_state_serializer.dart';
import '../../../../core/widgets/k_empty_state.dart';
import '../../../../core/widgets/k_glass_card.dart';
import '../../../history/domain/history_entry.dart';
import '../../../history/providers/history_provider.dart';
import '../../../share/presentation/dialogs/share_image_preview_dialog.dart';
import '../../../tools/application/tool_share_adapter.dart';
import '../../providers/calculator_provider.dart';
import '../graphing_screen.dart';
import '../table_screen.dart';
import 'calculator_display.dart';
import 'equation_explorer_view.dart';
import 'morphing_keypad.dart';

enum _WorkbenchTab { scientific, graph, solver, table }

/// Dedicated Web / Wide Desktop Calculator Studio pairing live calculation,
/// inline Graph/Solver/Table tabs, a real-time interactive Tape, and quick Constants.
class WebCalculatorWorkbench extends ConsumerStatefulWidget {
  final CalculatorState state;
  final CalculatorNotifier notifier;
  final FeedbackIntensity feedback;

  const WebCalculatorWorkbench({
    super.key,
    required this.state,
    required this.notifier,
    required this.feedback,
  });

  @override
  ConsumerState<WebCalculatorWorkbench> createState() =>
      _WebCalculatorWorkbenchState();
}

class _WebCalculatorWorkbenchState
    extends ConsumerState<WebCalculatorWorkbench> {
  _WorkbenchTab _activeTab = _WorkbenchTab.scientific;
  bool _showConstantsTab = false;

  static const _constants = <(String symbol, String value, String name)>[
    ('pi', 'π', 'Archimedes π'),
    ('e', 'e', "Euler's e"),
    ('1.6180339887', 'φ', 'Golden Ratio'),
    ('sqrt(2)', '√2', 'Pythagoras'),
    ('299792458', 'c', 'Speed of Light'),
    ('9.80665', 'g', 'Std Gravity'),
    ('6.62607015e-34', 'h', 'Planck h'),
    ('6.02214076e23', 'Nₐ', 'Avogadro'),
  ];

  void _onTapTapeEntry(HistoryEntryV2 entry) {
    FeedbackService.toolSelect(widget.feedback);
    if (entry.toolRoute != null && entry.toolRoute!.isNotEmpty) {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (entry.toolStateJson != null && entry.toolStateJson!.isNotEmpty) {
          final encoded = WebStateSerializer.encodeState(entry.toolStateJson!);
          final uri = Uri(
            path: entry.toolRoute!,
            queryParameters: {'state': encoded},
          );
          router.go(uri.toString());
        } else {
          router.go(entry.toolRoute!);
        }
      }
    } else {
      widget.notifier.setExpression(entry.expression);
      widget.notifier.calculate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final history = ref.watch(historyProvider);
    final historyNotifier = ref.read(historyProvider.notifier);
    final isWide = MediaQuery.of(context).size.width >= 960;

    return Padding(
      padding: EdgeInsets.all(isWide ? KSpacing.lg : KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Workbench Mode Strip
          KGlassCard(
            padding: const EdgeInsets.symmetric(
              horizontal: KSpacing.md,
              vertical: 8,
            ),
            borderRadius: KRadius.md,
            child: Row(
              children: [
                Icon(
                  Icons.workspaces_rounded,
                  size: 18,
                  color: palette.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'WORKBENCH STUDIO',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: KSpacing.md),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<_WorkbenchTab>(
                      segments: const [
                        ButtonSegment(
                          value: _WorkbenchTab.scientific,
                          icon: Icon(Icons.calculate_rounded, size: 16),
                          label: Text('Scientific'),
                        ),
                        ButtonSegment(
                          value: _WorkbenchTab.graph,
                          icon: Icon(Icons.show_chart_rounded, size: 16),
                          label: Text('Graph Plotter'),
                        ),
                        ButtonSegment(
                          value: _WorkbenchTab.solver,
                          icon: Icon(Icons.functions_rounded, size: 16),
                          label: Text('Equation Solver'),
                        ),
                        ButtonSegment(
                          value: _WorkbenchTab.table,
                          icon: Icon(Icons.table_chart_rounded, size: 16),
                          label: Text('Function Table'),
                        ),
                      ],
                      selected: {_activeTab},
                      onSelectionChanged: (sel) {
                        FeedbackService.toolSelect(widget.feedback);
                        setState(() => _activeTab = sel.first);
                      },
                    ),
                  ),
                ),
                if (_activeTab != _WorkbenchTab.scientific)
                  TextButton.icon(
                    onPressed: () {
                      final router = GoRouter.maybeOf(context);
                      final route = switch (_activeTab) {
                        _WorkbenchTab.graph => '/calculator/graph',
                        _WorkbenchTab.solver => '/calculator/equation',
                        _WorkbenchTab.table => '/calculator/table',
                        _WorkbenchTab.scientific => '/',
                      };
                      router?.push(route);
                    },
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: const Text('Pop Out'),
                  ),
              ],
            ),
          ),

          const SizedBox(height: KSpacing.md),

          Expanded(
            child: switch (_activeTab) {
              _WorkbenchTab.scientific => _buildScientificStudio(
                context,
                palette,
                history,
                historyNotifier,
                isWide,
              ),
              _WorkbenchTab.graph => KGlassCard(
                padding: const EdgeInsets.all(KSpacing.xs),
                child: const GraphExplorerView(),
              ),
              _WorkbenchTab.solver => KGlassCard(
                padding: const EdgeInsets.all(KSpacing.xs),
                child: const EquationExplorerView(),
              ),
              _WorkbenchTab.table => KGlassCard(
                padding: const EdgeInsets.all(KSpacing.xs),
                child: const TableExplorerView(),
              ),
            },
          ),
        ],
      ),
    );
  }

  Widget _buildScientificStudio(
    BuildContext context,
    dynamic palette,
    List<HistoryEntryV2> history,
    HistoryNotifier historyNotifier,
    bool isWide,
  ) {
    final studioLeft = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Keyboard & Layout Strip
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _KeyHint(label: 'Enter', desc: '=', palette: palette),
                    const SizedBox(width: 8),
                    _KeyHint(label: 'Esc', desc: 'AC', palette: palette),
                    const SizedBox(width: 8),
                    _KeyHint(label: 'Ctrl+Z', desc: 'Undo', palette: palette),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.calculate_outlined, size: 15),
                  label: Text('Std'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.science_outlined, size: 15),
                  label: Text('Sci'),
                ),
              ],
              selected: {widget.state.isScientific},
              onSelectionChanged: (sel) {
                if (sel.first != widget.state.isScientific) {
                  FeedbackService.settingChange(widget.feedback);
                  widget.notifier.toggleScientific();
                }
              },
            ),
          ],
        ),
        const SizedBox(height: KSpacing.sm),

        // Display Panel
        Expanded(
          flex: 4,
          child: KGlassCard(
            padding: EdgeInsets.zero,
            child: CalculatorDisplay(
              state: widget.state,
              notifier: widget.notifier,
              compactDesktop: true,
            ),
          ),
        ),
        const SizedBox(height: KSpacing.sm),

        // Tactile Keypad Area
        Expanded(
          flex: widget.state.isScientific ? 7 : 6,
          child: KGlassCard(
            padding: const EdgeInsets.all(KSpacing.md),
            child: MorphingKeypad(
              state: widget.state,
              notifier: widget.notifier,
            ),
          ),
        ),
      ],
    );

    final sideTapePanel = KGlassCard(
      padding: const EdgeInsets.all(KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.receipt_long_rounded, size: 15),
                        label: Text('Tape (${history.length})'),
                      ),
                      const ButtonSegment(
                        value: true,
                        icon: Icon(Icons.auto_awesome_rounded, size: 15),
                        label: Text('Constants'),
                      ),
                    ],
                    selected: {_showConstantsTab},
                    onSelectionChanged: (sel) {
                      setState(() => _showConstantsTab = sel.first);
                    },
                  ),
                ),
              ),
              if (!_showConstantsTab) ...[
                IconButton(
                  tooltip: 'Full History Screen',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.open_in_full_rounded,
                    size: 17,
                    color: palette.primary,
                  ),
                  onPressed: () => GoRouter.maybeOf(context)?.go('/history'),
                ),
                if (history.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear Tape',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.delete_sweep_outlined,
                      size: 18,
                      color: palette.error,
                    ),
                    onPressed: () => historyNotifier.clear(),
                  ),
              ],
            ],
          ),
          const SizedBox(height: KSpacing.sm),
          Divider(height: 1, color: palette.glassBorder),
          const SizedBox(height: KSpacing.sm),
          Expanded(
            child: _showConstantsTab
                ? _buildConstantsAndMemory(context, palette)
                : _buildLiveTapeList(
                    context,
                    palette,
                    history,
                    historyNotifier,
                  ),
          ),
        ],
      ),
    );

    if (!isWide) {
      return studioLeft;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 7, child: studioLeft),
        const SizedBox(width: KSpacing.md),
        Expanded(flex: 5, child: sideTapePanel),
      ],
    );
  }

  Widget _buildLiveTapeList(
    BuildContext context,
    dynamic palette,
    List<HistoryEntryV2> history,
    HistoryNotifier historyNotifier,
  ) {
    if (history.isEmpty) {
      return SingleChildScrollView(
        child: KEmptyState(
          actionLabel: 'Explore constants',
          onAction: () => setState(() => _showConstantsTab = true),
          icon: Icons.receipt_long_rounded,
          title: 'Live Calculation Tape',
          description: 'Evaluate any expression or specialized tool to pin results here. Tap any row to reuse it.',
        ),
      );
    }

    return ListView.separated(
      itemCount: history.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = history[index];
        return InkWell(
          onTap: () => _onTapTapeEntry(entry),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: palette.surfaceElevated.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (entry.toolRoute != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'TOOL',
                          style: TextStyle(
                            color: palette.primary,
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        entry.expression,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    if (entry.toolRoute == null)
                      IconButton(
                        tooltip: 'Insert result into expression',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.add_circle_outline_rounded,
                          size: 16,
                          color: palette.primary,
                        ),
                        onPressed: () {
                          FeedbackService.selection(widget.feedback);
                          widget.notifier.append(entry.result);
                        },
                      ),
                    IconButton(
                      tooltip: 'Copy result',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 15,
                        color: palette.textMuted,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: entry.result));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Copied ${entry.result}'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Share image',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.image_outlined,
                        size: 15,
                        color: palette.textMuted,
                      ),
                      onPressed: () {
                        final data = ToolShareAdapter.fromHistoryEntry(
                          entry,
                          context: context,
                        );
                        ShareImagePreviewDialog.show(context, data);
                      },
                    ),
                    IconButton(
                      tooltip: 'Remove item',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.close_rounded,
                        size: 15,
                        color: palette.textMuted,
                      ),
                      onPressed: () => historyNotifier.delete(entry.id),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '= ${entry.result}',
                  style: TextStyle(
                    color: palette.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConstantsAndMemory(BuildContext context, dynamic palette) {
    final memVal = widget.state.memoryValue;
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: palette.surfaceElevated.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.glassBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MEMORY REGISTER',
                style: TextStyle(
                  color: palette.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                memVal != null ? memVal.toString() : 'Empty (0)',
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ActionChip(
                    label: const Text('MS'),
                    onPressed: () => widget.notifier.memoryStore(),
                  ),
                  ActionChip(
                    label: const Text('MR'),
                    onPressed: memVal != null
                        ? () => widget.notifier.memoryRecall()
                        : null,
                  ),
                  ActionChip(
                    label: const Text('M+'),
                    onPressed: () => widget.notifier.memoryAdd(),
                  ),
                  ActionChip(
                    label: const Text('M-'),
                    onPressed: () => widget.notifier.memorySubtract(),
                  ),
                  ActionChip(
                    label: const Text('MC'),
                    onPressed: memVal != null
                        ? () => widget.notifier.memoryClear()
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: KSpacing.md),
        Text(
          'TAP CONSTANT TO INSERT',
          style: TextStyle(
            color: palette.primary,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 64,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: _constants.length,
          itemBuilder: (context, idx) {
            final (token, symbol, name) = _constants[idx];
            return InkWell(
              onTap: () {
                FeedbackService.buttonPress(widget.feedback);
                widget.notifier.append(token);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceElevated.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      symbol,
                      style: TextStyle(
                        color: palette.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _KeyHint extends StatelessWidget {
  final String label;
  final String desc;
  final dynamic palette;

  const _KeyHint({
    required this.label,
    required this.desc,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: palette.glassBorder),
      ),
      child: Text(
        '$label $desc',
        style: TextStyle(
          fontSize: 10.5,
          color: palette.textSecondary,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
