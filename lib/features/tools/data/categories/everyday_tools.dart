import 'package:flutter/material.dart';

import '../../domain/tool_definition.dart';

final List<ToolDefinition> everydayTools = [
  const ToolDefinition(
    id: 'discount_calculator',
    title: 'Discount Calculator',
    description: 'Calculate final checkout prices, applied savings, and total discount amount',
    icon: Icons.coffee_outlined,
    category: ToolCategory.everyday,
    subcategory: ToolSubcategory.general,
    route: '/tools/everyday/discount_calculator',
    keywords: ['everyday', 'quick', 'practical', 'utility'],
  ),
  const ToolDefinition(
    id: 'fuel_cost',
    title: 'Fuel Cost Calculator',
    description:
        'Compute trip fuel consumption, required volume, and total travel cost',
    icon: Icons.coffee_outlined,
    category: ToolCategory.everyday,
    subcategory: ToolSubcategory.general,
    route: '/tools/everyday/fuel_cost',
    keywords: ['everyday', 'quick', 'practical', 'utility'],
  ),
  const ToolDefinition(
    id: 'percentage_calculator',
    title: 'Percentage Calculator',
    description: 'Compute percent of values, proportions, and percentage increase/decrease.',
    icon: Icons.coffee_outlined,
    category: ToolCategory.everyday,
    subcategory: ToolSubcategory.general,
    route: '/tools/everyday/percentage_calculator',
    keywords: ['everyday', 'quick', 'practical', 'utility'],
  ),
  const ToolDefinition(
    id: 'tip_calculator',
    title: 'Tip Calculator',
    description: 'Calculate gratuity and split dining checks evenly per person',
    icon: Icons.coffee_outlined,
    category: ToolCategory.everyday,
    subcategory: ToolSubcategory.general,
    route: '/tools/everyday/tip_calculator',
    keywords: ['everyday', 'quick', 'practical', 'utility'],
  ),
  const ToolDefinition(
    id: 'unit_price',
    title: 'Unit Price Comparison',
    description: 'Find the best deal by comparing price per unit across packaging sizes.',
    icon: Icons.coffee_outlined,
    category: ToolCategory.everyday,
    subcategory: ToolSubcategory.general,
    route: '/tools/everyday/unit_price',
    keywords: ['everyday', 'quick', 'practical', 'utility'],
  ),
];
