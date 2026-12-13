import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/k_spacing.dart';
import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/k_empty_state.dart';
import '../../../core/widgets/k_glass_card.dart';
import '../../../core/widgets/k_tool_card.dart';
import '../application/recent_tools_provider.dart';
import '../application/tool_recommendations.dart';
import '../application/tool_search_engine.dart';
import '../data/tools_registry.dart';
import '../domain/tool_definition.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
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
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    final recents = ref.watch(recentToolsProvider);
    final recommendations = ToolRecommendations.getRecommendations(recents, 6);
    final activeCategories = ToolCategory.values
        .where((c) => ToolsRegistry.getToolsByCategory(c).isNotEmpty)
        .toList();

    final searchResults = _query.isEmpty
        ? const <ToolDefinition>[]
        : ToolSearchEngine.search(_query);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Toolbox Hub'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt_rounded),
            tooltip: 'All Tools Directory',
            onPressed: () => context.push('/tools/directory'),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWebLayout =
                useWebWorkspace(ref, constraints.maxWidth) &&
                constraints.maxWidth >= 680;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWebLayout ? 1280 : double.infinity,
                ),
                child: ListView(
                  padding: const EdgeInsets.all(KSpacing.md),
                  children: [
                    // Hero Banner
                    KGlassCard(
                      padding: EdgeInsets.all(
                        isWebLayout ? KSpacing.lg : KSpacing.md,
                      ),
                      child: constraints.maxWidth < 400
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        Icons.explore_rounded,
                                        color: primaryColor,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: KSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${ToolsRegistry.allTools.length} Specialized Calculators',
                                            style: TextStyle(
                                              color: textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'From physics & chemistry to finance & everyday math',
                                            style: TextStyle(
                                              color: textSecondary,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: KSpacing.sm),
                                FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/tools/directory'),
                                  icon: const Icon(
                                    Icons.apps_rounded,
                                    size: 17,
                                  ),
                                  label: const Text('Browse All'),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: primaryColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.explore_rounded,
                                    color: primaryColor,
                                    size: isWebLayout ? 32 : 28,
                                  ),
                                ),
                                const SizedBox(width: KSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${ToolsRegistry.allTools.length} Specialized Calculators',
                                        style: TextStyle(
                                          color: textPrimary,
                                          fontWeight: FontWeight.bold,
                                          fontSize: isWebLayout ? 20 : 16,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        isWebLayout
                                            ? 'Precision web workspace spanning mathematics, physics, engineering, chemistry, finance & CS'
                                            : 'From physics & chemistry to finance & everyday math',
                                        style: TextStyle(
                                          color: textSecondary,
                                          fontSize: isWebLayout ? 13 : 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: KSpacing.sm),
                                FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/tools/directory'),
                                  icon: const Icon(
                                    Icons.apps_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Browse All'),
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(height: KSpacing.md),

                    // Instant Search Input
                    TextField(
                      controller: _searchController,
                      style: TextStyle(color: textPrimary),
                      decoration: InputDecoration(
                        hintText:
                            'Quick find across ${ToolsRegistry.allTools.length} tools (e.g. quadratic, bmi, voltage, matrix)...',
                        hintStyle: TextStyle(
                          color: textSecondary,
                          fontSize: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: primaryColor,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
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

                    if (_query.isNotEmpty) ...[
                      const SizedBox(height: KSpacing.md),
                      Text(
                        'SEARCH RESULTS (${searchResults.length})',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: KSpacing.sm),
                      if (searchResults.isEmpty)
                        KEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matching calculators found',
                          description:
                              'Try another formula name, keyword, or subject.',
                          suggestions: const [
                            'loan',
                            'integral',
                            'ohm',
                            'density',
                          ],
                          onSuggestionSelected: (s) {
                            setState(() {
                              _searchController.text = s;
                              _query = s;
                            });
                          },
                        )
                      else if (isWebLayout)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 380,
                                mainAxisExtent:
                                    72 +
                                    MediaQuery.textScalerOf(context).scale(64),
                                crossAxisSpacing: KSpacing.md,
                                mainAxisSpacing: KSpacing.md,
                              ),
                          itemCount: searchResults.length,
                          itemBuilder: (context, i) => KToolCard(
                            tool: searchResults[i],
                            showCategoryBadge: true,
                            onTap: () => context.push(searchResults[i].route),
                          ),
                        )
                      else
                        ...searchResults.map(
                          (tool) => Padding(
                            padding: const EdgeInsets.only(bottom: KSpacing.sm),
                            child: KToolCard(
                              tool: tool,
                              onTap: () => context.push(tool.route),
                            ),
                          ),
                        ),
                    ] else ...[
                      if (recents.isNotEmpty) ...[
                        const SizedBox(height: KSpacing.md),
                        Text(
                          'RECENTLY OPENED',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: KSpacing.xs),
                        SizedBox(
                          height:
                              32 + MediaQuery.textScalerOf(context).scale(24),
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: recents.take(8).map((r) {
                              final tool = ToolsRegistry.getToolById(r.toolId);
                              if (tool == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ActionChip(
                                  avatar: Icon(
                                    tool.icon,
                                    size: 16,
                                    color: primaryColor,
                                  ),
                                  label: Text(
                                    tool.title,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () => context.push(tool.route),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],

                      const SizedBox(height: KSpacing.lg),

                      Text(
                        'EXPLORE CATEGORIES',
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: KSpacing.sm),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: isWebLayout ? 260 : 200,
                          mainAxisExtent:
                              66 + MediaQuery.textScalerOf(context).scale(60),
                          crossAxisSpacing: KSpacing.sm,
                          mainAxisSpacing: KSpacing.sm,
                        ),
                        itemCount: activeCategories.length,
                        itemBuilder: (context, index) {
                          final category = activeCategories[index];
                          final count = ToolsRegistry.getToolsByCategory(
                            category,
                          ).length;

                          return KGlassCard(
                            onTap: () => context.push(
                              '/tools/category/${category.name}',
                            ),
                            padding: const EdgeInsets.all(KSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        category.icon,
                                        color: primaryColor,
                                        size: 20,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.surfaceElevated,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  category.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: KSpacing.lg),

                      if (recommendations.isNotEmpty) ...[
                        Text(
                          'RECOMMENDED FOR YOU',
                          style: TextStyle(
                            color: primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: KSpacing.sm),
                        if (isWebLayout)
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 380,
                                  mainAxisExtent:
                                      72 +
                                      MediaQuery.textScalerOf(context)
                                          .scale(64),
                                  crossAxisSpacing: KSpacing.md,
                                  mainAxisSpacing: KSpacing.md,
                                ),
                            itemCount: recommendations.length,
                            itemBuilder: (context, i) => KToolCard(
                              tool: recommendations[i],
                              showCategoryBadge: true,
                              onTap: () =>
                                  context.push(recommendations[i].route),
                            ),
                          )
                        else
                          ...recommendations.map((tool) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: KSpacing.sm,
                              ),
                              child: KToolCard(
                                tool: tool,
                                onTap: () => context.push(tool.route),
                              ),
                            );
                          }),
                      ],
                    ],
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
