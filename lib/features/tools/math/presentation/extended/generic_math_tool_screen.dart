import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/constants/k_colors.dart';
import '../../../../../core/constants/k_spacing.dart';
import '../../../../../core/widgets/k_glass_card.dart';
import '../../../../../core/widgets/k_stat_row.dart';
import '../../../../../core/widgets/premium_numeric_field.dart';
import '../../../../../core/widgets/result_display_card.dart';
import '../../../../../core/widgets/tool_page_scaffold.dart';
import '../../../../history/providers/history_provider.dart';
import 'math_tool_spec.dart';

import 'package:kreatecalc/core/navigation/safe_navigation.dart';

/// Shared declarative UI runner for extended mathematics tools.
class GenericMathToolScreen extends ConsumerStatefulWidget {
  final MathToolSpec spec;
  final String? initialStateJson;

  const GenericMathToolScreen({
    super.key,
    required this.spec,
    this.initialStateJson,
  });

  @override
  ConsumerState<GenericMathToolScreen> createState() =>
      _GenericMathToolScreenState();
}

class _GenericMathToolScreenState extends ConsumerState<GenericMathToolScreen> {
  late Map<String, String> _values;

  @override
  void initState() {
    super.initState();
    _initDefaults(widget.initialStateJson);
  }

  @override
  void didUpdateWidget(covariant GenericMathToolScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spec.id != widget.spec.id ||
        oldWidget.initialStateJson != widget.initialStateJson) {
      _initDefaults(widget.initialStateJson);
    }
  }

  void _initDefaults(String? stateJson) {
    _values = {for (final f in widget.spec.fields) f.key: f.defaultValue};
    if (stateJson != null && stateJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(stateJson) as Map<String, dynamic>;
        for (final f in widget.spec.fields) {
          if (decoded.containsKey(f.key) && decoded[f.key] != null) {
            _values[f.key] = decoded[f.key].toString();
          }
        }
      } catch (_) {}
    }
  }

  void _reset() {
    setState(() {
      _values = {for (final f in widget.spec.fields) f.key: f.defaultValue};
    });
  }

  void _applyPreset(MathPreset preset) {
    setState(() {
      for (final entry in preset.values.entries) {
        _values[entry.key] = entry.value;
      }
    });
  }

  void _saveHistory(MathToolOutput? output) {
    if (output == null) return;
    try {
      final stateJson = jsonEncode(_values);
      ref
          .read(historyProvider.notifier)
          .add(
            output.historyExpression ?? widget.spec.title,
            output.historyResult ?? output.primaryValue,
            toolRoute: widget.spec.route,
            toolStateJson: stateJson,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved calculation to history'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    MathToolOutput? output;
    String? errorMsg;

    try {
      output = widget.spec.compute(_values);
    } catch (e) {
      errorMsg = e
          .toString()
          .replaceFirst('Invalid argument(s): ', '')
          .replaceFirst('FormatException: ', '');
    }

    final primaryColor = KColors.primaryAdaptive(context);
    final textSecondary = KColors.textSecondaryAdaptive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final visibleFields = widget.spec.fields
        .where((f) => f.visibleWhen == null || f.visibleWhen!(_values))
        .toList();

    final inputs = <Widget>[
      if (widget.spec.presets.isNotEmpty) ...[
        Wrap(
          spacing: KSpacing.xs,
          runSpacing: KSpacing.xs,
          children: widget.spec.presets
              .map(
                (p) => ActionChip(
                  label: Text(p.label, style: const TextStyle(fontSize: 12)),
                  onPressed: () => _applyPreset(p),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: KSpacing.md),
      ],
      for (int i = 0; i < visibleFields.length; i++) ...[
        _buildField(
          context,
          visibleFields[i],
          primaryColor,
          textSecondary,
          isDark,
        ),
        if (i < visibleFields.length - 1) const SizedBox(height: KSpacing.md),
      ],
    ];

    final results = <Widget>[
      if (errorMsg != null)
        ResultDisplayCard(
          label: 'Input Validation',
          value: 'Check Inputs',
          details: errorMsg,
          isError: true,
          onReset: _reset,
        )
      else if (output != null) ...[
        ResultDisplayCard(
          label: output.primaryLabel,
          value: output.primaryValue,
          secondaryLabel: output.secondaryLabel,
          secondaryValue: output.secondaryValue,
          formula: output.formula ?? widget.spec.formula,
          substitution: output.substitution,
          details: output.details,
          onReset: _reset,
        ),
        if (output.stats.isNotEmpty) ...[
          const SizedBox(height: KSpacing.md),
          KGlassCard(
            padding: const EdgeInsets.all(KSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: output.stats
                  .map(
                    (s) => KStatRow(
                      label: s.label,
                      value: s.value,
                      unit: s.unit,
                      isHighlighted: s.highlighted,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    ];

    return ToolPageScaffold(
      toolId: widget.spec.id,
      title: widget.spec.title,
      description: widget.spec.description,
      icon: widget.spec.icon,
      onBack: () => context.safeBackFromUri(),
      onRefresh: _reset,
      onSave: output != null ? () => _saveHistory(output) : null,
      inputs: inputs,
      results: results,
    );
  }

  Widget _buildField(
    BuildContext context,
    MathFieldSpec field,
    Color primaryColor,
    Color textSecondary,
    bool isDark,
  ) {
    final currentVal = _values[field.key] ?? field.defaultValue;
    final label = field.dynamicLabel != null
        ? field.dynamicLabel!(_values)
        : field.label;

    if (field.type == MathFieldType.choice) {
      final useSegmented =
          field.choices.length <= 3 &&
          field.choices.every((c) => c.label.length <= 12);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: KSpacing.xs),
          if (useSegmented)
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: field.choices
                    .map(
                      (c) => ButtonSegment<String>(
                        value: c.value,
                        label: Text(c.label, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                selected: {currentVal},
                onSelectionChanged: (sel) {
                  setState(() => _values[field.key] = sel.first);
                },
              ),
            )
          else
            DropdownButtonFormField<String>(
              key: ValueKey('${widget.spec.id}_${field.key}_$currentVal'),
              isExpanded: true,
              initialValue: field.choices.any((c) => c.value == currentVal)
                  ? currentVal
                  : field.choices.first.value,
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark ? Colors.black26 : Colors.black12,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: KSpacing.md,
                  vertical: KSpacing.sm,
                ),
              ),
              items: field.choices
                  .map(
                    (c) => DropdownMenuItem<String>(
                      value: c.value,
                      child: Text(c.label, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _values[field.key] = val);
                }
              },
            ),
        ],
      );
    }

    final TextInputType kbType;
    switch (field.type) {
      case MathFieldType.number:
        kbType = const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        );
        break;
      case MathFieldType.integer:
        kbType = const TextInputType.numberWithOptions(signed: true);
        break;
      case MathFieldType.text:
      case MathFieldType.choice:
        kbType = TextInputType.text;
        break;
    }

    return PremiumNumericField(
      key: ValueKey('${widget.spec.id}_${field.key}'),
      label: label,
      value: currentVal,
      hint: field.hint,
      suffix: field.suffix,
      keyboardType: kbType,
      onChanged: (val) => setState(() => _values[field.key] = val),
    );
  }
}
