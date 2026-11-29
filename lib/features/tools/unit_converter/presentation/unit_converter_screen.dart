import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/k_spacing.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../core/providers/platform_layout_provider.dart';
import '../../../../core/theme/k_theme_extension.dart';
import '../../../../core/widgets/k_glass_card.dart';
import '../data/unit_registry.dart';
import '../domain/conversion_category.dart';
import '../domain/unit_converter_engine.dart';
import '../domain/unit_definition.dart';
import '../providers/unit_converter_provider.dart';
import 'widgets/category_selector.dart';

class UnitConverterScreen extends ConsumerStatefulWidget {
  final String? categorySlug;
  final String? initialStateJson;

  const UnitConverterScreen({
    super.key,
    this.categorySlug,
    this.initialStateJson,
  });

  @override
  ConsumerState<UnitConverterScreen> createState() =>
      _UnitConverterScreenState();
}

class _UnitConverterScreenState extends ConsumerState<UnitConverterScreen> {
  late final TextEditingController _inputController;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(unitConverterProvider).inputValue;
    _inputController = TextEditingController(text: initial);
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyInitialContext());
  }

  void _applyInitialContext() {
    final notifier = ref.read(unitConverterProvider.notifier);
    if (widget.categorySlug != null && widget.categorySlug!.isNotEmpty) {
      final matchedCat = ConversionCategory.values
          .where((c) => c.name == widget.categorySlug)
          .firstOrNull;
      if (matchedCat != null) {
        notifier.setCategory(matchedCat);
      }
    }
    if (widget.initialStateJson != null &&
        widget.initialStateJson!.isNotEmpty) {
      try {
        final map = jsonDecode(widget.initialStateJson!) as Map<String, dynamic>;
        if (map['inputValue'] != null) {
          notifier.setInputValue(map['inputValue'].toString());
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(unitConverterProvider);
    final notifier = ref.read(unitConverterProvider.notifier);
    final palette = context.kPalette;
    final primaryColor = palette.primary;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    if (_inputController.text != state.inputValue) {
      _inputController.value = TextEditingValue(
        text: state.inputValue,
        selection: TextSelection.collapsed(offset: state.inputValue.length),
      );
    }

    final categoryUnits = UnitRegistry.getUnitsByCategory(state.category);
    final parsedInput = double.tryParse(state.inputValue.replaceAll(',', '').trim());
    ConversionDetail? detail;
    if (parsedInput != null && state.errorMessage == null) {
      try {
        detail = UnitConverterEngine.convertDetailed(
          value: parsedInput,
          source: state.sourceUnit,
          target: state.targetUnit,
        );
      } catch (_) {}
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Unit Converter'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safeBackFromUri(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: KSpacing.sm),
            CategorySelector(
              selectedCategory: state.category,
              onCategorySelected: (cat) => notifier.setCategory(cat),
            ),
            const SizedBox(height: KSpacing.md),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isSplitWeb = useWebWorkspace(ref, constraints.maxWidth) &&
                      constraints.maxWidth >= 820;

                  final converterColumn = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildSourceCard(
                        palette: palette,
                        primaryColor: primaryColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        state: state,
                        notifier: notifier,
                        categoryUnits: categoryUnits,
                      ),
                      const SizedBox(height: KSpacing.sm),
                      Center(
                        child: IconButton.filledTonal(
                          onPressed: () => notifier.swapUnits(),
                          icon: const Icon(Icons.swap_vert_rounded, size: 24),
                          tooltip: 'Swap Units',
                        ),
                      ),
                      const SizedBox(height: KSpacing.sm),
                      _buildTargetCard(
                        context: context,
                        palette: palette,
                        primaryColor: primaryColor,
                        textPrimary: textPrimary,
                        textSecondary: textSecondary,
                        state: state,
                        notifier: notifier,
                        categoryUnits: categoryUnits,
                        formulaText: detail?.formulaDescription,
                      ),
                    ],
                  );

                  final matrixCard = _buildAllUnitsMatrix(
                    context: context,
                    palette: palette,
                    state: state,
                    notifier: notifier,
                    detail: detail,
                  );

                  if (isSplitWeb) {
                    return Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1220),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: KSpacing.lg,
                            vertical: KSpacing.sm,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: SingleChildScrollView(
                                  child: converterColumn,
                                ),
                              ),
                              const SizedBox(width: KSpacing.lg),
                              Expanded(
                                flex: 6,
                                child: matrixCard,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        converterColumn,
                        const SizedBox(height: KSpacing.lg),
                        matrixCard,
                        const SizedBox(height: KSpacing.xl),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceCard({
    required dynamic palette,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
    required UnitConverterState state,
    required UnitConverterNotifier notifier,
    required List<UnitDefinition> categoryUnits,
  }) {
    return KGlassCard(
      padding: const EdgeInsets.all(KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'FROM',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(width: KSpacing.md),
              Expanded(
                child: DropdownButton<UnitDefinition>(
                  isExpanded: true,
                  alignment: Alignment.centerRight,
                  value: state.sourceUnit,
                  underline: const SizedBox.shrink(),
                  dropdownColor: palette.surfaceElevated,
                  items: categoryUnits.map((u) {
                    return DropdownMenuItem(
                      value: u,
                      child: Text(
                        '${u.name} (${u.symbol})',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: textPrimary, fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (u) {
                    if (u != null) notifier.setSourceUnit(u);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: KSpacing.sm),
          TextField(
            controller: _inputController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            style: TextStyle(
              color: textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: '0',
              hintStyle: TextStyle(color: textSecondary),
              suffixText: state.sourceUnit.symbol,
              suffixStyle: TextStyle(color: primaryColor, fontSize: 20),
            ),
            onChanged: (val) => notifier.setInputValue(val),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard({
    required BuildContext context,
    required dynamic palette,
    required Color primaryColor,
    required Color textPrimary,
    required Color textSecondary,
    required UnitConverterState state,
    required UnitConverterNotifier notifier,
    required List<UnitDefinition> categoryUnits,
    required String? formulaText,
  }) {
    return KGlassCard(
      padding: const EdgeInsets.all(KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'TO',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(width: KSpacing.md),
              Expanded(
                child: DropdownButton<UnitDefinition>(
                  isExpanded: true,
                  alignment: Alignment.centerRight,
                  value: state.targetUnit,
                  underline: const SizedBox.shrink(),
                  dropdownColor: palette.surfaceElevated,
                  items: categoryUnits.map((u) {
                    return DropdownMenuItem(
                      value: u,
                      child: Text(
                        '${u.name} (${u.symbol})',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: textPrimary, fontSize: 14),
                      ),
                    );
                  }).toList(),
                  onChanged: (u) {
                    if (u != null) notifier.setTargetUnit(u);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: KSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SelectableText(
                  state.resultValue.isEmpty ? '0' : state.resultValue,
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, size: 20),
                color: textSecondary,
                tooltip: 'Copy result',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: state.resultValue));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Result copied to clipboard'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
          if (formulaText != null && formulaText.isNotEmpty) ...[
            const SizedBox(height: KSpacing.xs),
            Text(
              formulaText,
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ],
          if (state.errorMessage != null) ...[
            const SizedBox(height: KSpacing.xs),
            Text(
              state.errorMessage!,
              style: TextStyle(color: palette.error, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAllUnitsMatrix({
    required BuildContext context,
    required dynamic palette,
    required UnitConverterState state,
    required UnitConverterNotifier notifier,
    required ConversionDetail? detail,
  }) {
    final siblings = detail?.quickConversions ?? const <SiblingConversion>[];
    if (siblings.isEmpty) {
      return KGlassCard(
        padding: const EdgeInsets.all(KSpacing.md),
        child: Text(
          'Enter a valid value to view simultaneous conversions across all ${state.category.displayName.toLowerCase()} units.',
          style: TextStyle(color: palette.textSecondary, fontSize: 13),
        ),
      );
    }

    return KGlassCard(
      padding: const EdgeInsets.all(KSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.table_rows_rounded, size: 16, color: palette.primary),
              const SizedBox(width: 8),
              Text(
                'ALL ${state.category.displayName.toUpperCase()} UNITS (TAP TO SELECT)',
                style: TextStyle(
                  color: palette.primary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: KSpacing.sm),
          ...siblings.map((sib) {
            final formatted = UnitConverterEngine.formatResult(sib.value);
            return InkWell(
              onTap: () => notifier.setTargetUnit(sib.unit),
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${sib.unit.name} (${sib.unit.symbol})',
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 13,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatted,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
