import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/k_spacing.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/providers/platform_layout_provider.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/k_empty_state.dart';
import '../../../core/widgets/k_tool_card.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../application/recent_tools_provider.dart';
import '../application/tool_search_engine.dart';
import '../data/tools_registry.dart';
import '../domain/tool_definition.dart';

class AllToolsScreen extends ConsumerStatefulWidget {
  const AllToolsScreen({super.key});

  @override
  ConsumerState<AllToolsScreen> createState() => _AllToolsScreenState();
}

class _AllToolsScreenState extends ConsumerState<AllToolsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  ToolCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<ToolDefinition> _filterTools(List<ToolDefinition> basePool) {
    final categoryFiltered = _selectedCategory == null
        ? basePool
        : basePool.where((t) => t.category == _selectedCategory).toList();
    if (_searchQuery.isEmpty) return categoryFiltered;
    return ToolSearchEngine.search(_searchQuery, categoryFiltered);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    final recents = ref.watch(recentToolsProvider);
    final favorites = ref.watch(favoritesProvider);

    final filteredAll = _filterTools(ToolsRegistry.allTools);
    final favoriteTools = _filterTools(
      favorites
          .map(ToolsRegistry.getToolById)
          .whereType<ToolDefinition>()
          .toList(),
    );
    final recentTools = _filterTools(
      recents
          .map((item) => ToolsRegistry.getToolById(item.toolId))
          .whereType<ToolDefinition>()
          .toList(),
    );

    final activeCategories = ToolCategory.values
        .where((c) => ToolsRegistry.getToolsByCategory(c).isNotEmpty)
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('All Tools Directory'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safeBackFromUri(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: primaryColor,
          unselectedLabelColor: textSecondary,
          indicatorColor: primaryColor,
          tabs: [
            Tab(text: 'All Tools (${filteredAll.length})'),
            const Tab(text: 'Favorites'),
            const Tab(text: 'Recent'),
          ],
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWebGrid =
                useWebWorkspace(ref, constraints.maxWidth) &&
                constraints.maxWidth >= 680;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    KSpacing.md,
                    KSpacing.md,
                    KSpacing.md,
                    KSpacing.xs,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWebGrid ? 1280 : double.infinity,
                      ),
                      child: Column(
                        children: [
                          TextField(
                            controller: _searchController,
                            style: TextStyle(color: textPrimary),
                            decoration: InputDecoration(
                              hintText:
                                  'Search ${ToolsRegistry.allTools.length} tools...',
                              hintStyle: TextStyle(color: textSecondary),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: primaryColor,
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _searchController.clear();
                                          _searchQuery = '';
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
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: KSpacing.md,
                                vertical: KSpacing.sm,
                              ),
                            ),
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val.trim();
                              });
                            },
                          ),
                          const SizedBox(height: KSpacing.sm),
                          SizedBox(
                            height:
                                32 + MediaQuery.textScalerOf(context).scale(24),
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: const Text('All'),
                                    selected: _selectedCategory == null,
                                    onSelected: (_) {
                                      setState(() => _selectedCategory = null);
                                    },
                                  ),
                                ),
                                ...activeCategories.map((cat) {
                                  final selected = _selectedCategory == cat;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      avatar: Icon(
                                        cat.icon,
                                        size: 15,
                                        color: selected
                                            ? primaryColor
                                            : textSecondary,
                                      ),
                                      label: Text(cat.displayName),
                                      selected: selected,
                                      onSelected: (_) {
                                        setState(() {
                                          _selectedCategory = selected
                                              ? null
                                              : cat;
                                        });
                                      },
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: KSpacing.xs),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWebGrid ? 1280 : double.infinity,
                      ),
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildToolCollection(
                            context,
                            filteredAll,
                            isWebGrid: isWebGrid,
                            emptyTitle: 'No matching tools',
                            emptyDesc: 'Try another keyword or clear your active category filter.',
                            suggestions: const [
                              'quadratic',
                              'matrix',
                              'mortgage',
                              'ohm',
                              'molarity',
                            ],
                            onReset: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                                _selectedCategory = null;
                              });
                            },
                          ),
                          _buildToolCollection(
                            context,
                            favoriteTools,
                            isWebGrid: isWebGrid,
                            emptyTitle: 'No favorite calculators starred yet',
                            emptyDesc: 'Tap the star icon in any calculator header to pin it here for quick access.',
                          ),
                          _buildToolCollection(
                            context,
                            recentTools,
                            isWebGrid: isWebGrid,
                            emptyTitle: 'No recent tools recorded',
                            emptyDesc: 'Tools you open will automatically appear here.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildToolCollection(
    BuildContext context,
    List<ToolDefinition> tools, {
    required bool isWebGrid,
    required String emptyTitle,
    required String emptyDesc,
    List<String>? suggestions,
    VoidCallback? onReset,
  }) {
    if (tools.isEmpty) {
      return SingleChildScrollView(
        child: KEmptyState(
          icon: Icons.search_off_rounded,
          title: emptyTitle,
          description: emptyDesc,
          suggestions: suggestions,
          onSuggestionSelected: (s) {
            setState(() {
              _searchController.text = s;
              _searchQuery = s;
            });
          },
          actionLabel: onReset != null ? 'Reset Filters' : null,
          onAction: onReset,
        ),
      );
    }

    if (isWebGrid) {
      return GridView.builder(
        padding: const EdgeInsets.all(KSpacing.md),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 72 + MediaQuery.textScalerOf(context).scale(64),
          crossAxisSpacing: KSpacing.md,
          mainAxisSpacing: KSpacing.md,
        ),
        itemCount: tools.length,
        itemBuilder: (context, index) {
          final tool = tools[index];
          return KToolCard(
            tool: tool,
            showCategoryBadge: true,
            onTap: () => context.push(tool.route),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(KSpacing.md),
      itemCount: tools.length,
      separatorBuilder: (_, __) => const SizedBox(height: KSpacing.sm),
      itemBuilder: (context, index) {
        final tool = tools[index];
        return KToolCard(tool: tool, onTap: () => context.push(tool.route));
      },
    );
  }
}
