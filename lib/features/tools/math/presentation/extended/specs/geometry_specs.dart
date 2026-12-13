import 'package:flutter/material.dart';

import '../../../../domain/tool_definition.dart';
import '../../../domain/geometry_extended_engine.dart';
import '../math_tool_spec.dart';

/// Group C: 10 Analytical Geometry, 2D Shapes & 3D Solids Tools (#17 - #26).
final List<MathToolSpec> geometrySpecs = [
  // 17. Trapezoid, Rhombus, Kite & Parallelogram
  MathToolSpec(
    id: 'trapezoid_rhombus_geometry',
    title: 'Trapezoid, Rhombus & Kite Geometry',
    description: 'Calculates area, perimeter, diagonals, midsegment, and angles across special quadrilaterals.',
    icon: Icons.hexagon_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'trapezoid',
      'rhombus',
      'kite',
      'parallelogram',
      'quadrilateral',
      'area',
    ],
    formula: 'Trapezoid A = ½(a + b)h  |  Rhombus/Kite A = ½pq',
    fields: [
      MathFieldSpec.choice(
        key: 'type',
        label: 'Quadrilateral Shape',
        defaultValue: 'trapezoid',
        choices: const [
          MathFieldChoice('trapezoid', 'Trapezoid'),
          MathFieldChoice('rhombus', 'Rhombus'),
          MathFieldChoice('kite', 'Kite'),
          MathFieldChoice('parallelogram', 'Parallelogram'),
        ],
      ),
      MathFieldSpec.number(
        key: 'a',
        label: 'Base a',
        defaultValue: '10',
        dynamicLabel: (v) {
          switch (v['type']) {
            case 'rhombus':
            case 'kite':
              return 'Diagonal p';
            case 'parallelogram':
              return 'Base a';
            default:
              return 'Base a';
          }
        },
      ),
      MathFieldSpec.number(
        key: 'b',
        label: 'Base b',
        defaultValue: '6',
        dynamicLabel: (v) {
          switch (v['type']) {
            case 'rhombus':
            case 'kite':
              return 'Diagonal q';
            case 'parallelogram':
              return 'Side b';
            default:
              return 'Base b';
          }
        },
      ),
      MathFieldSpec.number(
        key: 'third',
        label: 'Height h',
        defaultValue: '4',
        visibleWhen: (v) =>
            v['type'] == 'trapezoid' || v['type'] == 'parallelogram',
        dynamicLabel: (v) =>
            v['type'] == 'parallelogram' ? 'Angle θ (°)' : 'Height h',
      ),
    ],
    compute: (v) {
      final type = v['type'] ?? 'trapezoid';
      final a = MathToolSpec.reqNum(v, 'a', 'First dimension');
      final b = MathToolSpec.reqNum(v, 'b', 'Second dimension');
      final third = (type == 'trapezoid' || type == 'parallelogram')
          ? MathToolSpec.reqNum(
              v,
              'third',
              type == 'parallelogram' ? 'Angle θ' : 'Height h',
            )
          : 0.0;
      final res = GeometryExtendedEngine.quadrilateralMetrics(
        type: type,
        a: a,
        b: b,
        thirdParam: third,
      );
      return MathToolOutput(
        primaryLabel: 'Area',
        primaryValue: MathToolSpec.fmt(res['area'] as double),
        secondaryLabel: res['secondaryLabel'] as String,
        secondaryValue: MathToolSpec.fmt(res['secondaryValue'] as double),
        stats: [
          MathStatItem(
            res['extra1Label'] as String,
            MathToolSpec.fmt(res['extra1Value'] as double),
          ),
          MathStatItem(
            res['extra2Label'] as String,
            MathToolSpec.fmt(res['extra2Value'] as double),
          ),
        ],
      );
    },
  ),

  // 18. Cone Frustum 3D
  MathToolSpec(
    id: 'frustum_calculator',
    title: 'Cone Frustum (Truncated Cone)',
    description: 'Computes volume, slant height, lateral surface area, and total surface area of a frustum.',
    icon: Icons.filter_alt_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: ['frustum', 'truncated cone', '3d', 'volume', 'surface area'],
    formula: 'V = (πh/3)(R₁² + R₁R₂ + R₂²)',
    fields: [
      MathFieldSpec.number(
        key: 'r1',
        label: 'Bottom Radius R₁',
        defaultValue: '5',
      ),
      MathFieldSpec.number(
        key: 'r2',
        label: 'Top Radius R₂',
        defaultValue: '3',
      ),
      MathFieldSpec.number(key: 'h', label: 'Height h', defaultValue: '6'),
    ],
    compute: (v) {
      final res = GeometryExtendedEngine.coneFrustum(
        MathToolSpec.reqNum(v, 'r1', 'R₁'),
        MathToolSpec.reqNum(v, 'r2', 'R₂'),
        MathToolSpec.reqNum(v, 'h', 'Height h'),
      );
      return MathToolOutput(
        primaryLabel: 'Frustum Volume',
        primaryValue: MathToolSpec.fmt(res['volume'] as double),
        secondaryLabel: 'Total Surface Area',
        secondaryValue: MathToolSpec.fmt(res['totalArea'] as double),
        stats: [
          MathStatItem(
            'Lateral Surface Area',
            MathToolSpec.fmt(res['lateralArea'] as double),
          ),
          MathStatItem(
            'Slant Height s',
            MathToolSpec.fmt(res['slantHeight'] as double),
          ),
        ],
      );
    },
  ),

  // 19. Ellipsoid 3D
  MathToolSpec(
    id: 'ellipsoid_calculator',
    title: 'Ellipsoid 3D Volume & Surface Area',
    description: 'Computes exact 3D ellipsoid volume and Knud Thomsen surface area from semi-axes (a, b, c).',
    icon: Icons.egg_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: ['ellipsoid', '3d', 'volume', 'surface area', 'semi-axes'],
    formula: 'V = (4/3)πabc',
    fields: [
      MathFieldSpec.number(key: 'a', label: 'Semi-Axis a', defaultValue: '5'),
      MathFieldSpec.number(key: 'b', label: 'Semi-Axis b', defaultValue: '4'),
      MathFieldSpec.number(key: 'c', label: 'Semi-Axis c', defaultValue: '3'),
    ],
    compute: (v) {
      final res = GeometryExtendedEngine.ellipsoid(
        MathToolSpec.reqNum(v, 'a', 'a'),
        MathToolSpec.reqNum(v, 'b', 'b'),
        MathToolSpec.reqNum(v, 'c', 'c'),
      );
      return MathToolOutput(
        primaryLabel: 'Ellipsoid Volume',
        primaryValue: MathToolSpec.fmt(res['volume'] as double),
        secondaryLabel: 'Surface Area (Thomsen)',
        secondaryValue: MathToolSpec.fmt(res['surfaceArea'] as double),
        stats: [
          MathStatItem(
            'Max/Min Aspect Ratio',
            MathToolSpec.fmt(res['aspectRatio'] as double),
          ),
        ],
      );
    },
  ),

  // 20. Platonic Solids (5 Regular Polyhedra)
  MathToolSpec(
    id: 'platonic_solids',
    title: 'Platonic Solids (5 Polyhedra)',
    description: 'Computes volume, surface area, inradius, circumradius, and Euler V-E+F for Platonic solids.',
    icon: Icons.diamond_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'platonic solids',
      'tetrahedron',
      'octahedron',
      'dodecahedron',
      'icosahedron',
    ],
    formula: 'Euler Characteristic: V - E + F = 2',
    fields: [
      MathFieldSpec.choice(
        key: 'solid',
        label: 'Platonic Solid',
        defaultValue: 'icosahedron',
        choices: const [
          MathFieldChoice('tetrahedron', 'Tetrahedron (4F)'),
          MathFieldChoice('cube', 'Hexahedron / Cube (6F)'),
          MathFieldChoice('octahedron', 'Octahedron (8F)'),
          MathFieldChoice('dodecahedron', 'Dodecahedron (12F)'),
          MathFieldChoice('icosahedron', 'Icosahedron (20F)'),
        ],
      ),
      MathFieldSpec.number(
        key: 'edge',
        label: 'Edge Length a',
        defaultValue: '4',
      ),
    ],
    compute: (v) {
      final solid = v['solid'] ?? 'icosahedron';
      final a = MathToolSpec.reqNum(v, 'edge', 'Edge length');
      final res = GeometryExtendedEngine.platonicSolid(solid, a);
      return MathToolOutput(
        primaryLabel: '${res['name']} Volume',
        primaryValue: MathToolSpec.fmt(res['volume'] as double),
        secondaryLabel: 'Surface Area',
        secondaryValue: MathToolSpec.fmt(res['surfaceArea'] as double),
        stats: [
          MathStatItem(
            'Faces / Edges / Vertices',
            '${res['faces']} / ${res['edges']} / ${res['vertices']}',
          ),
          MathStatItem(
            'Inradius r_in',
            MathToolSpec.fmt(res['inradius'] as double),
          ),
          MathStatItem(
            'Circumradius R_out',
            MathToolSpec.fmt(res['circumradius'] as double),
          ),
        ],
      );
    },
  ),

  // 21. Spherical Cap & Zone Calculator
  MathToolSpec(
    id: 'spherical_cap_sector',
    title: 'Spherical Cap & Zone',
    description: 'Calculates spherical cap volume, curved/total area, and cap base radius from R and h.',
    icon: Icons.public_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: ['spherical cap', 'dome', 'sphere segment', 'volume'],
    formula: 'V = (πh²/3)(3R - h),  A_curved = 2πRh',
    fields: [
      MathFieldSpec.number(
        key: 'r',
        label: 'Sphere Radius R',
        defaultValue: '10',
      ),
      MathFieldSpec.number(
        key: 'h',
        label: 'Cap Height h (0 < h ≤ 2R)',
        defaultValue: '4',
      ),
    ],
    compute: (v) {
      final res = GeometryExtendedEngine.sphericalCap(
        MathToolSpec.reqNum(v, 'r', 'Sphere radius R'),
        MathToolSpec.reqNum(v, 'h', 'Cap height h'),
      );
      return MathToolOutput(
        primaryLabel: 'Cap Volume',
        primaryValue: MathToolSpec.fmt(res['volume'] as double),
        secondaryLabel: 'Curved Surface Area',
        secondaryValue: MathToolSpec.fmt(res['curvedSurfaceArea'] as double),
        stats: [
          MathStatItem(
            'Total Surface Area (w/ base)',
            MathToolSpec.fmt(res['totalSurfaceArea'] as double),
          ),
          MathStatItem(
            'Cap Base Radius a',
            MathToolSpec.fmt(res['capBaseRadius'] as double),
          ),
          MathStatItem(
            'Share of Full Sphere',
            '${MathToolSpec.fmt(res['sphereFractionPercent'] as double, decimals: 2)}%',
          ),
        ],
      );
    },
  ),

  // 22. Oblique Triangle SAS & ASA Solver
  MathToolSpec(
    id: 'heron_sas_triangle',
    title: 'Oblique Triangle (SAS & ASA Solver)',
    description: 'Solves general triangles from Side-Angle-Side (SAS) or Angle-Side-Angle (ASA).',
    icon: Icons.change_history_rounded,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'triangle',
      'sas',
      'asa',
      'law of cosines',
      'law of sines',
      'oblique',
    ],
    formula: 'c² = a² + b² - 2ab·cos(C)  |  a/sin A = b/sin B = c/sin C',
    fields: [
      MathFieldSpec.choice(
        key: 'mode',
        label: 'Known Configuration',
        defaultValue: 'SAS',
        choices: const [
          MathFieldChoice('SAS', 'SAS (Side-Angle-Side)'),
          MathFieldChoice('ASA', 'ASA (Angle-Side-Angle)'),
        ],
      ),
      MathFieldSpec.number(
        key: 'v1',
        label: 'Side a',
        defaultValue: '7',
        dynamicLabel: (v) => v['mode'] == 'ASA' ? 'Angle A (°)' : 'Side a',
      ),
      MathFieldSpec.number(
        key: 'v2',
        label: 'Included Angle C (°)',
        defaultValue: '60',
        dynamicLabel: (v) =>
            v['mode'] == 'ASA' ? 'Included Side c' : 'Included Angle C (°)',
      ),
      MathFieldSpec.number(
        key: 'v3',
        label: 'Side b',
        defaultValue: '10',
        dynamicLabel: (v) => v['mode'] == 'ASA' ? 'Angle B (°)' : 'Side b',
      ),
    ],
    compute: (v) {
      final mode = v['mode'] ?? 'SAS';
      final res = GeometryExtendedEngine.solveObliqueTriangle(
        mode: mode,
        v1: MathToolSpec.reqNum(v, 'v1', 'Value 1'),
        v2: MathToolSpec.reqNum(v, 'v2', 'Value 2'),
        v3: MathToolSpec.reqNum(v, 'v3', 'Value 3'),
      );
      return MathToolOutput(
        primaryLabel: 'Triangle Area',
        primaryValue: MathToolSpec.fmt(res['area'] as double),
        secondaryLabel: 'Perimeter',
        secondaryValue: MathToolSpec.fmt(res['perimeter'] as double),
        stats: [
          MathStatItem(
            'Sides (a, b, c)',
            '${MathToolSpec.fmt(res['a'] as double, decimals: 3)}, ${MathToolSpec.fmt(res['b'] as double, decimals: 3)}, ${MathToolSpec.fmt(res['c'] as double, decimals: 3)}',
          ),
          MathStatItem(
            'Angles (A, B, C)',
            '${MathToolSpec.fmt(res['angleA'] as double, decimals: 2)}°, ${MathToolSpec.fmt(res['angleB'] as double, decimals: 2)}°, ${MathToolSpec.fmt(res['angleC'] as double, decimals: 2)}°',
          ),
        ],
      );
    },
  ),

  // 23. 3D Point Distance & Point-to-Plane Distance
  MathToolSpec(
    id: 'distance_3d_plane',
    title: '3D Distance & Point-to-Plane',
    description: 'Computes 3D Euclidean distance, midpoint, and orthogonal distance from P₁ to plane Ax+By+Cz+D=0.',
    icon: Icons.threed_rotation_rounded,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      '3d distance',
      'midpoint',
      'plane',
      'orthogonal distance',
      'spatial geometry',
    ],
    formula: 'd_plane = |Ax₁ + By₁ + Cz₁ + D| / √(A² + B² + C²)',
    fields: [
      MathFieldSpec.text(
        key: 'p1',
        label: 'Point P₁ (x₁, y₁, z₁)',
        defaultValue: '1, 2, 3',
      ),
      MathFieldSpec.text(
        key: 'p2',
        label: 'Point P₂ (x₂, y₂, z₂)',
        defaultValue: '4, 6, 3',
      ),
      MathFieldSpec.text(
        key: 'plane',
        label: 'Plane A, B, C, D (Ax+By+Cz+D=0)',
        defaultValue: '2, -1, 2, -5',
      ),
    ],
    compute: (v) {
      List<double> parseN(String key, int n, String label) {
        final parts = (v[key] ?? '')
            .split(RegExp(r'[,\s]+'))
            .where((s) => s.isNotEmpty)
            .map(double.tryParse)
            .toList();
        if (parts.length != n || parts.any((e) => e == null)) {
          throw ArgumentError('$label requires $n numbers');
        }
        return parts.cast<double>();
      }

      final p1 = parseN('p1', 3, 'Point P₁');
      final p2 = parseN('p2', 3, 'Point P₂');
      final pl = parseN('plane', 4, 'Plane');
      final res = GeometryExtendedEngine.distance3DAndPlane(
        x1: p1[0],
        y1: p1[1],
        z1: p1[2],
        x2: p2[0],
        y2: p2[1],
        z2: p2[2],
        planeA: pl[0],
        planeB: pl[1],
        planeC: pl[2],
        planeD: pl[3],
      );
      final mid = res['midpoint'] as List<double>;
      return MathToolOutput(
        primaryLabel: '3D Euclidean Distance |P₁P₂|',
        primaryValue: MathToolSpec.fmt(res['pointDistance'] as double),
        secondaryLabel: 'Distance P₁ to Plane',
        secondaryValue: MathToolSpec.fmt(res['pointToPlaneDistance'] as double),
        stats: [
          MathStatItem(
            'Midpoint M',
            '(${mid.map((e) => MathToolSpec.fmt(e, decimals: 3)).join(', ')})',
          ),
        ],
      );
    },
  ),

  // 24. Shoelace Polygon Area & Centroid
  MathToolSpec(
    id: 'shoelace_polygon_area',
    title: 'Shoelace Coordinate Polygon Area',
    description: 'Calculates area, perimeter, centroid, and vertex orientation from 2D polygon coordinates.',
    icon: Icons.polyline_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'shoelace',
      'polygon area',
      'centroid',
      'coordinates',
      'surveyor',
    ],
    formula: 'A = ½ |Σ (xᵢyᵢ₊₁ - xᵢ₊₁yᵢ)|',
    fields: [
      MathFieldSpec.text(
        key: 'vertices',
        label: 'Vertices (x, y separated by ;)',
        defaultValue: '0, 0; 6, 0; 6, 4; 3, 6; 0, 4',
      ),
    ],
    compute: (v) {
      final res = GeometryExtendedEngine.shoelacePolygon(v['vertices'] ?? '');
      return MathToolOutput(
        primaryLabel: 'Polygon Area',
        primaryValue: MathToolSpec.fmt(res['area'] as double),
        secondaryLabel: 'Centroid (Cx, Cy)',
        secondaryValue:
            '(${MathToolSpec.fmt(res['centroidX'] as double, decimals: 3)}, ${MathToolSpec.fmt(res['centroidY'] as double, decimals: 3)})',
        stats: [
          MathStatItem(
            'Perimeter',
            MathToolSpec.fmt(res['perimeter'] as double),
          ),
          MathStatItem('Vertex Count', '${res['verticesCount']}'),
          MathStatItem('Winding Order', res['orientation'] as String),
        ],
      );
    },
  ),

  // 25. 2D Line Intersection & Angle
  MathToolSpec(
    id: 'line_intersection_2d',
    title: '2D Line Intersection & Angle',
    description: 'Finds intersection point and acute angle between lines a₁x + b₁y = c₁ and a₂x + b₂y = c₂.',
    icon: Icons.close_fullscreen_rounded,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'line intersection',
      'angle between lines',
      'parallel',
      'perpendicular',
    ],
    formula: 'ax + by = c  |  cos θ = |a₁a₂ + b₁b₂| / (||n₁|| · ||n₂||)',
    fields: [
      MathFieldSpec.text(
        key: 'line1',
        label: 'Line 1 (a₁, b₁, c₁)',
        defaultValue: '2, 3, 12',
      ),
      MathFieldSpec.text(
        key: 'line2',
        label: 'Line 2 (a₂, b₂, c₂)',
        defaultValue: '4, -1, 10',
      ),
    ],
    compute: (v) {
      List<double> parse3(String key, String label) {
        final parts = (v[key] ?? '')
            .split(RegExp(r'[,\s]+'))
            .where((s) => s.isNotEmpty)
            .map(double.tryParse)
            .toList();
        if (parts.length != 3 || parts.any((e) => e == null)) {
          throw ArgumentError('$label must have 3 coefficients (a, b, c)');
        }
        return parts.cast<double>();
      }

      final l1 = parse3('line1', 'Line 1');
      final l2 = parse3('line2', 'Line 2');
      final res = GeometryExtendedEngine.lineIntersection2D(
        l1[0],
        l1[1],
        l1[2],
        l2[0],
        l2[1],
        l2[2],
      );
      if (res['intersects'] != true) {
        return MathToolOutput(
          primaryLabel: 'Line Relationship',
          primaryValue: res['status'] as String,
          stats: const [MathStatItem('Angle Between Lines', '0°')],
        );
      }
      final x = res['x'] as double;
      final y = res['y'] as double;
      final angle = res['angleDeg'] as double;
      final perp = res['isPerpendicular'] as bool;
      return MathToolOutput(
        primaryLabel: 'Intersection Point (x, y)',
        primaryValue: '(${MathToolSpec.fmt(x)}, ${MathToolSpec.fmt(y)})',
        secondaryLabel: 'Acute Intersection Angle',
        secondaryValue: '${MathToolSpec.fmt(angle, decimals: 3)}°',
        stats: [
          MathStatItem(
            'Orthogonality',
            perp ? 'Perpendicular (90°)' : 'Oblique',
          ),
        ],
      );
    },
  ),

  // 26. Polar, Cylindrical & Spherical Coordinates
  MathToolSpec(
    id: 'polar_cartesian_coords',
    title: 'Cylindrical & Spherical Coordinates',
    description: 'Converts between 3D Cartesian (x, y, z), Cylindrical (r, θ, z), and Spherical (ρ, θ, φ).',
    icon: Icons.explore_outlined,
    subcategory: ToolSubcategory.geometry,
    keywords: [
      'spherical coordinates',
      'cylindrical',
      'cartesian',
      'azimuth',
      'coordinate transform',
    ],
    formula: 'x = ρ sinφ cosθ,  y = ρ sinφ sinθ,  z = ρ cosφ',
    fields: [
      MathFieldSpec.choice(
        key: 'mode',
        label: 'Coordinate Transform',
        defaultValue: 'cartesianToSpherical',
        choices: const [
          MathFieldChoice('cartesianToSpherical', 'Cartesian → Spherical'),
          MathFieldChoice('cartesianToCylindrical', 'Cartesian → Cylindrical'),
          MathFieldChoice('sphericalToCartesian', 'Spherical → Cartesian'),
          MathFieldChoice('cylindricalToCartesian', 'Cylindrical → Cartesian'),
        ],
      ),
      MathFieldSpec.number(
        key: 'v1',
        label: 'x / r / ρ',
        defaultValue: '3',
        dynamicLabel: (v) {
          final m = v['mode'];
          if (m == 'sphericalToCartesian') return 'Radius ρ';
          if (m == 'cylindricalToCartesian') return 'Radius r';
          return 'Coordinate X';
        },
      ),
      MathFieldSpec.number(
        key: 'v2',
        label: 'y / θ (°)',
        defaultValue: '4',
        dynamicLabel: (v) {
          final m = v['mode'];
          if (m == 'sphericalToCartesian' || m == 'cylindricalToCartesian') {
            return 'Azimuth Angle θ (°)';
          }
          return 'Coordinate Y';
        },
      ),
      MathFieldSpec.number(
        key: 'v3',
        label: 'z / φ (°)',
        defaultValue: '5',
        dynamicLabel: (v) {
          if (v['mode'] == 'sphericalToCartesian') return 'Polar Angle φ (°)';
          return 'Coordinate Z';
        },
      ),
    ],
    compute: (v) {
      final res = GeometryExtendedEngine.convertCoordinates(
        mode: v['mode'] ?? 'cartesianToSpherical',
        v1: MathToolSpec.reqNum(v, 'v1', 'First coordinate'),
        v2: MathToolSpec.reqNum(v, 'v2', 'Second coordinate'),
        v3: MathToolSpec.reqNum(v, 'v3', 'Third coordinate'),
      );
      final labels = res['labels'] as List<String>;
      return MathToolOutput(
        primaryLabel: 'Converted Coordinates',
        primaryValue: res['primary'] as String,
        stats: [
          MathStatItem(labels[0], MathToolSpec.fmt(res['c1'] as double)),
          MathStatItem(labels[1], MathToolSpec.fmt(res['c2'] as double)),
          MathStatItem(labels[2], MathToolSpec.fmt(res['c3'] as double)),
        ],
      );
    },
  ),
];
