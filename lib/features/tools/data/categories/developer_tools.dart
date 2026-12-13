import 'package:flutter/material.dart';

import '../../domain/tool_definition.dart';

final List<ToolDefinition> developerTools = [
  const ToolDefinition(
    id: 'bitwise',
    title: 'Bitwise Logic Operations',
    description: 'Perform bitwise AND, OR, XOR, NOT, NAND, NOR, and bitshifts across configurable bit widths.',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/bitwise',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
  const ToolDefinition(
    id: 'color_converter',
    title: 'RGB ↔ HEX Converter',
    description: 'Convert between CSS RGB/RGBA, HEX, and HEXA formats with real-time preview swatch',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/color_converter',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
  const ToolDefinition(
    id: 'data_transfer',
    title: 'Data Transfer Time',
    description: 'Compute download/upload ETA based on file size and connection bandwidth.',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/data_transfer',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
  const ToolDefinition(
    id: 'developer_utilities',
    title: 'Developer Utilities',
    description:
        'Format JSON, minify strings, URL encode/decode, and Base64 convert.',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/developer_utilities',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
  const ToolDefinition(
    id: 'number_base',
    title: 'Number Base Converter',
    description: 'Convert values between Binary, Octal, Decimal, Hexadecimal, and arbitrary radix (2-36)',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/number_base',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
  const ToolDefinition(
    id: 'unix_timestamp',
    title: 'Unix Timestamp Converter',
    description: 'Convert between Unix epoch integer seconds/milliseconds and human date strings.',
    icon: Icons.terminal_outlined,
    category: ToolCategory.developer,
    subcategory: ToolSubcategory.developerUtils,
    route: '/tools/developer/unix_timestamp',
    keywords: ['developer', 'binary', 'hex', 'bitwise', 'programming', 'cs'],
  ),
];
