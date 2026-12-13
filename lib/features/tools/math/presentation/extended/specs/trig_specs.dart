import 'package:flutter/material.dart';

import '../../../../../calculator/domain/math_engine.dart';
import '../../../../domain/tool_definition.dart';
import '../../../domain/trig_special_functions_engine.dart';
import '../math_tool_spec.dart';

/// Group E: 7 Trigonometry, Hyperbolic & Special Functions Tools (#37 - #43).
final List<MathToolSpec> trigSpecs = [
  // 37. Hyperbolic & Inverse Hyperbolic Functions
  MathToolSpec(
    id: 'hyperbolic_functions',
    title: 'Hyperbolic & Inverse Hyperbolic',
    description: 'Evaluates sinh, cosh, tanh, sech, csch, coth and inverse asinh, acosh, atanh functions.',
    icon: Icons.waves_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: ['hyperbolic', 'sinh', 'cosh', 'tanh', 'asinh', 'acosh', 'atanh'],
    formula: 'sinh x = (eˣ - e⁻ˣ)/2,  cosh²x - sinh²x = 1',
    fields: [
      MathFieldSpec.number(
        key: 'x',
        label: 'Input Value x',
        defaultValue: '0.5',
      ),
    ],
    compute: (v) {
      final x = MathToolSpec.reqNum(v, 'x', 'x');
      final res = TrigSpecialFunctionsEngine.evaluateHyperbolic(x);
      final csch = res['csch'] as double?;
      final coth = res['coth'] as double?;
      final acosh = res['acosh'] as double?;
      final atanh = res['atanh'] as double?;
      return MathToolOutput(
        primaryLabel: 'Hyperbolic Triad (sinh, cosh, tanh)',
        primaryValue:
            '${MathToolSpec.fmt(res['sinh'] as double, decimals: 5)}, ${MathToolSpec.fmt(res['cosh'] as double, decimals: 5)}, ${MathToolSpec.fmt(res['tanh'] as double, decimals: 5)}',
        secondaryLabel: 'Identity cosh²x - sinh²x',
        secondaryValue: MathToolSpec.fmt(
          res['identityCheck'] as double,
          decimals: 6,
        ),
        stats: [
          MathStatItem('sinh($x)', MathToolSpec.fmt(res['sinh'] as double)),
          MathStatItem('cosh($x)', MathToolSpec.fmt(res['cosh'] as double)),
          MathStatItem('tanh($x)', MathToolSpec.fmt(res['tanh'] as double)),
          MathStatItem('sech($x)', MathToolSpec.fmt(res['sech'] as double)),
          MathStatItem(
            'csch($x)',
            csch != null ? MathToolSpec.fmt(csch) : 'Undefined (x = 0)',
          ),
          MathStatItem(
            'coth($x)',
            coth != null ? MathToolSpec.fmt(coth) : 'Undefined (x = 0)',
          ),
          MathStatItem('asinh($x)', MathToolSpec.fmt(res['asinh'] as double)),
          MathStatItem(
            'acosh($x)',
            acosh != null ? MathToolSpec.fmt(acosh) : 'Domain x ≥ 1',
          ),
          MathStatItem(
            'atanh($x)',
            atanh != null ? MathToolSpec.fmt(atanh) : 'Domain |x| < 1',
          ),
        ],
      );
    },
  ),

  // 38. DMS <-> Decimal Degrees / Radians / Gradians Converter
  MathToolSpec(
    id: 'trig_identities_converter',
    title: 'DMS ↔ Decimal Angle Converter',
    description: 'Converts Degrees-Minutes-Seconds (D° M′ S″) ↔ Decimal Degrees, Radians, Gradians, and Turns.',
    icon: Icons.explore_rounded,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'dms',
      'degrees minutes seconds',
      'radians',
      'gradians',
      'turns',
      'angle',
    ],
    formula: 'Decimal° = D + M/60 + S/3600',
    fields: [
      MathFieldSpec.choice(
        key: 'mode',
        label: 'Input Angle Format',
        defaultValue: 'dmsToAll',
        choices: const [
          MathFieldChoice('dmsToAll', 'D° M′ S″ (DMS)'),
          MathFieldChoice('degToAll', 'Decimal Degrees (°)'),
          MathFieldChoice('radToAll', 'Radians (rad)'),
          MathFieldChoice('gradToAll', 'Gradians (grad)'),
        ],
      ),
      MathFieldSpec.number(
        key: 'v1',
        label: 'Degrees D',
        defaultValue: '37',
        dynamicLabel: (v) {
          switch (v['mode']) {
            case 'radToAll':
              return 'Radians';
            case 'gradToAll':
              return 'Gradians';
            case 'degToAll':
              return 'Decimal Degrees (°)';
            default:
              return 'Degrees D';
          }
        },
      ),
      MathFieldSpec.number(
        key: 'min',
        label: 'Minutes M′',
        defaultValue: '46',
        visibleWhen: (v) => v['mode'] == 'dmsToAll',
      ),
      MathFieldSpec.number(
        key: 'sec',
        label: 'Seconds S″',
        defaultValue: '29.6',
        visibleWhen: (v) => v['mode'] == 'dmsToAll',
      ),
    ],
    compute: (v) {
      final mode = v['mode'] ?? 'dmsToAll';
      final res = TrigSpecialFunctionsEngine.convertAngle(
        mode: mode,
        value1: MathToolSpec.reqNum(v, 'v1', 'Primary angle'),
        minutes: mode == 'dmsToAll'
            ? MathToolSpec.reqNum(v, 'min', 'Minutes')
            : 0.0,
        seconds: mode == 'dmsToAll'
            ? MathToolSpec.reqNum(v, 'sec', 'Seconds')
            : 0.0,
      );
      return MathToolOutput(
        primaryLabel: 'Decimal Degrees',
        primaryValue:
            '${MathToolSpec.fmt(res['decimalDegrees'] as double, decimals: 6)}°',
        secondaryLabel: 'DMS Representation',
        secondaryValue: res['dmsString'] as String,
        stats: [
          MathStatItem(
            'Radians',
            MathToolSpec.fmt(res['radians'] as double, decimals: 6),
            unit: 'rad',
          ),
          MathStatItem(
            'Gradians',
            MathToolSpec.fmt(res['gradians'] as double, decimals: 5),
            unit: 'grad',
          ),
          MathStatItem(
            'Full Turns',
            MathToolSpec.fmt(res['turns'] as double, decimals: 6),
            unit: 'rev',
          ),
        ],
      );
    },
  ),

  // 39. Reciprocal & Inverse Trig Functions (sec, csc, cot)
  MathToolSpec(
    id: 'inverse_trig_solver',
    title: 'Reciprocal & Inverse Trig (sec, csc, cot)',
    description: 'Evaluates sec(x), csc(x), cot(x), and inverse arcsec, arccsc, arccot across DEG/RAD/GRAD.',
    icon: Icons.architecture_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: [
      'secant',
      'cosecant',
      'cotangent',
      'arcsec',
      'arccsc',
      'arccot',
      'trigonometry',
    ],
    formula: 'sec θ = 1/cos θ,  csc θ = 1/sin θ,  cot θ = 1/tan θ',
    fields: [
      MathFieldSpec.choice(
        key: 'angleMode',
        label: 'Angle Mode',
        defaultValue: 'degrees',
        choices: const [
          MathFieldChoice('degrees', 'DEG'),
          MathFieldChoice('radians', 'RAD'),
          MathFieldChoice('gradians', 'GRAD'),
        ],
      ),
      MathFieldSpec.number(
        key: 'x',
        label: 'Input Value x',
        defaultValue: '30',
      ),
    ],
    compute: (v) {
      final modeStr = v['angleMode'] ?? 'degrees';
      final mode = AngleMode.values.firstWhere((e) => e.name == modeStr);
      final x = MathToolSpec.reqNum(v, 'x', 'x');
      final res = TrigSpecialFunctionsEngine.reciprocalAndInverseTrig(x, mode);
      String fmtOpt(double? val, String fallback) =>
          val != null ? MathToolSpec.fmt(val) : fallback;
      return MathToolOutput(
        primaryLabel: 'Reciprocal Values (sec, csc, cot)',
        primaryValue:
            'sec = ${fmtOpt(res['sec'] as double?, 'Undef')} | csc = ${fmtOpt(res['csc'] as double?, 'Undef')}',
        stats: [
          MathStatItem(
            'sec($x)',
            fmtOpt(res['sec'] as double?, 'Asymptote (cos=0)'),
          ),
          MathStatItem(
            'csc($x)',
            fmtOpt(res['csc'] as double?, 'Asymptote (sin=0)'),
          ),
          MathStatItem(
            'cot($x)',
            fmtOpt(res['cot'] as double?, 'Asymptote (sin=0)'),
          ),
          MathStatItem(
            'arcsec($x)',
            fmtOpt(res['arcsec'] as double?, 'Domain |x| ≥ 1'),
          ),
          MathStatItem(
            'arccsc($x)',
            fmtOpt(res['arccsc'] as double?, 'Domain |x| ≥ 1'),
          ),
          MathStatItem('arccot($x)', MathToolSpec.fmt(res['arccot'] as double)),
        ],
      );
    },
  ),

  // 40. Unit Circle Quadrant & Reference Angle
  MathToolSpec(
    id: 'unit_circle_reference',
    title: 'Unit Circle Quadrant & Reference Angle',
    description: 'Finds coterminal angle in [0°, 360°), quadrant I–IV, reference angle, and unit circle point.',
    icon: Icons.trip_origin_rounded,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'unit circle',
      'coterminal',
      'reference angle',
      'quadrant',
      'trigonometry',
    ],
    formula: 'P(θ) = (cos θ, sin θ) on x² + y² = 1',
    fields: [
      MathFieldSpec.choice(
        key: 'unit',
        label: 'Input Unit',
        defaultValue: 'deg',
        choices: const [
          MathFieldChoice('deg', 'Degrees'),
          MathFieldChoice('rad', 'Radians'),
        ],
      ),
      MathFieldSpec.number(key: 'angle', label: 'Angle θ', defaultValue: '225'),
    ],
    compute: (v) {
      final isRad = v['unit'] == 'rad';
      final angle = MathToolSpec.reqNum(v, 'angle', 'Angle θ');
      final res = TrigSpecialFunctionsEngine.analyzeUnitCircle(
        angle,
        isRadians: isRad,
      );
      return MathToolOutput(
        primaryLabel: 'Coterminal Angle [0°, 360°)',
        primaryValue: '${MathToolSpec.fmt(res['coterminalDeg'] as double)}°',
        secondaryLabel: 'Location & Signs',
        secondaryValue: res['quadrant'] as String,
        stats: [
          MathStatItem(
            'Reference Angle',
            '${MathToolSpec.fmt(res['referenceAngleDeg'] as double)}°',
            highlighted: true,
          ),
          MathStatItem(
            'Unit Point (cos θ, sin θ)',
            '(${MathToolSpec.fmt(res['cosX'] as double, decimals: 4)}, ${MathToolSpec.fmt(res['sinY'] as double, decimals: 4)})',
          ),
        ],
      );
    },
  ),

  // 41. Sinusoid & Phasor Addition
  MathToolSpec(
    id: 'law_of_sines_calculator',
    title: 'Harmonic Phasor Addition',
    description: 'Superposes A₁sin(ωt + φ₁) + A₂sin(ωt + φ₂) into resultant R·sin(ωt + Φ).',
    icon: Icons.graphic_eq_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: [
      'phasor',
      'sinusoid',
      'superposition',
      'wave interference',
      'amplitude',
      'phase',
    ],
    formula: 'R = √(A₁² + A₂² + 2A₁A₂cos(φ₂ - φ₁))',
    fields: [
      MathFieldSpec.number(key: 'a1', label: 'Amplitude A₁', defaultValue: '5'),
      MathFieldSpec.number(
        key: 'p1',
        label: 'Phase φ₁ (°)',
        defaultValue: '30',
      ),
      MathFieldSpec.number(key: 'a2', label: 'Amplitude A₂', defaultValue: '8'),
      MathFieldSpec.number(
        key: 'p2',
        label: 'Phase φ₂ (°)',
        defaultValue: '90',
      ),
    ],
    compute: (v) {
      final res = TrigSpecialFunctionsEngine.addSinusoidsPhasor(
        amp1: MathToolSpec.reqNum(v, 'a1', 'Amplitude A₁'),
        phase1Deg: MathToolSpec.reqNum(v, 'p1', 'Phase φ₁'),
        amp2: MathToolSpec.reqNum(v, 'a2', 'Amplitude A₂'),
        phase2Deg: MathToolSpec.reqNum(v, 'p2', 'Phase φ₂'),
      );
      final r = res['resultantAmplitude'] as double;
      final phi = res['resultantPhaseDeg'] as double;
      return MathToolOutput(
        primaryLabel: 'Resultant Wave R·sin(ωt + Φ)',
        primaryValue:
            '${MathToolSpec.fmt(r, decimals: 4)} · sin(ωt + ${MathToolSpec.fmt(phi, decimals: 2)}°)',
        stats: [
          MathStatItem(
            'Resultant Amplitude R',
            MathToolSpec.fmt(r),
            highlighted: true,
          ),
          MathStatItem(
            'Resultant Phase Φ',
            '${MathToolSpec.fmt(phi, decimals: 3)}°',
            highlighted: true,
          ),
          MathStatItem(
            'In-Phase ΣAcosφ',
            MathToolSpec.fmt(res['inPhaseComponent'] as double),
          ),
          MathStatItem(
            'Quadrature ΣAsinφ',
            MathToolSpec.fmt(res['quadratureComponent'] as double),
          ),
        ],
      );
    },
  ),

  // 42. Gauss Error Function (erf, erfc, erf^-1)
  MathToolSpec(
    id: 'error_function_erf',
    title: 'Gauss Error Function (erf & erf⁻¹)',
    description: 'High-precision evaluation of erf(x), complementary erfc(x), and inverse erf⁻¹(y).',
    icon: Icons.area_chart_rounded,
    subcategory: ToolSubcategory.analysis,
    keywords: [
      'error function',
      'erf',
      'erfc',
      'inverse erf',
      'gaussian',
      'special function',
    ],
    formula: 'erf(x) = (2/√π) ∫₀ˣ e^(-t²) dt',
    fields: [
      MathFieldSpec.number(
        key: 'x',
        label: 'Forward Input x',
        defaultValue: '1.0',
      ),
      MathFieldSpec.number(
        key: 'y',
        label: 'Inverse Input y ∈ (-1, 1)',
        defaultValue: '0.8427',
      ),
    ],
    compute: (v) {
      final res = TrigSpecialFunctionsEngine.errorFunctionAnalysis(
        MathToolSpec.reqNum(v, 'x', 'x'),
        inverseTargetY: MathToolSpec.reqNum(v, 'y', 'Inverse input y'),
      );
      return MathToolOutput(
        primaryLabel: 'erf(${v['x']})',
        primaryValue: MathToolSpec.fmt(res['erf'] as double, decimals: 7),
        secondaryLabel: 'erfc(${v['x']}) = 1 - erf(x)',
        secondaryValue: MathToolSpec.fmt(res['erfc'] as double, decimals: 7),
        stats: [
          MathStatItem(
            'erf⁻¹(${v['y']})',
            MathToolSpec.fmt(res['invErf'] as double, decimals: 7),
            highlighted: true,
          ),
          MathStatItem(
            'Standard Normal Φ(${v['x']})',
            MathToolSpec.fmt(res['normalCdf'] as double, decimals: 7),
          ),
        ],
      );
    },
  ),

  // 43. Pythagorean Means (AM, GM, HM, RMS)
  MathToolSpec(
    id: 'harmonic_geometric_means',
    title: 'Pythagorean Means (AM, GM, HM, RMS)',
    description: 'Computes Arithmetic, Geometric, Harmonic, and Root-Mean-Square means and checks AM ≥ GM ≥ HM.',
    icon: Icons.bar_chart_rounded,
    subcategory: ToolSubcategory.arithmetic,
    keywords: [
      'harmonic mean',
      'geometric mean',
      'rms',
      'quadratic mean',
      'pythagorean means',
    ],
    formula: 'AM ≥ GM ≥ HM for positive real numbers',
    fields: [
      MathFieldSpec.text(
        key: 'data',
        label: 'Values (comma-separated)',
        defaultValue: '2, 4, 8, 16',
      ),
    ],
    compute: (v) {
      final parts = (v['data'] ?? '')
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .map(double.tryParse)
          .toList();
      if (parts.isEmpty || parts.any((e) => e == null)) {
        throw ArgumentError('Enter valid comma-separated numbers');
      }
      final res = TrigSpecialFunctionsEngine.pythagoreanMeans(
        parts.cast<double>(),
      );
      final gm = res['geometricMean'] as double?;
      final hm = res['harmonicMean'] as double?;
      return MathToolOutput(
        primaryLabel: 'Geometric / Harmonic Summary',
        primaryValue: gm != null
            ? 'GM=${MathToolSpec.fmt(gm, decimals: 4)} | HM=${MathToolSpec.fmt(hm!, decimals: 4)}'
            : 'AM=${MathToolSpec.fmt(res['arithmeticMean'] as double, decimals: 4)}',
        stats: [
          MathStatItem(
            'Arithmetic Mean (AM)',
            MathToolSpec.fmt(res['arithmeticMean'] as double),
            highlighted: true,
          ),
          MathStatItem(
            'Geometric Mean (GM)',
            gm != null ? MathToolSpec.fmt(gm) : 'Requires all > 0',
          ),
          MathStatItem(
            'Harmonic Mean (HM)',
            hm != null ? MathToolSpec.fmt(hm) : 'Requires all > 0',
          ),
          MathStatItem(
            'Root Mean Square (RMS)',
            MathToolSpec.fmt(res['rms'] as double),
            highlighted: true,
          ),
        ],
      );
    },
  ),
];
