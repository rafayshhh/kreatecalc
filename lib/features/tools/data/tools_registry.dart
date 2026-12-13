import 'categories/mathematics_tools.dart';
import 'categories/statistics_tools.dart';
import 'categories/physics_tools.dart';
import 'categories/engineering_tools.dart';
import 'categories/chemistry_tools.dart';
import 'categories/finance_tools.dart';
import 'categories/everyday_tools.dart';
import 'categories/date_time_tools.dart';
import 'categories/developer_tools.dart';
import 'categories/conversion_tools.dart';

import '../domain/tool_definition.dart';

/// Centralized registry of all 200 specialized mathematical, scientific,
/// engineering, and everyday calculation tools.
class ToolsRegistry {
  ToolsRegistry._();

  static final List<ToolDefinition> allTools = List.unmodifiable([
    ...mathematicsTools,
    ...statisticsTools,
    ...physicsTools,
    ...engineeringTools,
    ...chemistryTools,
    ...financeTools,
    ...everydayTools,
    ...date_timeTools,
    ...developerTools,
    ...conversionTools,
  ]);

  /// Filter tools by top-level category.
  static List<ToolDefinition> getByCategory(ToolCategory category) {
    return allTools.where((t) => t.category == category).toList();
  }

  /// Search tools by unique ID.
  static ToolDefinition? getById(String id) {
    return _byId[id];
  }

  static final Map<String, ToolDefinition> _byId = Map.unmodifiable({
    for (final tool in allTools) tool.id: tool,
  });

  /// Search tools by route.
  static ToolDefinition? getByRoute(String route) {
    try {
      return allTools.firstWhere((t) => t.route == route);
    } catch (_) {
      return null;
    }
  }

  static List<ToolDefinition> get tools => allTools;

  static ToolDefinition? getToolById(String id) => getById(id);

  static List<ToolDefinition> getToolsByCategory(ToolCategory category) {
    return allTools.where((t) => t.category == category).toList();
  }

  static List<ToolDefinition> getRelatedTools(String toolId, {int limit = 4}) {
    final current = getById(toolId);
    if (current == null) {
      return allTools
          .where(
            (t) =>
                t.category == ToolCategory.everyday ||
                t.category == ToolCategory.finance,
          )
          .take(limit)
          .toList();
    }
    return allTools
        .where(
          (t) =>
              t.id != current.id &&
              (t.category == current.category ||
                  t.subcategory == current.subcategory),
        )
        .take(limit)
        .toList();
  }
}

typedef ToolRegistry = ToolsRegistry;
