import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/k_radius.dart';
import '../../../core/constants/k_spacing.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../../core/widgets/k_error_card.dart';
import '../../../core/widgets/k_glass_card.dart';
import '../../history/providers/history_provider.dart';
import '../domain/math_engine.dart';

class TableScreen extends StatelessWidget {
  final String? initialStateJson;
  const TableScreen({super.key, this.initialStateJson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Function Value Table'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(fallback: '/'),
        ),
      ),
      body: SafeArea(
        child: TableExplorerView(initialStateJson: initialStateJson),
      ),
    );
  }
}

/// Interactive table generator shared by [TableScreen] and Web Workbench.
class TableExplorerView extends ConsumerStatefulWidget {
  final String? initialStateJson;
  const TableExplorerView({super.key, this.initialStateJson});

  @override
  ConsumerState<TableExplorerView> createState() => _TableExplorerViewState();
}

class _TableExplorerViewState extends ConsumerState<TableExplorerView> {
  String _func = 'x^2';
  double _start = -5;
  double _end = 5;
  double _step = 1;
  AngleMode _angleMode = AngleMode.radians;
  String? _validationError;

  late final TextEditingController _controller;
  late final TextEditingController _startController;
  late final TextEditingController _endController;
  late final TextEditingController _stepController;

  final List<(double, String)> _rows = [];

  @override
  void initState() {
    super.initState();
    _applyInitialState(widget.initialStateJson);
    _controller = TextEditingController(text: _func);
    _startController = TextEditingController(text: _fmtNum(_start));
    _endController = TextEditingController(text: _fmtNum(_end));
    _stepController = TextEditingController(text: _fmtNum(_step));
    _generate();
  }

  @override
  void didUpdateWidget(covariant TableExplorerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStateJson != widget.initialStateJson &&
        widget.initialStateJson != null) {
      _applyInitialState(widget.initialStateJson);
      _controller.text = _func;
      _startController.text = _fmtNum(_start);
      _endController.text = _fmtNum(_end);
      _stepController.text = _fmtNum(_step);
      _generate();
    }
  }

  String _fmtNum(double v) => v % 1 == 0 ? v.toInt().toString() : v.toString();

  void _applyInitialState(String? jsonStr) {
    if (jsonStr == null || jsonStr.trim().isEmpty) return;
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (data['func'] != null) _func = data['func'].toString();
      if (data['start'] is num) _start = (data['start'] as num).toDouble();
      if (data['end'] is num) _end = (data['end'] as num).toDouble();
      if (data['step'] is num) _step = (data['step'] as num).toDouble();
      if (data['angleMode'] == 'degrees') _angleMode = AngleMode.degrees;
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    _startController.dispose();
    _endController.dispose();
    _stepController.dispose();
    super.dispose();
  }

  void _generate() {
    _rows.clear();
    if (_step <= 0) {
      setState(() => _validationError = 'Step size must be greater than 0.');
      return;
    }
    if (_end < _start) {
      setState(() => _validationError = 'End value must be >= Start value.');
      return;
    }
    final count = ((_end - _start) / _step).floor() + 1;
    if (count > 500) {
      setState(() {
        _validationError =
            'Range exceeds 500 rows ($count requested). Narrow bounds or increase step.';
      });
      return;
    }

    _validationError = null;
    for (int i = 0; i < count; i++) {
      final x = _start + (i * _step);
      if (x > _end + 1e-9) break;
      try {
        final y = CalculatorEngine.evaluateNumeric(
          _func,
          variables: {'x': x, 'X': x},
          angleMode: _angleMode,
        );
        if (y.isNaN || y.isInfinite) {
          _rows.add((x, 'Undefined'));
        } else {
          final rounded = (y - y.roundToDouble()).abs() < 1e-11
              ? y.roundToDouble()
              : y;
          final formatted = rounded % 1 == 0 && rounded.abs() < 1e14
              ? rounded.toInt().toString()
              : rounded
                    .toStringAsFixed(6)
                    .replaceAll(RegExp(r'0+$'), '')
                    .replaceAll(RegExp(r'\.$'), '');
          _rows.add((x, formatted));
        }
      } catch (_) {
        _rows.add((x, 'Error'));
      }
    }
    setState(() {});
  }

  void _saveTable() {
    try {
      final stateJson = jsonEncode({
        'func': _func,
        'start': _start,
        'end': _end,
        'step': _step,
        'angleMode': _angleMode.name,
      });
      ref
          .read(historyProvider.notifier)
          .add(
            'Table: f(x) = $_func',
            '${_rows.length} rows (${_fmtNum(_start)}..${_fmtNum(_end)}, step ${_fmtNum(_step)})',
            toolRoute: '/calculator/table',
            toolStateJson: stateJson,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved table configuration to history'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KSpacing.md,
            KSpacing.sm,
            KSpacing.md,
            KSpacing.xs,
          ),
          child: Row(
            children: [
              Text(
                'f(x) = ',
                style: TextStyle(
                  color: palette.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: TextStyle(color: palette.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'e.g. x^2, exp(x), 2*x + 1',
                    filled: true,
                    fillColor: palette.inputBg,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: palette.glassBorder),
                    ),
                  ),
                  onChanged: (val) {
                    _func = val.trim();
                    _generate();
                  },
                ),
              ),
              const SizedBox(width: KSpacing.xs),
              FilterChip(
                label: Text(
                  _angleMode == AngleMode.radians ? 'RAD' : 'DEG',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                selected: _angleMode == AngleMode.radians,
                onSelected: (_) {
                  _angleMode = _angleMode == AngleMode.radians
                      ? AngleMode.degrees
                      : AngleMode.radians;
                  _generate();
                },
              ),
              IconButton(
                tooltip: 'Save to History',
                icon: Icon(Icons.bookmark_add_outlined, color: palette.primary),
                onPressed: _validationError == null ? _saveTable : null,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpacing.md,
            vertical: KSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: _RangeInput(
                  label: 'Start x',
                  controller: _startController,
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      _start = parsed;
                      _generate();
                    }
                  },
                ),
              ),
              const SizedBox(width: KSpacing.xs),
              Expanded(
                child: _RangeInput(
                  label: 'End x',
                  controller: _endController,
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      _end = parsed;
                      _generate();
                    }
                  },
                ),
              ),
              const SizedBox(width: KSpacing.xs),
              Expanded(
                child: _RangeInput(
                  label: 'Step',
                  controller: _stepController,
                  onChanged: (v) {
                    final parsed = double.tryParse(v);
                    if (parsed != null) {
                      _step = parsed;
                      _generate();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        if (_validationError != null)
          Padding(
            padding: const EdgeInsets.all(KSpacing.md),
            child: KErrorCard(message: _validationError!),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KSpacing.md,
              KSpacing.xs,
              KSpacing.md,
              4,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.12),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(KRadius.md),
                ),
                border: Border.all(color: palette.glassBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'x',
                      style: TextStyle(
                        color: palette.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'f(x)',
                      style: TextStyle(
                        color: palette.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 28),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                KSpacing.md,
                0,
                KSpacing.md,
                KSpacing.sm,
              ),
              child: KGlassCard(
                padding: EdgeInsets.zero,
                borderRadius: KRadius.md,
                child: ListView.separated(
                  itemCount: _rows.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: palette.glassBorder),
                  itemBuilder: (context, index) {
                    final (x, y) = _rows[index];
                    final xFormatted = x % 1 == 0
                        ? x.toInt().toString()
                        : x.toStringAsPrecision(4);
                    return InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: y));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Copied f($xFormatted) = $y'),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                xFormatted,
                                style: TextStyle(
                                  color: palette.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                y,
                                style: TextStyle(
                                  color: y == 'Error' || y == 'Undefined'
                                      ? palette.error
                                      : palette.primary,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                            Icon(
                              Icons.copy_rounded,
                              size: 15,
                              color: palette.textMuted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RangeInput extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _RangeInput({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        signed: true,
        decimal: true,
      ),
      style: TextStyle(color: palette.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        filled: true,
        fillColor: palette.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: palette.glassBorder),
        ),
      ),
      onChanged: onChanged,
    );
  }
}
