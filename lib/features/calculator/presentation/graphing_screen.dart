import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/k_radius.dart';
import '../../../core/constants/k_spacing.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/theme/k_theme_extension.dart';
import '../../history/providers/history_provider.dart';
import '../domain/math_engine.dart';
import 'widgets/graph_canvas.dart';

class GraphingScreen extends StatelessWidget {
  final String? initialStateJson;
  const GraphingScreen({super.key, this.initialStateJson});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('2D Function Grapher'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.safePop(fallback: '/'),
        ),
      ),
      body: SafeArea(
        child: GraphExplorerView(initialStateJson: initialStateJson),
      ),
    );
  }
}

/// Interactive plot view shared by [GraphingScreen] and the Web Workbench.
class GraphExplorerView extends ConsumerStatefulWidget {
  final String? initialStateJson;
  const GraphExplorerView({super.key, this.initialStateJson});

  @override
  ConsumerState<GraphExplorerView> createState() => _GraphExplorerViewState();
}

class _GraphExplorerViewState extends ConsumerState<GraphExplorerView> {
  String _expression = 'sin(x)';
  late final TextEditingController _controller;

  double _xMin = -10;
  double _xMax = 10;
  double _yMin = -5;
  double _yMax = 5;
  AngleMode _angleMode = AngleMode.radians;
  double? _traceX;
  double? _traceY;

  @override
  void initState() {
    super.initState();
    _applyInitialState(widget.initialStateJson);
    _controller = TextEditingController(text: _expression);
  }

  @override
  void didUpdateWidget(covariant GraphExplorerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialStateJson != widget.initialStateJson &&
        widget.initialStateJson != null) {
      setState(() {
        _applyInitialState(widget.initialStateJson);
        _controller.text = _expression;
      });
    }
  }

  void _applyInitialState(String? jsonStr) {
    if (jsonStr == null || jsonStr.trim().isEmpty) return;
    try {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      if (data['expression'] != null) {
        _expression = data['expression'].toString();
      }
      if (data['xMin'] is num) _xMin = (data['xMin'] as num).toDouble();
      if (data['xMax'] is num) _xMax = (data['xMax'] as num).toDouble();
      if (data['yMin'] is num) _yMin = (data['yMin'] as num).toDouble();
      if (data['yMax'] is num) _yMax = (data['yMax'] as num).toDouble();
      if (data['angleMode'] == 'degrees') _angleMode = AngleMode.degrees;
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final xCenter = (_xMin + _xMax) / 2;
    final yCenter = (_yMin + _yMax) / 2;
    final xHalf = ((_xMax - _xMin) / 2 * factor).clamp(0.5, 5000.0);
    final yHalf = ((_yMax - _yMin) / 2 * factor).clamp(0.5, 5000.0);
    setState(() {
      _xMin = xCenter - xHalf;
      _xMax = xCenter + xHalf;
      _yMin = yCenter - yHalf;
      _yMax = yCenter + yHalf;
      _traceX = null;
      _traceY = null;
    });
  }

  void _resetViewport() {
    setState(() {
      _xMin = -10;
      _xMax = 10;
      _yMin = -5;
      _yMax = 5;
      _traceX = null;
      _traceY = null;
    });
  }

  void _updateTrace(Offset localPos, Size size) {
    if (size.width <= 0 || _expression.trim().isEmpty) return;
    final x = _xMin + (localPos.dx / size.width) * (_xMax - _xMin);
    try {
      final y = CalculatorEngine.evaluateNumeric(
        _expression,
        variables: {'x': x, 'X': x},
        angleMode: _angleMode,
      );
      setState(() {
        _traceX = x;
        _traceY = y.isFinite ? y : null;
      });
    } catch (_) {
      setState(() {
        _traceX = x;
        _traceY = null;
      });
    }
  }

  void _saveGraph() {
    try {
      final stateJson = jsonEncode({
        'expression': _expression,
        'xMin': _xMin,
        'xMax': _xMax,
        'yMin': _yMin,
        'yMax': _yMax,
        'angleMode': _angleMode.name,
      });
      ref
          .read(historyProvider.notifier)
          .add(
            'f(x) = $_expression',
            'x ∈ [${_xMin.toStringAsFixed(1)}, ${_xMax.toStringAsFixed(1)}]',
            toolRoute: '/calculator/graph',
            toolStateJson: stateJson,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved graph to history'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.kPalette;
    final presets = [
      'sin(x)',
      'cos(x)',
      'x^2 - 4',
      'exp(x/4)',
      'sqrt(x)',
      'tan(x)',
      '1/x',
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KSpacing.md,
            vertical: KSpacing.sm,
          ),
          child: Row(
            children: [
              Text(
                'f(x) = ',
                style: TextStyle(
                  color: palette.primary,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: TextStyle(color: palette.textPrimary, fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'e.g. sin(x), x^2 - 4, exp(x)',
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
                  onChanged: (val) => setState(() => _expression = val.trim()),
                  onSubmitted: (val) =>
                      setState(() => _expression = val.trim()),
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
                  setState(() {
                    _angleMode = _angleMode == AngleMode.radians
                        ? AngleMode.degrees
                        : AngleMode.radians;
                  });
                },
              ),
              const SizedBox(width: 4),
              IconButton(
                tooltip: 'Save Graph',
                icon: Icon(Icons.bookmark_add_outlined, color: palette.primary),
                onPressed: _saveGraph,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _traceX != null && _traceY != null
                      ? 'Trace: x = ${_traceX!.toStringAsFixed(2)},  f(x) = ${_traceY!.toStringAsFixed(3)}'
                      : 'Drag to pan · Tap/Hover to trace · Bounds [${_xMin.toStringAsFixed(1)}, ${_xMax.toStringAsFixed(1)}]',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: _traceX != null
                        ? palette.primary
                        : palette.textSecondary,
                    fontFamily: 'monospace',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: 'Zoom In',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.zoom_in_rounded, size: 20),
                onPressed: () => _zoom(0.75),
              ),
              IconButton(
                tooltip: 'Zoom Out',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.zoom_out_rounded, size: 20),
                onPressed: () => _zoom(1.33),
              ),
              IconButton(
                tooltip: 'Reset Viewport',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.center_focus_strong_rounded, size: 18),
                onPressed: _resetViewport,
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KSpacing.md,
              vertical: 6,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final canvasSize = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                return Listener(
                  onPointerSignal: (event) {
                    if (event is PointerScrollEvent) {
                      _zoom(event.scrollDelta.dy > 0 ? 1.15 : 0.87);
                    }
                  },
                  child: MouseRegion(
                    onHover: (event) =>
                        _updateTrace(event.localPosition, canvasSize),
                    onExit: (_) => setState(() {
                      _traceX = null;
                      _traceY = null;
                    }),
                    child: GestureDetector(
                      onTapDown: (d) =>
                          _updateTrace(d.localPosition, canvasSize),
                      onPanUpdate: (details) {
                        if (canvasSize.width <= 0 || canvasSize.height <= 0)
                          return;
                        final dxMath =
                            -details.delta.dx /
                            canvasSize.width *
                            (_xMax - _xMin);
                        final dyMath =
                            details.delta.dy /
                            canvasSize.height *
                            (_yMax - _yMin);
                        setState(() {
                          _xMin += dxMath;
                          _xMax += dxMath;
                          _yMin += dyMath;
                          _yMax += dyMath;
                          _traceX = null;
                          _traceY = null;
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(KRadius.lg),
                          border: Border.all(color: palette.glassBorder),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(KRadius.lg),
                          child: GraphCanvas(
                            expression: _expression,
                            xMin: _xMin,
                            xMax: _xMax,
                            yMin: _yMin,
                            yMax: _yMax,
                            angleMode: _angleMode,
                            curveColor: palette.primary,
                            traceX: _traceX,
                            traceY: _traceY,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            KSpacing.md,
            4,
            KSpacing.md,
            KSpacing.sm,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: presets
                  .map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(right: KSpacing.xs),
                      child: ActionChip(
                        label: Text(p, style: const TextStyle(fontSize: 12)),
                        onPressed: () {
                          setState(() {
                            _expression = p;
                            _controller.text = p;
                          });
                        },
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }
}
