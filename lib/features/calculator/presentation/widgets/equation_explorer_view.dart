import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/k_spacing.dart';
import '../../../../core/theme/k_theme_extension.dart';
import '../../../../core/widgets/k_glass_card.dart';
import '../../../../core/widgets/result_display_card.dart';
import '../../../history/providers/history_provider.dart';
import '../../domain/equation_solver_engine.dart';
import 'equation_keypad.dart';

/// Embeddable equation solver view used inside the Web Scientific Workbench.
class EquationExplorerView extends ConsumerStatefulWidget {
  final String? initialStateJson;
  const EquationExplorerView({super.key, this.initialStateJson});

  @override
  ConsumerState<EquationExplorerView> createState() =>
      _EquationExplorerViewState();
}

class _EquationExplorerViewState extends ConsumerState<EquationExplorerView> {
  String _equation = '2x + 5 = 15';
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    if (widget.initialStateJson != null &&
        widget.initialStateJson!.isNotEmpty) {
      try {
        final map =
            jsonDecode(widget.initialStateJson!) as Map<String, dynamic>;
        _equation = map['equation']?.toString() ?? '2x + 5 = 15';
      } catch (_) {}
    }
    _controller = TextEditingController(text: _equation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setEquation(String next) {
    setState(() {
      _equation = next;
      if (_controller.text != next) {
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });
  }

  void _saveHistory(EquationSolution sol) {
    try {
      final stateJson = jsonEncode({'equation': _equation});
      ref
          .read(historyProvider.notifier)
          .add(
            _equation,
            sol.solutions.join(', '),
            toolRoute: '/calculator/equation',
            toolStateJson: stateJson,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved equation solution to history'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    EquationSolution? solution;
    String? errorMessage;

    try {
      if (_equation.trim().isNotEmpty) {
        solution = EquationSolverEngine.solve(_equation);
      }
    } catch (e) {
      errorMessage = e.toString().replaceAll('ArgumentError: ', '');
    }

    const presets = [
      '2x + 5 = 15',
      'x^2 - 5x + 6 = 0',
      '3(x + 2) = 18',
      'x^2 + 4 = 0',
      '2x^2 + 3x - 5 = 0',
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(KSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KGlassCard(
                  padding: const EdgeInsets.all(KSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EQUATION INPUT',
                        style: TextStyle(
                          color: palette.primary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: KSpacing.sm),
                      TextField(
                        controller: _controller,
                        style: TextStyle(
                          color: palette.textPrimary,
                          fontSize: 18,
                          fontFamily: 'monospace',
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. x^2 - 5x + 6 = 0',
                          filled: true,
                          fillColor: palette.inputBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: palette.glassBorder),
                          ),
                          suffixIcon: IconButton(
                            tooltip: 'Reset',
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            onPressed: () => _setEquation('2x + 5 = 15'),
                          ),
                        ),
                        onChanged: (v) => setState(() => _equation = v),
                      ),
                      const SizedBox(height: KSpacing.md),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: presets
                            .map(
                              (preset) => ActionChip(
                                label: Text(
                                  preset,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                                onPressed: () => _setEquation(preset),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KSpacing.md),
                EquationKeypad(
                  onAppend: (char) => _setEquation(_equation + char),
                  onDelete: () {
                    if (_equation.isNotEmpty) {
                      _setEquation(
                        _equation.substring(0, _equation.length - 1),
                      );
                    }
                  },
                  onClear: () => _setEquation('2x + 5 = 15'),
                  onSolve: () => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(width: KSpacing.lg),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (errorMessage != null)
                  ResultDisplayCard(
                    label: 'Solving Error',
                    value: errorMessage,
                    isError: true,
                    onReset: () => _setEquation('2x + 5 = 15'),
                  )
                else if (solution != null)
                  ResultDisplayCard(
                    label: solution.type,
                    value: solution.solutions.join('\n'),
                    secondaryLabel: 'Equation',
                    secondaryValue: solution.equation,
                    formula: 'f(x) = 0',
                    substitution: solution.steps.join('\n'),
                    details: solution.verification,
                    onReset: () => _setEquation('2x + 5 = 15'),
                  ),
                if (solution != null) ...[
                  const SizedBox(height: KSpacing.sm),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _saveHistory(solution!),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                      label: const Text('Save Solution to History'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
