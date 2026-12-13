import 'package:flutter/material.dart';

import '../../domain/tool_definition.dart';

final List<ToolDefinition> conversionTools = [
  const ToolDefinition(
    id: 'unit_converter',
    title: 'UnitConverter',
    description: 'Calculation tool for UnitConverter',
    icon: Icons.swap_horiz_outlined,
    category: ToolCategory.conversion,
    subcategory: ToolSubcategory.general,
    route: '/tools/unit_converter',
    keywords: ['converter', 'units', 'metric', 'imperial', 'length', 'mass'],
  ),
];
