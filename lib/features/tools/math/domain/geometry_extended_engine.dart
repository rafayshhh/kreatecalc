import 'dart:math' as math;

/// Pure-Dart Analytical Geometry, Quadrilaterals, Solids, Polygons,
/// Coordinate Transforms, and Oblique Triangle Solver engine.
class GeometryExtendedEngine {
  GeometryExtendedEngine._();

  /// Computes area, perimeter, diagonals/heights for quadrilaterals.
  static Map<String, dynamic> quadrilateralMetrics({
    required String type, // trapezoid, rhombus, kite, parallelogram
    required double a,
    required double b,
    required double thirdParam,
  }) {
    switch (type) {
      case 'trapezoid':
        // a = base1, b = base2, thirdParam = height h
        if (a <= 0 || b <= 0 || thirdParam <= 0) {
          throw ArgumentError('Bases and height must be positive');
        }
        final area = 0.5 * (a + b) * thirdParam;
        final midsegment = 0.5 * (a + b);
        final legIso = math.sqrt(
          math.pow((a - b).abs() / 2.0, 2) + thirdParam * thirdParam,
        );
        final isoPerimeter = a + b + 2 * legIso;
        return {
          'area': area,
          'secondaryLabel': 'Midsegment',
          'secondaryValue': midsegment,
          'extra1Label': 'Isosceles Slant Leg',
          'extra1Value': legIso,
          'extra2Label': 'Isosceles Perimeter',
          'extra2Value': isoPerimeter,
        };
      case 'rhombus':
        // a = diagonal p, b = diagonal q
        if (a <= 0 || b <= 0) {
          throw ArgumentError('Diagonals p and q must be positive');
        }
        final area = 0.5 * a * b;
        final side = math.sqrt((a / 2.0) * (a / 2.0) + (b / 2.0) * (b / 2.0));
        final perimeter = 4.0 * side;
        final acuteAngleDeg =
            2.0 * math.atan2(math.min(a, b), math.max(a, b)) * 180.0 / math.pi;
        return {
          'area': area,
          'secondaryLabel': 'Side Length',
          'secondaryValue': side,
          'extra1Label': 'Perimeter',
          'extra1Value': perimeter,
          'extra2Label': 'Acute Interior Angle',
          'extra2Value': acuteAngleDeg,
        };
      case 'kite':
        // a = diagonal p, b = diagonal q
        if (a <= 0 || b <= 0) {
          throw ArgumentError('Diagonals must be positive');
        }
        final area = 0.5 * a * b;
        final inradius = (a + b) > 0
            ? (2.0 * area) / (2.0 * (math.sqrt(a * a / 4 + b * b / 4)))
            : 0.0;
        return {
          'area': area,
          'secondaryLabel': 'Half-Product',
          'secondaryValue': area,
          'extra1Label': 'Symmetric Mid-Side',
          'extra1Value': math.sqrt(a * a / 4 + b * b / 4),
          'extra2Label': 'Equal-Arm Inradius Est.',
          'extra2Value': inradius,
        };
      case 'parallelogram':
        // a = base, b = slant side, thirdParam = included angle in degrees
        if (a <= 0 || b <= 0 || thirdParam <= 0 || thirdParam >= 180) {
          throw ArgumentError(
            'Sides must be positive and angle strictly in (0°, 180°)',
          );
        }
        final rad = thirdParam * math.pi / 180.0;
        final height = b * math.sin(rad);
        final area = a * height;
        final perimeter = 2.0 * (a + b);
        final d1 = math.sqrt(a * a + b * b + 2 * a * b * math.cos(rad));
        final d2 = math.sqrt(a * a + b * b - 2 * a * b * math.cos(rad));
        return {
          'area': area,
          'secondaryLabel': 'Perimeter',
          'secondaryValue': perimeter,
          'extra1Label': 'Height (h)',
          'extra1Value': height,
          'extra2Label': 'Long Diagonal',
          'extra2Value': math.max(d1, d2),
        };
      default:
        throw ArgumentError('Unknown quadrilateral type: $type');
    }
  }

  /// Frustum of a right circular cone with bottom radius R1, top radius R2, height h.
  static Map<String, dynamic> coneFrustum(double r1, double r2, double h) {
    if (r1 < 0 || r2 < 0 || h <= 0 || (r1 == 0 && r2 == 0)) {
      throw ArgumentError(
        'Radii must be non-negative (not both 0) and height > 0',
      );
    }
    final slant = math.sqrt(h * h + (r1 - r2) * (r1 - r2));
    final lateralArea = math.pi * (r1 + r2) * slant;
    final totalArea = lateralArea + math.pi * (r1 * r1 + r2 * r2);
    final volume = (math.pi * h / 3.0) * (r1 * r1 + r1 * r2 + r2 * r2);

    return {
      'slantHeight': slant,
      'lateralArea': lateralArea,
      'totalArea': totalArea,
      'volume': volume,
    };
  }

  /// Ellipsoid volume and Knud Thomsen surface area approximation (p = 1.6075).
  static Map<String, dynamic> ellipsoid(double a, double b, double c) {
    if (a <= 0 || b <= 0 || c <= 0) {
      throw ArgumentError('All semi-axes a, b, c must be positive');
    }
    final volume = (4.0 / 3.0) * math.pi * a * b * c;
    const p = 1.6075;
    final ap = math.pow(a * b, p);
    final bp = math.pow(a * c, p);
    final cp = math.pow(b * c, p);
    final surfaceArea = 4.0 * math.pi * math.pow((ap + bp + cp) / 3.0, 1.0 / p);

    return {
      'volume': volume,
      'surfaceArea': surfaceArea,
      'aspectRatio': math.max(a, math.max(b, c)) / math.min(a, math.min(b, c)),
    };
  }

  /// Exact properties of the 5 Platonic regular polyhedra.
  static Map<String, dynamic> platonicSolid(String solid, double a) {
    if (a <= 0) throw ArgumentError('Edge length a must be positive');
    final s2 = math.sqrt(2.0);
    final s3 = math.sqrt(3.0);
    final s5 = math.sqrt(5.0);

    switch (solid) {
      case 'tetrahedron':
        return {
          'name': 'Regular Tetrahedron',
          'faces': 4,
          'edges': 6,
          'vertices': 4,
          'volume': (a * a * a) / (6.0 * s2),
          'surfaceArea': s3 * a * a,
          'inradius': a / math.sqrt(24.0),
          'circumradius': (a * math.sqrt(6.0)) / 4.0,
        };
      case 'cube':
        return {
          'name': 'Hexahedron (Cube)',
          'faces': 6,
          'edges': 12,
          'vertices': 8,
          'volume': a * a * a,
          'surfaceArea': 6.0 * a * a,
          'inradius': a / 2.0,
          'circumradius': (a * s3) / 2.0,
        };
      case 'octahedron':
        return {
          'name': 'Regular Octahedron',
          'faces': 8,
          'edges': 12,
          'vertices': 6,
          'volume': (s2 / 3.0) * a * a * a,
          'surfaceArea': 2.0 * s3 * a * a,
          'inradius': (a * math.sqrt(6.0)) / 6.0,
          'circumradius': (a * s2) / 2.0,
        };
      case 'dodecahedron':
        return {
          'name': 'Regular Dodecahedron',
          'faces': 12,
          'edges': 30,
          'vertices': 20,
          'volume': ((15.0 + 7.0 * s5) / 4.0) * a * a * a,
          'surfaceArea': 3.0 * math.sqrt(25.0 + 10.0 * s5) * a * a,
          'inradius': (a / 2.0) * math.sqrt((25.0 + 11.0 * s5) / 10.0),
          'circumradius': (a * s3 * (1.0 + s5)) / 4.0,
        };
      case 'icosahedron':
        return {
          'name': 'Regular Icosahedron',
          'faces': 20,
          'edges': 30,
          'vertices': 12,
          'volume': (5.0 * (3.0 + s5) / 12.0) * a * a * a,
          'surfaceArea': 5.0 * s3 * a * a,
          'inradius': (a * s3 * (3.0 + s5)) / 12.0,
          'circumradius': (a / 4.0) * math.sqrt(10.0 + 2.0 * s5),
        };
      default:
        throw ArgumentError('Unknown Platonic solid: $solid');
    }
  }

  /// Spherical cap with sphere radius R and cap height h.
  static Map<String, dynamic> sphericalCap(double r, double h) {
    if (r <= 0 || h <= 0 || h > 2.0 * r) {
      throw ArgumentError(
        'Sphere radius R > 0 and cap height h must satisfy 0 < h ≤ 2R',
      );
    }
    final volume = (math.pi * h * h / 3.0) * (3.0 * r - h);
    final curvedArea = 2.0 * math.pi * r * h;
    final baseRadius = math.sqrt(math.max(0.0, h * (2.0 * r - h)));
    final totalArea = curvedArea + math.pi * baseRadius * baseRadius;
    final fullSphereVolume = (4.0 / 3.0) * math.pi * r * r * r;

    return {
      'volume': volume,
      'curvedSurfaceArea': curvedArea,
      'totalSurfaceArea': totalArea,
      'capBaseRadius': baseRadius,
      'sphereFractionPercent': (volume / fullSphereVolume) * 100.0,
    };
  }

  /// Solves oblique triangles using SAS (a, angle C, b) or ASA (angle A, side c, angle B).
  static Map<String, dynamic> solveObliqueTriangle({
    required String mode, // 'SAS' or 'ASA'
    required double v1,
    required double v2,
    required double v3,
  }) {
    if (mode == 'SAS') {
      // v1 = side a, v2 = angle C (deg), v3 = side b
      final a = v1;
      final angleC = v2;
      final b = v3;
      if (a <= 0 || b <= 0 || angleC <= 0 || angleC >= 180) {
        throw ArgumentError(
          'Sides must be > 0 and included angle strictly between 0° and 180°',
        );
      }
      final radC = angleC * math.pi / 180.0;
      final c = math.sqrt(a * a + b * b - 2 * a * b * math.cos(radC));
      final cosA = ((b * b + c * c - a * a) / (2 * b * c)).clamp(-1.0, 1.0);
      final angleA = math.acos(cosA) * 180.0 / math.pi;
      final angleB = 180.0 - angleA - angleC;
      final area = 0.5 * a * b * math.sin(radC);
      return {
        'a': a,
        'b': b,
        'c': c,
        'angleA': angleA,
        'angleB': angleB,
        'angleC': angleC,
        'area': area,
        'perimeter': a + b + c,
      };
    } else if (mode == 'ASA') {
      // v1 = angle A (deg), v2 = included side c, v3 = angle B (deg)
      final angleA = v1;
      final c = v2;
      final angleB = v3;
      if (c <= 0 || angleA <= 0 || angleB <= 0 || (angleA + angleB) >= 180) {
        throw ArgumentError(
          'Included side c > 0 and A + B must be strictly less than 180°',
        );
      }
      final angleC = 180.0 - angleA - angleB;
      final sinC = math.sin(angleC * math.pi / 180.0);
      final a = c * math.sin(angleA * math.pi / 180.0) / sinC;
      final b = c * math.sin(angleB * math.pi / 180.0) / sinC;
      final area = 0.5 * a * c * math.sin(angleB * math.pi / 180.0);
      return {
        'a': a,
        'b': b,
        'c': c,
        'angleA': angleA,
        'angleB': angleB,
        'angleC': angleC,
        'area': area,
        'perimeter': a + b + c,
      };
    }
    throw ArgumentError('Unsupported triangle mode: $mode');
  }

  /// Computes 3D distance, midpoint between P1 and P2, and point-to-plane distance.
  static Map<String, dynamic> distance3DAndPlane({
    required double x1,
    required double y1,
    required double z1,
    required double x2,
    required double y2,
    required double z2,
    required double planeA,
    required double planeB,
    required double planeC,
    required double planeD,
  }) {
    final dx = x2 - x1;
    final dy = y2 - y1;
    final dz = z2 - z1;
    final distPoints = math.sqrt(dx * dx + dy * dy + dz * dz);
    final mid = [(x1 + x2) / 2.0, (y1 + y2) / 2.0, (z1 + z2) / 2.0];

    final planeNorm = math.sqrt(
      planeA * planeA + planeB * planeB + planeC * planeC,
    );
    if (planeNorm < 1e-12) {
      throw ArgumentError(
        'Plane normal coefficients (A, B, C) cannot all be 0',
      );
    }
    final distPlane =
        (planeA * x1 + planeB * y1 + planeC * z1 + planeD).abs() / planeNorm;

    return {
      'pointDistance': distPoints,
      'midpoint': mid,
      'pointToPlaneDistance': distPlane,
    };
  }

  /// Shoelace Formula for area, perimeter, and centroid of a polygon from vertices.
  static Map<String, dynamic> shoelacePolygon(String rawVertices) {
    final pairs = rawVertices
        .split(RegExp(r'[;\n]+'))
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (pairs.length < 3) {
      throw ArgumentError(
        'Enter at least 3 vertices separated by semicolons (e.g. "0,0; 4,0; 4,3; 0,3")',
      );
    }

    final xs = <double>[];
    final ys = <double>[];
    for (final p in pairs) {
      final nums = p
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .map(double.tryParse)
          .toList();
      if (nums.length != 2 || nums[0] == null || nums[1] == null) {
        throw ArgumentError('Invalid vertex coordinate "$p"; expected "x, y"');
      }
      xs.add(nums[0]!);
      ys.add(nums[1]!);
    }

    final n = xs.length;
    double signedArea2 = 0.0;
    double cxSum = 0.0;
    double cySum = 0.0;
    double perimeter = 0.0;

    for (int i = 0; i < n; i++) {
      final j = (i + 1) % n;
      final cross = xs[i] * ys[j] - xs[j] * ys[i];
      signedArea2 += cross;
      cxSum += (xs[i] + xs[j]) * cross;
      cySum += (ys[i] + ys[j]) * cross;
      final dx = xs[j] - xs[i];
      final dy = ys[j] - ys[i];
      perimeter += math.sqrt(dx * dx + dy * dy);
    }

    final signedArea = 0.5 * signedArea2;
    final area = signedArea.abs();
    final cx = area > 1e-12
        ? cxSum / (6.0 * signedArea)
        : xs.reduce((a, b) => a + b) / n;
    final cy = area > 1e-12
        ? cySum / (6.0 * signedArea)
        : ys.reduce((a, b) => a + b) / n;

    return {
      'verticesCount': n,
      'area': area,
      'perimeter': perimeter,
      'centroidX': cx,
      'centroidY': cy,
      'orientation': signedArea >= 0 ? 'Counter-Clockwise' : 'Clockwise',
    };
  }

  /// Intersection and acute angle between 2D lines a1x + b1y = c1 and a2x + b2y = c2.
  static Map<String, dynamic> lineIntersection2D(
    double a1,
    double b1,
    double c1,
    double a2,
    double b2,
    double c2,
  ) {
    final n1 = math.sqrt(a1 * a1 + b1 * b1);
    final n2 = math.sqrt(a2 * a2 + b2 * b2);
    if (n1 < 1e-12 || n2 < 1e-12) {
      throw ArgumentError('Coefficients (a, b) for a line cannot both be 0');
    }

    final det = a1 * b2 - a2 * b1;
    if (det.abs() < 1e-12) {
      final isCoincident =
          (a1 * c2 - a2 * c1).abs() < 1e-9 && (b1 * c2 - b2 * c1).abs() < 1e-9;
      return {
        'intersects': false,
        'status': isCoincident
            ? 'Coincident Lines (Infinitely Many Intersections)'
            : 'Parallel Lines (No Intersection)',
        'angleDeg': 0.0,
      };
    }

    final x = (c1 * b2 - c2 * b1) / det;
    final y = (a1 * c2 - a2 * c1) / det;
    final cosTheta = ((a1 * a2 + b1 * b2).abs() / (n1 * n2)).clamp(-1.0, 1.0);
    final angleDeg = math.acos(cosTheta) * 180.0 / math.pi;

    return {
      'intersects': true,
      'status': 'Unique Intersection',
      'x': x,
      'y': y,
      'angleDeg': angleDeg,
      'isPerpendicular': (angleDeg - 90.0).abs() < 1e-6,
    };
  }

  /// Converts between Cartesian (x, y, z) and Polar / Cylindrical / Spherical.
  static Map<String, dynamic> convertCoordinates({
    required String mode, // cartesianToSpherical, cartesianToCylindrical, sphericalToCartesian, polarToCartesian
    required double v1,
    required double v2,
    required double v3,
  }) {
    switch (mode) {
      case 'cartesianToCylindrical':
        final r = math.sqrt(v1 * v1 + v2 * v2);
        final thetaDeg = math.atan2(v2, v1) * 180.0 / math.pi;
        return {
          'primary':
              '(r=${_clean(r)}, θ=${_clean(thetaDeg)}°, z=${_clean(v3)})',
          'c1': r,
          'c2': thetaDeg,
          'c3': v3,
          'labels': ['Radius r', 'Azimuth θ (°)', 'Height z'],
        };
      case 'cartesianToSpherical':
        final rho = math.sqrt(v1 * v1 + v2 * v2 + v3 * v3);
        final thetaDeg = math.atan2(v2, v1) * 180.0 / math.pi;
        final phiDeg = rho > 1e-12
            ? math.acos((v3 / rho).clamp(-1.0, 1.0)) * 180.0 / math.pi
            : 0.0;
        return {
          'primary':
              '(ρ=${_clean(rho)}, θ=${_clean(thetaDeg)}°, φ=${_clean(phiDeg)}°)',
          'c1': rho,
          'c2': thetaDeg,
          'c3': phiDeg,
          'labels': ['Radius ρ', 'Azimuth θ (°)', 'Polar Angle φ (°)'],
        };
      case 'sphericalToCartesian':
        if (v1 < 0) throw ArgumentError('Radial distance ρ cannot be negative');
        final tRad = v2 * math.pi / 180.0;
        final pRad = v3 * math.pi / 180.0;
        final x = v1 * math.sin(pRad) * math.cos(tRad);
        final y = v1 * math.sin(pRad) * math.sin(tRad);
        final z = v1 * math.cos(pRad);
        return {
          'primary': '(x=${_clean(x)}, y=${_clean(y)}, z=${_clean(z)})',
          'c1': x,
          'c2': y,
          'c3': z,
          'labels': ['X Coordinate', 'Y Coordinate', 'Z Coordinate'],
        };
      case 'cylindricalToCartesian':
        if (v1 < 0)
          throw ArgumentError('Cylindrical radius r cannot be negative');
        final tRad = v2 * math.pi / 180.0;
        final x = v1 * math.cos(tRad);
        final y = v1 * math.sin(tRad);
        return {
          'primary': '(x=${_clean(x)}, y=${_clean(y)}, z=${_clean(v3)})',
          'c1': x,
          'c2': y,
          'c3': v3,
          'labels': ['X Coordinate', 'Y Coordinate', 'Z Coordinate'],
        };
      default:
        throw ArgumentError('Unsupported coordinate conversion: $mode');
    }
  }

  static String _clean(double v) {
    if (v.abs() < 1e-11) return '0';
    return v
        .toStringAsFixed(4)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }
}
