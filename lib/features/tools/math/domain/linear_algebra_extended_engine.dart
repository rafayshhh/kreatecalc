import 'dart:math' as math;

/// Extended pure-Dart Linear Algebra engine for 3x3 matrices, LU/SVD
/// factorizations, 2x2 matrix algebra, 2D vectors, and scalar triple products.
class LinearAlgebraExtendedEngine {
  LinearAlgebraExtendedEngine._();

  /// Parses a 3x3 matrix from semicolon/newline-separated rows of 3 numbers.
  static List<List<double>> parseMatrix3x3(String raw) {
    final rows = raw
        .split(RegExp(r'[;\n]+'))
        .map((r) => r.trim())
        .where((r) => r.isNotEmpty)
        .toList();
    if (rows.length != 3) {
      throw ArgumentError(
        'Enter 3 rows separated by semicolons (e.g. "1,2,3; 0,1,4; 5,6,0")',
      );
    }
    final matrix = <List<double>>[];
    for (final row in rows) {
      final cols = row
          .split(RegExp(r'[,\s]+'))
          .where((c) => c.isNotEmpty)
          .map(double.tryParse)
          .toList();
      if (cols.length != 3 || cols.any((v) => v == null)) {
        throw ArgumentError('Each row must contain exactly 3 valid numbers');
      }
      matrix.add(cols.cast<double>());
    }
    return matrix;
  }

  /// Parses a list of 3 numbers representing a 3D vector.
  static List<double> parseVector3(String raw, {String name = 'Vector'}) {
    final parts = raw
        .split(RegExp(r'[,\s]+'))
        .where((s) => s.isNotEmpty)
        .map(double.tryParse)
        .toList();
    if (parts.length != 3 || parts.any((v) => v == null)) {
      throw ArgumentError('$name must contain exactly 3 numbers');
    }
    return parts.cast<double>();
  }

  static double determinant3x3(List<List<double>> m) {
    return m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) -
        m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
        m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]);
  }

  /// Computes 3x3 determinant, trace, Frobenius norm, and matrix rank.
  static Map<String, dynamic> matrix3x3Metrics(List<List<double>> m) {
    final det = determinant3x3(m);
    final trace = m[0][0] + m[1][1] + m[2][2];
    double sumSq = 0;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        sumSq += m[i][j] * m[i][j];
      }
    }
    final frobenius = math.sqrt(sumSq);
    final rank = _computeRank3x3(m);

    return {
      'determinant': det,
      'trace': trace,
      'frobeniusNorm': frobenius,
      'rank': rank,
      'isInvertible': det.abs() >= 1e-12,
    };
  }

  static int _computeRank3x3(List<List<double>> m) {
    final work = List.generate(3, (i) => List<double>.from(m[i]));
    int rank = 0;
    for (int col = 0; col < 3 && rank < 3; col++) {
      int pivot = rank;
      for (int r = rank + 1; r < 3; r++) {
        if (work[r][col].abs() > work[pivot][col].abs()) pivot = r;
      }
      if (work[pivot][col].abs() < 1e-10) continue;
      final tmp = work[rank];
      work[rank] = work[pivot];
      work[pivot] = tmp;
      final pv = work[rank][col];
      for (int r = rank + 1; r < 3; r++) {
        final f = work[r][col] / pv;
        for (int c = col; c < 3; c++) {
          work[r][c] -= f * work[rank][c];
        }
      }
      rank++;
    }
    return rank;
  }

  /// Computes cofactor matrix, adjugate, determinant, and full 3x3 inverse.
  static Map<String, dynamic> matrix3x3Inverse(List<List<double>> m) {
    final cofactors = List.generate(3, (_) => List.filled(3, 0.0));
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final sub = <double>[];
        for (int i = 0; i < 3; i++) {
          if (i == r) continue;
          for (int j = 0; j < 3; j++) {
            if (j == c) continue;
            sub.add(m[i][j]);
          }
        }
        final minor = sub[0] * sub[3] - sub[1] * sub[2];
        cofactors[r][c] = ((r + c) % 2 == 0 ? 1 : -1) * minor;
      }
    }

    final det =
        m[0][0] * cofactors[0][0] +
        m[0][1] * cofactors[0][1] +
        m[0][2] * cofactors[0][2];

    if (det.abs() < 1e-12) {
      throw ArgumentError(
        'Matrix is singular (det = 0); inverse does not exist',
      );
    }

    // Adjugate is transpose of cofactor matrix
    final adjugate = List.generate(
      3,
      (i) => List.generate(3, (j) => cofactors[j][i]),
    );
    final inverse = List.generate(
      3,
      (i) => List.generate(3, (j) => adjugate[i][j] / det),
    );

    return {
      'determinant': det,
      'adjugate': adjugate,
      'inverse': inverse,
      'inverseString': formatMatrix(inverse),
      'adjugateString': formatMatrix(adjugate, decimals: 2),
    };
  }

  /// Performs 2x2 matrix arithmetic: sum, difference, AB, BA, transposes.
  static Map<String, dynamic> matrix2x2Arithmetic({
    required double a00,
    required double a01,
    required double a10,
    required double a11,
    required double b00,
    required double b01,
    required double b10,
    required double b11,
  }) {
    final sum = [
      [a00 + b00, a01 + b01],
      [a10 + b10, a11 + b11],
    ];
    final diff = [
      [a00 - b00, a01 - b01],
      [a10 - b10, a11 - b11],
    ];
    final ab = [
      [a00 * b00 + a01 * b10, a00 * b01 + a01 * b11],
      [a10 * b00 + a11 * b10, a10 * b01 + a11 * b11],
    ];
    final ba = [
      [b00 * a00 + b01 * a10, b00 * a01 + b01 * a11],
      [b10 * a00 + b11 * a10, b10 * a01 + b11 * a11],
    ];
    final transposeA = [
      [a00, a10],
      [a01, a11],
    ];

    return {
      'sum': sum,
      'difference': diff,
      'productAB': ab,
      'productBA': ba,
      'transposeA': transposeA,
      'sumString': formatMatrix(sum, decimals: 3),
      'diffString': formatMatrix(diff, decimals: 3),
      'abString': formatMatrix(ab, decimals: 3),
      'baString': formatMatrix(ba, decimals: 3),
      'transposeAString': formatMatrix(transposeA, decimals: 3),
    };
  }

  /// 2D Vector Polar <-> Cartesian converter with unit vector and left normal.
  static Map<String, dynamic> vector2DPolar({
    required String mode, // 'toPolar' or 'toCartesian'
    required double first,
    required double second,
  }) {
    final double x;
    final double y;
    final double r;
    final double thetaDeg;

    if (mode == 'toPolar') {
      x = first;
      y = second;
      r = math.sqrt(x * x + y * y);
      thetaDeg = math.atan2(y, x) * 180.0 / math.pi;
    } else if (mode == 'toCartesian') {
      r = first;
      if (r < 0) throw ArgumentError('Vector magnitude r cannot be negative');
      thetaDeg = second;
      final rad = thetaDeg * math.pi / 180.0;
      x = r * math.cos(rad);
      y = r * math.sin(rad);
    } else {
      throw ArgumentError('Unsupported mode: $mode');
    }

    final ux = r > 1e-12 ? x / r : 0.0;
    final uy = r > 1e-12 ? y / r : 0.0;

    return {
      'x': x,
      'y': y,
      'magnitude': r,
      'angleDeg': thetaDeg,
      'angleRad': thetaDeg * math.pi / 180.0,
      'unitX': ux,
      'unitY': uy,
      'normalX': -y,
      'normalY': x,
    };
  }

  /// Scalar triple product u · (v × w), parallelepiped/tetrahedron volumes, coplanarity.
  static Map<String, dynamic> scalarTripleProduct(
    List<double> u,
    List<double> v,
    List<double> w,
  ) {
    if (u.length != 3 || v.length != 3 || w.length != 3) {
      throw ArgumentError('All three vectors must be 3-dimensional');
    }
    final cx = v[1] * w[2] - v[2] * w[1];
    final cy = v[2] * w[0] - v[0] * w[2];
    final cz = v[0] * w[1] - v[1] * w[0];
    final triple = u[0] * cx + u[1] * cy + u[2] * cz;
    final parallelepipedVol = triple.abs();
    final tetrahedronVol = parallelepipedVol / 6.0;

    return {
      'crossVW': [cx, cy, cz],
      'tripleProduct': triple,
      'parallelepipedVolume': parallelepipedVol,
      'tetrahedronVolume': tetrahedronVol,
      'isCoplanar': triple.abs() < 1e-9,
    };
  }

  /// Doolittle LU decomposition for 2x2 matrix A = L * U without pivoting.
  static Map<String, dynamic> luDecomposition2x2(
    double a00,
    double a01,
    double a10,
    double a11,
  ) {
    if (a00.abs() < 1e-12) {
      throw ArgumentError(
        'Top-left pivot a₁₁ is zero; matrix requires row permutation (PLU)',
      );
    }
    final l10 = a10 / a00;
    final u11 = a11 - l10 * a01;
    final L = [
      [1.0, 0.0],
      [l10, 1.0],
    ];
    final U = [
      [a00, a01],
      [0.0, u11],
    ];
    final det = a00 * u11;

    return {
      'L': L,
      'U': U,
      'lString': formatMatrix(L, decimals: 4),
      'uString': formatMatrix(U, decimals: 4),
      'determinant': det,
    };
  }

  /// Singular values σ₁, σ₂, spectral norm, and condition number κ(A) for 2x2 A.
  static Map<String, dynamic> svdAndCondition2x2(
    double a,
    double b,
    double c,
    double d,
  ) {
    // Gram matrix A^T * A = [[p, q], [q, r]]
    final p = a * a + c * c;
    final q = a * b + c * d;
    final r = b * b + d * d;

    final trace = p + r;
    final diff = p - r;
    final disc = math.sqrt(diff * diff + 4 * q * q);

    final lam1 = math.max(0.0, (trace + disc) / 2.0);
    final lam2 = math.max(0.0, (trace - disc) / 2.0);

    final sigma1 = math.sqrt(lam1);
    final sigma2 = math.sqrt(lam2);
    final conditionNumber = sigma2 > 1e-12 ? sigma1 / sigma2 : double.infinity;

    return {
      'sigma1': sigma1,
      'sigma2': sigma2,
      'spectralNorm': sigma1,
      'frobeniusNorm': math.sqrt(lam1 + lam2),
      'conditionNumber': conditionNumber,
      'isWellConditioned': conditionNumber.isFinite && conditionNumber < 100.0,
    };
  }

  static String formatMatrix(List<List<double>> m, {int decimals = 4}) {
    return m
        .map(
          (row) =>
              '[ ${row.map((v) => _cleanDouble(v, decimals: decimals)).join(', ')} ]',
        )
        .join('\n');
  }

  static String _cleanDouble(double v, {int decimals = 4}) {
    if (v.abs() < 1e-12) return '0';
    final s = v.toStringAsFixed(decimals);
    if (s.contains('.')) {
      return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }
}
