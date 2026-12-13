import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../features/tools/application/tool_search_engine.dart';
import '../../features/tools/data/tools_registry.dart';
import '../../features/tools/domain/tool_definition.dart';
import '../constants/k_radius.dart';
import '../constants/k_spacing.dart';
import '../theme/k_theme_extension.dart';
import 'k_glass_card.dart';

class QuickLauncherDialog extends StatefulWidget {
  const QuickLauncherDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const QuickLauncherDialog(),
    );
  }

  @override
  State<QuickLauncherDialog> createState() => _QuickLauncherDialogState();
}

class _QuickLauncherDialogState extends State<QuickLauncherDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<ToolDefinition> _results = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _results = ToolsRegistry.allTools.take(8).toList();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      if (query.isEmpty) {
        _results = ToolsRegistry.allTools.take(8).toList();
      } else {
        _results = ToolSearchEngine.search(query).take(10).toList();
      }
      _selectedIndex = 0;
    });
  }

  void _launchTool(ToolDefinition tool) {
    Navigator.of(context).pop();
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(tool.route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () {
          if (_results.isNotEmpty) {
            setState(() {
              _selectedIndex = (_selectedIndex + 1) % _results.length;
            });
          }
        },
        const SingleActivator(LogicalKeyboardKey.arrowUp): () {
          if (_results.isNotEmpty) {
            setState(() {
              _selectedIndex =
                  (_selectedIndex - 1 + _results.length) % _results.length;
            });
          }
        },
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (_results.isNotEmpty && _selectedIndex < _results.length) {
            _launchTool(_results[_selectedIndex]);
          }
        },
        const SingleActivator(LogicalKeyboardKey.escape): () {
          Navigator.of(context).pop();
        },
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580, maxHeight: 520),
          child: KGlassCard(
            padding: const EdgeInsets.all(KSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: TextStyle(color: textPrimary, fontSize: 16),
                  onSubmitted: (_) {
                    if (_results.isNotEmpty &&
                        _selectedIndex < _results.length) {
                      _launchTool(_results[_selectedIndex]);
                    }
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Search ${ToolsRegistry.allTools.length} tools, formulas, units...',
                    prefixIcon: Icon(Icons.search_rounded, color: primaryColor),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () => _searchController.clear(),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: Chip(
                              label: Text(
                                '↑↓ · Enter',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: textSecondary,
                                ),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                    filled: true,
                    fillColor: palette.inputBg,
                    border: OutlineInputBorder(
                      borderRadius: KRadius.mdRadius,
                      borderSide: BorderSide(color: palette.glassBorder),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: KSpacing.md,
                      vertical: KSpacing.sm,
                    ),
                  ),
                ),
                const SizedBox(height: KSpacing.md),
                Flexible(
                  child: _results.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(KSpacing.lg),
                          child: Text(
                            'No matching calculators found',
                            style: TextStyle(color: textSecondary),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          itemCount: _results.length,
                          separatorBuilder: (_, __) =>
                              Divider(height: 1, color: palette.glassBorder),
                          itemBuilder: (context, index) {
                            final tool = _results[index];
                            final isSelected = index == _selectedIndex;
                            return ListTile(
                              selected: isSelected,
                              selectedTileColor: primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              leading: Icon(tool.icon, color: primaryColor),
                              title: Text(
                                tool.title,
                                style: TextStyle(
                                  color: textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                tool.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tool.category.displayName,
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              onTap: () => _launchTool(tool),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
