import 'package:flutter/material.dart';

import '../../../domain/tool_definition.dart';

enum MathFieldType {
  number,
  integer,
  text,
  choice,
}

class MathFieldChoice {
  final String value;
  final String label;

  const MathFieldChoice(this.value, this.label);
}

class MathFieldSpec {
  final String key;
  final String label;
  final MathFieldType type;
  final String defaultValue;
  final String? hint;
  final String? suffix;
  final List<MathFieldChoice> choices;
  final bool Function(Map<String, String> values)? visibleWhen;
  final String Function(Map<String, String> values)? dynamicLabel;

  const MathFieldSpec({
    required this.key,
    required this.label,
    required this.type,
    required this.defaultValue,
    this.hint,
    this.suffix,
    this.choices = const [],
    this.visibleWhen,
    this.dynamicLabel,
  });

  factory MathFieldSpec.number({
    required String key,
    required String label,
    required String defaultValue,
    String? hint,
    String? suffix,
    bool Function(Map<String, String> values)? visibleWhen,
    String Function(Map<String, String> values)? dynamicLabel,
  }) =>
      MathFieldSpec(
        key: key,
        label: label,
        type: MathFieldType.number,
        defaultValue: defaultValue,
        hint: hint,
        suffix: suffix,
        visibleWhen: visibleWhen,
        dynamicLabel: dynamicLabel,
      );

  factory MathFieldSpec.integer({
    required String key,
    required String label,
    required String defaultValue,
    String? hint,
    String? suffix,
    bool Function(Map<String, String> values)? visibleWhen,
    String Function(Map<String, String> values)? dynamicLabel,
  }) =>
      MathFieldSpec(
        key: key,
        label: label,
        type: MathFieldType.integer,
        defaultValue: defaultValue,
        hint: hint,
        suffix: suffix,
        visibleWhen: visibleWhen,
        dynamicLabel: dynamicLabel,
      );

  factory MathFieldSpec.text({
    required String key,
    required String label,
    required String defaultValue,
    String? hint,
    String? suffix,
    bool Function(Map<String, String> values)? visibleWhen,
    String Function(Map<String, String> values)? dynamicLabel,
  }) =>
      MathFieldSpec(
        key: key,
        label: label,
        type: MathFieldType.text,
        defaultValue: defaultValue,
        hint: hint,
        suffix: suffix,
        visibleWhen: visibleWhen,
        dynamicLabel: dynamicLabel,
      );

  factory MathFieldSpec.choice({
    required String key,
    required String label,
    required String defaultValue,
    required List<MathFieldChoice> choices,
    bool Function(Map<String, String> values)? visibleWhen,
  }) =>
      MathFieldSpec(
        key: key,
        label: label,
        type: MathFieldType.choice,
        defaultValue: defaultValue,
        choices: choices,
        visibleWhen: visibleWhen,
      );
}

class MathPreset {
  final String label;
  final Map<String, String> values;

  const MathPreset(this.label, this.values);
}

class MathStatItem {
  final String label;
  final String value;
  final String? unit;
  final bool highlighted;

  const MathStatItem(
    this.label,
    this.value, {
    this.unit,
    this.highlighted = false,
  });
}

class MathToolOutput {
  final String primaryLabel;
  final String primaryValue;
  final String? secondaryLabel;
  final String? secondaryValue;
  final String? formula;
  final String? substitution;
  final String? details;
  final List<MathStatItem> stats;
  final String? historyExpression;
  final String? historyResult;

  const MathToolOutput({
    required this.primaryLabel,
    required this.primaryValue,
    this.secondaryLabel,
    this.secondaryValue,
    this.formula,
    this.substitution,
    this.details,
    this.stats = const [],
    this.historyExpression,
    this.historyResult,
  });
}

class MathToolSpec {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final ToolSubcategory subcategory;
  final List<String> keywords;
  final String? formula;
  final List<MathFieldSpec> fields;
  final List<MathPreset> presets;
  final MathToolOutput Function(Map<String, String> values) compute;

  const MathToolSpec({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.subcategory,
    required this.keywords,
    this.formula,
    required this.fields,
    this.presets = const [],
    required this.compute,
  });

  String get route => '/tools/math/$id';

  ToolDefinition toToolDefinition() => ToolDefinition(
        id: id,
        title: title,
        description: description,
        icon: icon,
        category: ToolCategory.mathematics,
        subcategory: subcategory,
        route: route,
        keywords: keywords,
      );

  static double reqNum(Map<String, String> values, String key, String label) {
    final raw = (values[key] ?? '').trim();
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) {
      throw ArgumentError('Enter a valid number for $label');
    }
    return parsed;
  }

  static int reqInt(Map<String, String> values, String key, String label) {
    final raw = (values[key] ?? '').trim();
    final parsed = int.tryParse(raw);
    if (parsed == null) {
      throw ArgumentError('Enter a valid integer for $label');
    }
    return parsed;
  }

  static String reqStr(Map<String, String> values, String key, String label) {
    final raw = (values[key] ?? '').trim();
    if (raw.isEmpty) {
      throw ArgumentError('$label cannot be empty');
    }
    return raw;
  }

  static String fmt(num v, {int decimals = 6}) {
    if (v.isNaN) return 'NaN';
    if (v.isInfinite) return v.isNegative ? '-∞' : '∞';
    final d = v.toDouble();
    if (d.abs() < 1e-12) return '0';
    if ((d - d.roundToDouble()).abs() < 1e-10 && d.abs() < 1e14) {
      return d.round().toString();
    }
    if (d.abs() < 1e-6 || d.abs() >= 1e13) {
      final exp = d.toStringAsExponential(4);
      final parts = exp.split('e');
      var mant = parts[0];
      if (mant.contains('.')) {
        mant = mant.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
      }
      return '${mant}e${parts[1]}';
    }
    return d
        .toStringAsFixed(decimals)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}
