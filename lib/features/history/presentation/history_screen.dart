import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/k_spacing.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/utils/web_state_serializer.dart';
import '../../../core/widgets/k_empty_state.dart';
import '../../../core/widgets/k_glass_card.dart';
import '../../calculator/providers/calculator_provider.dart';
import '../../share/presentation/dialogs/share_image_preview_dialog.dart';
import '../../tools/application/tool_share_adapter.dart';
import '../domain/history_entry.dart';
import '../providers/history_provider.dart';

enum _HistoryFilter { all, calculator, tools }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _restoreEntry(HistoryEntryV2 entry) {
    final router = GoRouter.maybeOf(context);
    if (entry.toolRoute != null && entry.toolRoute!.isNotEmpty) {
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
      final calc = ref.read(calculatorProvider.notifier);
      calc.clear();
      calc.setExpression(entry.expression);
      calc.calculate();
      if (router != null) {
        router.go('/');
      } else {
        context.safePop(fallback: '/');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    final filtered = history.where((entry) {
      final matchesFilter = switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.calculator => entry.toolRoute == null,
        _HistoryFilter.tools => entry.toolRoute != null,
      };
      if (!matchesFilter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return entry.expression.toLowerCase().contains(q) ||
          entry.result.toLowerCase().contains(q) ||
          (entry.toolRoute?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Calculation History'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(fallback: '/'),
        ),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Clear History',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear All History?'),
                    content: const Text(
                      'This action will permanently delete all saved calculations.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          notifier.clear();
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          'Clear',
                          style: TextStyle(color: palette.error),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWebGrid =
                useWebWorkspace(ref, constraints.maxWidth) &&
                constraints.maxWidth >= 720;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWebGrid ? 1200 : double.infinity,
                ),
                child: Column(
                  children: [
                    if (history.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          KSpacing.md,
                          KSpacing.sm,
                          KSpacing.md,
                          KSpacing.xs,
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _searchController,
                              style: TextStyle(color: textPrimary),
                              decoration: InputDecoration(
                                hintText:
                                    'Search expressions, results, or tools...',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: primaryColor,
                                ),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(
                                          Icons.clear_rounded,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _searchController.clear();
                                            _query = '';
                                          });
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: palette.inputBg,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: palette.glassBorder,
                                  ),
                                ),
                              ),
                              onChanged: (v) =>
                                  setState(() => _query = v.trim()),
                            ),
                            const SizedBox(height: KSpacing.sm),
                            Row(
                              children: [
                                ChoiceChip(
                                  label: Text('All (${history.length})'),
                                  selected: _filter == _HistoryFilter.all,
                                  onSelected: (_) => setState(
                                    () => _filter = _HistoryFilter.all,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ChoiceChip(
                                  label: const Text('Calculator'),
                                  selected:
                                      _filter == _HistoryFilter.calculator,
                                  onSelected: (_) => setState(
                                    () => _filter = _HistoryFilter.calculator,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ChoiceChip(
                                  label: const Text('Tools'),
                                  selected: _filter == _HistoryFilter.tools,
                                  onSelected: (_) => setState(
                                    () => _filter = _HistoryFilter.tools,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: filtered.isEmpty
                          ? KEmptyState(
                              icon: Icons.history_rounded,
                              title: history.isEmpty
                                  ? 'No calculations yet'
                                  : 'No matching history entries',
                              description: history.isEmpty
                                  ? 'Completed calculations from Calculator or specialized tools will appear here.'
                                  : 'Try clearing your search query or switching filter tabs.',
                              actionLabel: history.isNotEmpty
                                  ? 'Reset Filter'
                                  : 'Start calculating',
                              onAction: history.isNotEmpty
                                  ? () {
                                      setState(() {
                                        _searchController.clear();
                                        _query = '';
                                        _filter = _HistoryFilter.all;
                                      });
                                    }
                                  : () => context.go('/'),
                            )
                          : isWebGrid
                          ? GridView.builder(
                              padding: const EdgeInsets.all(KSpacing.md),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 460,
                                    mainAxisExtent: 156,
                                    crossAxisSpacing: KSpacing.md,
                                    mainAxisSpacing: KSpacing.md,
                                  ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) => _buildCard(
                                filtered[index],
                                palette,
                                primaryColor,
                                textPrimary,
                                textSecondary,
                                notifier,
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(KSpacing.md),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: KSpacing.sm),
                              itemBuilder: (context, index) => _buildCard(
                                filtered[index],
                                palette,
                                primaryColor,
                                textPrimary,
                                textSecondary,
                                notifier,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCard(
    HistoryEntryV2 entry,
    dynamic palette,
    Color primaryColor,
    Color textPrimary,
    Color textSecondary,
    HistoryNotifier notifier,
  ) {
    final timeStr = DateFormat('MMM d, h:mm a').format(entry.timestamp);
    return KGlassCard(
      onTap: () => _restoreEntry(entry),
      padding: const EdgeInsets.all(KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color:
                      (entry.toolRoute != null ? primaryColor : textSecondary)
                          .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.toolRoute != null ? 'TOOL' : timeStr,
                  style: TextStyle(
                    color: entry.toolRoute != null
                        ? primaryColor
                        : textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (entry.toolRoute != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    timeStr,
                    style: TextStyle(color: textSecondary, fontSize: 11),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ] else
                const Spacer(),
              IconButton(
                tooltip: 'Restore & Open',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.replay_rounded, size: 17, color: primaryColor),
                onPressed: () => _restoreEntry(entry),
              ),
              IconButton(
                tooltip: 'Copy',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.copy_rounded, size: 16, color: textSecondary),
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${entry.expression} = ${entry.result}',
                    ),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Copied calculation to clipboard'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Share as Image',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.image_outlined,
                  size: 16,
                  color: textSecondary,
                ),
                onPressed: () {
                  final shareData = ToolShareAdapter.fromHistoryEntry(
                    entry,
                    context: context,
                  );
                  ShareImagePreviewDialog.show(context, shareData);
                },
              ),
              IconButton(
                tooltip: 'Delete',
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 16, color: textSecondary),
                onPressed: () => notifier.delete(entry.id),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            entry.expression,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: textSecondary, fontSize: 13.5),
          ),
          const SizedBox(height: 2),
          Text(
            '= ${entry.result}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: primaryColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
