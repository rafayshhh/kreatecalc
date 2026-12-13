import 'package:flutter/material.dart';

import '../../../../domain/tool_definition.dart';
import '../../../domain/linear_algebra_engine.dart';
import '../../../domain/linear_algebra_extended_engine.dart';
import '../math_tool_spec.dart';

/// Group A: 8 Linear Algebra & Matrix Analysis Tools (#1 - #8).
final List<MathToolSpec> linearAlgebraSpecs = [
  // 1. 3x3 Matrix Determinant, Trace & Rank
  MathToolSpec(
    id: 'matrix_3x3_ops',
    title: '3×3 Matrix Determinant, Trace & Rank',
    description: 'Computes exact 3×3 determinant, trace, Frobenius norm, and matrix rank.',
    icon: Icons.grid_on_rounded,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'matrix',
      '3x3',
      'determinant',
      'trace',
      'rank',
      'frobenius',
      'linear algebra',
    ],
    formula: 'det(A) = Σ (-1)^(1+j) a₁ⱼ M₁ⱼ | tr(A) = a₁₁ + a₂₂ + a₃₃',
    fields: [
      MathFieldSpec.text(
        key: 'matrix',
        label: '3×3 Matrix (rows separated by ;)',
        defaultValue: '2, -1, 0; -1, 2, -1; 0, -1, 2',
        hint: '1, 2, 3; 4, 5, 6; 7, 8, 9',
      ),
    ],
    presets: const [
      MathPreset('Tridiagonal', {'matrix': '2, -1, 0; -1, 2, -1; 0, -1, 2'}),
      MathPreset('Singular Rank 2', {'matrix': '1, 2, 3; 4, 5, 6; 7, 8, 9'}),
    ],
    compute: (v) {
      final m = LinearAlgebraExtendedEngine.parseMatrix3x3(v['matrix'] ?? '');
      final res = LinearAlgebraExtendedEngine.matrix3x3Metrics(m);
      final det = res['determinant'] as double;
      final trace = res['trace'] as double;
      final norm = res['frobeniusNorm'] as double;
      final rank = res['rank'] as int;
      final inv = res['isInvertible'] as bool;
      return MathToolOutput(
        primaryLabel: 'Determinant det(A)',
        primaryValue: MathToolSpec.fmt(det),
        secondaryLabel: 'Matrix Rank',
        secondaryValue: '$rank / 3 (${inv ? 'Invertible' : 'Singular'})',
        stats: [
          MathStatItem('Trace tr(A)', MathToolSpec.fmt(trace)),
          MathStatItem('Frobenius Norm ||A||_F', MathToolSpec.fmt(norm)),
          MathStatItem(
            'Invertibility',
            inv ? 'Non-Singular (det ≠ 0)' : 'Singular (det = 0)',
          ),
        ],
      );
    },
  ),

  // 2. 3x3 Matrix Inverse & Adjugate
  MathToolSpec(
    id: 'matrix_3x3_inverse',
    title: '3×3 Matrix Inverse & Adjugate',
    description: 'Computes cofactor matrix, adjugate A^adj, and full inverse A⁻¹ for 3×3 matrices.',
    icon: Icons.grid_4x4_rounded,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'matrix',
      'inverse',
      '3x3',
      'adjugate',
      'cofactor',
      'linear algebra',
    ],
    formula: 'A⁻¹ = (1 / det(A)) · adj(A)',
    fields: [
      MathFieldSpec.text(
        key: 'matrix',
        label: '3×3 Matrix (rows separated by ;)',
        defaultValue: '1, 2, 3; 0, 1, 4; 5, 6, 0',
      ),
    ],
    compute: (v) {
      final m = LinearAlgebraExtendedEngine.parseMatrix3x3(v['matrix'] ?? '');
      final res = LinearAlgebraExtendedEngine.matrix3x3Inverse(m);
      final det = res['determinant'] as double;
      return MathToolOutput(
        primaryLabel: 'Inverse Matrix A⁻¹',
        primaryValue: res['inverseString'] as String,
        secondaryLabel: 'Determinant',
        secondaryValue: MathToolSpec.fmt(det),
        details: 'Adjugate Matrix adj(A):\n${res['adjugateString']}',
        stats: [
          MathStatItem('det(A)', MathToolSpec.fmt(det), highlighted: true),
        ],
      );
    },
  ),

  // 3. 3x3 Linear System Solver (Gaussian)
  MathToolSpec(
    id: 'system_linear_3x3',
    title: '3×3 Linear System Solver (Gaussian)',
    description: 'Solves 3 equations aᵢx + bᵢy + cᵢz = dᵢ using partial-pivoted Gaussian elimination.',
    icon: Icons.view_column_rounded,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'linear system',
      '3x3',
      'gaussian elimination',
      'equations',
      'solver',
    ],
    formula: 'A · [x, y, z]ᵀ = B',
    fields: [
      MathFieldSpec.text(
        key: 'row1',
        label: 'Eq 1: a₁, b₁, c₁, d₁',
        defaultValue: '2, 1, -1, 8',
      ),
      MathFieldSpec.text(
        key: 'row2',
        label: 'Eq 2: a₂, b₂, c₂, d₂',
        defaultValue: '-3, -1, 2, -11',
      ),
      MathFieldSpec.text(
        key: 'row3',
        label: 'Eq 3: a₃, b₃, c₃, d₃',
        defaultValue: '-2, 1, 2, -3',
      ),
    ],
    compute: (v) {
      List<double> parseRow4(String key, String label) {
        final parts = (v[key] ?? '')
            .split(RegExp(r'[,\s]+'))
            .where((s) => s.isNotEmpty)
            .map(double.tryParse)
            .toList();
        if (parts.length != 4 || parts.any((e) => e == null)) {
          throw ArgumentError('$label must have 4 numbers: a, b, c, d');
        }
        return parts.cast<double>();
      }

      final r1 = parseRow4('row1', 'Eq 1');
      final r2 = parseRow4('row2', 'Eq 2');
      final r3 = parseRow4('row3', 'Eq 3');
      final res = LinearAlgebraEngine.solveLinear3x3(
        [r1.sublist(0, 3), r2.sublist(0, 3), r3.sublist(0, 3)],
        [r1[3], r2[3], r3[3]],
      );
      if (res['hasUniqueSolution'] != true) {
        throw ArgumentError(res['error']?.toString() ?? 'System is singular');
      }
      final x = res['x'] as double;
      final y = res['y'] as double;
      final z = res['z'] as double;
      return MathToolOutput(
        primaryLabel: 'Unique Solution (x, y, z)',
        primaryValue:
            '(${MathToolSpec.fmt(x)}, ${MathToolSpec.fmt(y)}, ${MathToolSpec.fmt(z)})',
        stats: [
          MathStatItem('x', MathToolSpec.fmt(x), highlighted: true),
          MathStatItem('y', MathToolSpec.fmt(y), highlighted: true),
          MathStatItem('z', MathToolSpec.fmt(z), highlighted: true),
        ],
      );
    },
  ),

  // 4. 2x2 Matrix Arithmetic (A±B, AB, BA, Transpose)
  MathToolSpec(
    id: 'matrix_2x2_multiply',
    title: '2×2 Matrix Arithmetic (A±B, AB, Aᵀ)',
    description: 'Computes matrix sum, difference, product AB, non-commutative BA, and transpose Aᵀ.',
    icon: Icons.calculate_outlined,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: ['matrix', 'multiply', 'addition', 'transpose', '2x2'],
    formula: '(AB)ᵢⱼ = Σ Aᵢₖ · Bₖⱼ',
    fields: [
      MathFieldSpec.text(
        key: 'matA',
        label: 'Matrix A (a₁₁, a₁₂, a₂₁, a₂₂)',
        defaultValue: '1, 2, 3, 4',
      ),
      MathFieldSpec.text(
        key: 'matB',
        label: 'Matrix B (b₁₁, b₁₂, b₂₁, b₂₂)',
        defaultValue: '5, 6, 7, 8',
      ),
    ],
    compute: (v) {
      List<double> parse4(String key, String label) {
        final parts = (v[key] ?? '')
            .split(RegExp(r'[,\s]+'))
            .where((s) => s.isNotEmpty)
            .map(double.tryParse)
            .toList();
        if (parts.length != 4 || parts.any((e) => e == null)) {
          throw ArgumentError('$label must contain 4 numbers (row-major)');
        }
        return parts.cast<double>();
      }

      final a = parse4('matA', 'Matrix A');
      final b = parse4('matB', 'Matrix B');
      final res = LinearAlgebraExtendedEngine.matrix2x2Arithmetic(
        a00: a[0],
        a01: a[1],
        a10: a[2],
        a11: a[3],
        b00: b[0],
        b01: b[1],
        b10: b[2],
        b11: b[3],
      );
      return MathToolOutput(
        primaryLabel: 'Product A × B',
        primaryValue: res['abString'] as String,
        details:
            'Product B × A:\n${res['baString']}\n\nA + B:\n${res['sumString']}\n\nA - B:\n${res['diffString']}\n\nTranspose Aᵀ:\n${res['transposeAString']}',
      );
    },
  ),

  // 5. 2D Vector Polar & Normal Converter
  MathToolSpec(
    id: 'vector_2d_polar',
    title: '2D Vector Polar & Normal Converter',
    description: 'Converts between Cartesian (x, y) and Polar (r, θ) vectors with unit & normal vectors.',
    icon: Icons.north_east_rounded,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: ['vector', '2d', 'polar', 'cartesian', 'unit vector', 'normal'],
    formula: 'r = √(x² + y²),  θ = atan2(y, x),  n = (-y, x)',
    fields: [
      MathFieldSpec.choice(
        key: 'mode',
        label: 'Conversion Mode',
        defaultValue: 'toPolar',
        choices: const [
          MathFieldChoice('toPolar', '(x,y) → (r,θ)'),
          MathFieldChoice('toCartesian', '(r,θ) → (x,y)'),
        ],
      ),
      MathFieldSpec.number(
        key: 'first',
        label: 'X Component',
        defaultValue: '3',
        dynamicLabel: (v) =>
            v['mode'] == 'toCartesian' ? 'Magnitude r' : 'X Component',
      ),
      MathFieldSpec.number(
        key: 'second',
        label: 'Y Component',
        defaultValue: '4',
        dynamicLabel: (v) =>
            v['mode'] == 'toCartesian' ? 'Angle θ (degrees)' : 'Y Component',
      ),
    ],
    compute: (v) {
      final mode = v['mode'] ?? 'toPolar';
      final f1 = MathToolSpec.reqNum(
        v,
        'first',
        mode == 'toCartesian' ? 'Magnitude' : 'X',
      );
      final f2 = MathToolSpec.reqNum(
        v,
        'second',
        mode == 'toCartesian' ? 'Angle θ' : 'Y',
      );
      final res = LinearAlgebraExtendedEngine.vector2DPolar(
        mode: mode,
        first: f1,
        second: f2,
      );
      final x = res['x'] as double;
      final y = res['y'] as double;
      final r = res['magnitude'] as double;
      final deg = res['angleDeg'] as double;
      return MathToolOutput(
        primaryLabel: mode == 'toPolar'
            ? 'Polar Form (r, θ)'
            : 'Cartesian Form (x, y)',
        primaryValue: mode == 'toPolar'
            ? 'r = ${MathToolSpec.fmt(r)}, θ = ${MathToolSpec.fmt(deg)}°'
            : '(${MathToolSpec.fmt(x)}, ${MathToolSpec.fmt(y)})',
        stats: [
          MathStatItem('Magnitude ||v||', MathToolSpec.fmt(r)),
          MathStatItem(
            'Angle θ (rad)',
            MathToolSpec.fmt(res['angleRad'] as double),
            unit: 'rad',
          ),
          MathStatItem(
            'Unit Vector û',
            '(${MathToolSpec.fmt(res['unitX'] as double, decimals: 4)}, ${MathToolSpec.fmt(res['unitY'] as double, decimals: 4)})',
          ),
          MathStatItem(
            'Left Normal (-y, x)',
            '(${MathToolSpec.fmt(res['normalX'] as double)}, ${MathToolSpec.fmt(res['normalY'] as double)})',
          ),
        ],
      );
    },
  ),

  // 6. Scalar Triple Product & Coplanarity
  MathToolSpec(
    id: 'vector_coplanarity',
    title: 'Scalar Triple Product & Coplanarity',
    description: 'Computes u · (v × w), parallelepiped/tetrahedron volume, and tests coplanarity.',
    icon: Icons.view_in_ar_outlined,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'scalar triple product',
      'coplanar',
      'volume',
      'parallelepiped',
      '3d vectors',
    ],
    formula: 'V = |u · (v × w)|  |  Coplanar ⟺ V = 0',
    fields: [
      MathFieldSpec.text(
        key: 'u',
        label: 'Vector u (x, y, z)',
        defaultValue: '1, 2, 3',
      ),
      MathFieldSpec.text(
        key: 'v',
        label: 'Vector v (x, y, z)',
        defaultValue: '4, 5, 6',
      ),
      MathFieldSpec.text(
        key: 'w',
        label: 'Vector w (x, y, z)',
        defaultValue: '7, 8, 10',
      ),
    ],
    compute: (v) {
      final u = LinearAlgebraExtendedEngine.parseVector3(
        v['u'] ?? '',
        name: 'Vector u',
      );
      final vecV = LinearAlgebraExtendedEngine.parseVector3(
        v['v'] ?? '',
        name: 'Vector v',
      );
      final w = LinearAlgebraExtendedEngine.parseVector3(
        v['w'] ?? '',
        name: 'Vector w',
      );
      final res = LinearAlgebraExtendedEngine.scalarTripleProduct(u, vecV, w);
      final triple = res['tripleProduct'] as double;
      final isCop = res['isCoplanar'] as bool;
      final c = res['crossVW'] as List<double>;
      return MathToolOutput(
        primaryLabel: 'Scalar Triple Product',
        primaryValue: MathToolSpec.fmt(triple),
        secondaryLabel: 'Coplanarity',
        secondaryValue: isCop
            ? 'Coplanar (Linearly Dependent)'
            : 'Non-Coplanar (3D Span)',
        stats: [
          MathStatItem(
            'Parallelepiped Volume',
            MathToolSpec.fmt(res['parallelepipedVolume'] as double),
          ),
          MathStatItem(
            'Tetrahedron Volume',
            MathToolSpec.fmt(res['tetrahedronVolume'] as double),
          ),
          MathStatItem(
            'Cross (v × w)',
            '(${c.map(MathToolSpec.fmt).join(', ')})',
          ),
        ],
      );
    },
  ),

  // 7. 2x2 LU Factorization (A = LU)
  MathToolSpec(
    id: 'lu_decomposition_2x2',
    title: '2×2 LU Factorization (A = LU)',
    description: 'Computes Doolittle lower/upper triangular matrices L and U for A = LU.',
    icon: Icons.account_tree_outlined,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'lu decomposition',
      'triangular',
      'doolittle',
      'factorization',
      'matrix',
    ],
    formula: 'A = L · U  (l₁₁ = l₂₂ = 1)',
    fields: [
      MathFieldSpec.number(key: 'a00', label: 'a₁₁', defaultValue: '4'),
      MathFieldSpec.number(key: 'a01', label: 'a₁₂', defaultValue: '3'),
      MathFieldSpec.number(key: 'a10', label: 'a₂₁', defaultValue: '6'),
      MathFieldSpec.number(key: 'a11', label: 'a₂₂', defaultValue: '3'),
    ],
    compute: (v) {
      final res = LinearAlgebraExtendedEngine.luDecomposition2x2(
        MathToolSpec.reqNum(v, 'a00', 'a₁₁'),
        MathToolSpec.reqNum(v, 'a01', 'a₁₂'),
        MathToolSpec.reqNum(v, 'a10', 'a₂₁'),
        MathToolSpec.reqNum(v, 'a11', 'a₂₂'),
      );
      return MathToolOutput(
        primaryLabel: 'Upper Triangular U',
        primaryValue: res['uString'] as String,
        secondaryLabel: 'Determinant (u₁₁ · u₂₂)',
        secondaryValue: MathToolSpec.fmt(res['determinant'] as double),
        details: 'Unit Lower Triangular L:\n${res['lString']}',
      );
    },
  ),

  // 8. 2x2 Singular Values & Condition Number
  MathToolSpec(
    id: 'svd_condition_2x2',
    title: '2×2 Singular Values & Condition Number',
    description: 'Computes singular values σ₁, σ₂, spectral norm, and condition number κ(A) = σ₁/σ₂.',
    icon: Icons.stacked_line_chart_rounded,
    subcategory: ToolSubcategory.linearAlgebra,
    keywords: [
      'svd',
      'singular values',
      'condition number',
      'spectral norm',
      'stability',
    ],
    formula: 'σᵢ = √λᵢ(AᵀA),  κ₂(A) = σ₁ / σ₂',
    fields: [
      MathFieldSpec.number(key: 'a', label: 'a₁₁', defaultValue: '3'),
      MathFieldSpec.number(key: 'b', label: 'a₁₂', defaultValue: '1'),
      MathFieldSpec.number(key: 'c', label: 'a₂₁', defaultValue: '1'),
      MathFieldSpec.number(key: 'd', label: 'a₂₂', defaultValue: '3'),
    ],
    compute: (v) {
      final res = LinearAlgebraExtendedEngine.svdAndCondition2x2(
        MathToolSpec.reqNum(v, 'a', 'a₁₁'),
        MathToolSpec.reqNum(v, 'b', 'a₁₂'),
        MathToolSpec.reqNum(v, 'c', 'a₂₁'),
        MathToolSpec.reqNum(v, 'd', 'a₂₂'),
      );
      final cond = res['conditionNumber'] as double;
      return MathToolOutput(
        primaryLabel: 'Condition Number κ(A)',
        primaryValue: cond.isFinite ? MathToolSpec.fmt(cond) : '∞ (Singular)',
        secondaryLabel: 'Numerical Conditioning',
        secondaryValue: (res['isWellConditioned'] as bool)
            ? 'Well-Conditioned (< 100)'
            : 'Ill-Conditioned / Sensitive',
        stats: [
          MathStatItem(
            'Largest Singular Value σ₁',
            MathToolSpec.fmt(res['sigma1'] as double),
            highlighted: true,
          ),
          MathStatItem(
            'Smallest Singular Value σ₂',
            MathToolSpec.fmt(res['sigma2'] as double),
          ),
          MathStatItem(
            'Frobenius Norm ||A||_F',
            MathToolSpec.fmt(res['frobeniusNorm'] as double),
          ),
        ],
      );
    },
  ),
];
