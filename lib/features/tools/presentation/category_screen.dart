import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/k_spacing.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/k_empty_state.dart';
import '../../../core/widgets/k_tool_card.dart';
import '../application/tool_search_engine.dart';
import '../data/tools_registry.dart';
import '../domain/tool_definition.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  final ToolCategory category;

  const CategoryScreen({super.key, required this.category});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final categoryTools = ToolsRegistry.getToolsByCategory(widget.category);
    final filtered = _query.isEmpty
        ? categoryTools
        : ToolSearchEngine.search(_query, categoryTools);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(widget.category.displayName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safeBackFromUri(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: KSpacing.md),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${categoryTools.length} tools',
                  style: TextStyle(
                    color: palette.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWebGrid =
                useWebWorkspace(ref, constraints.maxWidth) &&
                    constraints.maxWidth >= 680;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWebGrid ? 1280 : double.infinity,
                ),
                child: Column(
                  children: [
                    if (categoryTools.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          KSpacing.md,
                          KSpacing.sm,
                          KSpacing.md,
                          KSpacing.xs,
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(color: palette.textPrimary),
                          decoration: InputDecoration(
                            hintText:
                                'Filter ${widget.category.displayName.toLowerCase()} tools...',
                            hintStyle: TextStyle(color: palette.textSecondary),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: palette.primary,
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
                              borderSide: BorderSide(color: palette.glassBorder),
                            ),
                          ),
                          onChanged: (v) => setState(() => _query = v.trim()),
                        ),
                      ),
                    Expanded(
                      child: filtered.isEmpty
                          ? KEmptyState(
                              icon: widget.category.icon,
                              title: categoryTools.isEmpty
                                  ? 'No tools in this category yet'
                                  : 'No matching tools',
                              description: categoryTools.isEmpty
                                  ? 'Browse all calculators from the hub.'
                                  : 'Clear your filter to view all ${categoryTools.length} tools.',
                              actionLabel:
                                  _query.isNotEmpty ? 'Clear Filter' : null,
                              onAction: _query.isNotEmpty
                                  ? () {
                                      setState(() {
                                        _searchController.clear();
                                        _query = '';
                                      });
                                    }
                                  : null,
                            )
                          : isWebGrid
                              ? GridView.builder(
                                  padding: const EdgeInsets.all(KSpacing.md),
                                  gridDelegate:
                                      const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 380,
                                    mainAxisExtent: 118,
                                    crossAxisSpacing: KSpacing.md,
                                    mainAxisSpacing: KSpacing.md,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final tool = filtered[index];
                                    return KToolCard(
                                      tool: tool,
                                      showCategoryBadge: true,
                                      onTap: () => context.push(tool.route),
                                    );
                                  },
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.all(KSpacing.md),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: KSpacing.sm),
                                  itemBuilder: (context, index) {
                                    final tool = filtered[index];
                                    return KToolCard(
                                      tool: tool,
                                      onTap: () => context.push(tool.route),
                                    );
                                  },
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
}
