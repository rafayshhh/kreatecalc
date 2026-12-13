import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:kreatecalc/features/calculator/domain/math_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/algebra_polynomial_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/calculus_numerical_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/geometry_extended_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/linear_algebra_extended_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/number_theory_discrete_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/trig_special_functions_engine.dart';

void main() {
  group('CalculatorEngine Symbolic Substitution Hardening', () {
    test('Variable substitution does not corrupt exp(x), sinh(x), cosh(x), tanh(x)', () {
      final v = CalculatorEngine.evaluateNumeric(
        'exp(x) + sinh(0)',
        variables: {'x': 1.0},
        angleMode: AngleMode.radians,
      );
      expect(v, closeTo(math.e, 1e-10));
      final hyp = CalculatorEngine.evaluateNumeric(
        'cosh(x)^2 - tanh(0)',
        variables: {'x': 0.5},
        angleMode: AngleMode.radians,
      );
      expect(
        hyp,
        closeTo(math.pow((math.exp(0.5) + math.exp(-0.5)) / 2, 2), 1e-10),
      );
    });
  });

  group('Group A: Linear Algebra Extended Engine', () {
    test('3x3 determinant, trace, rank, and inverse round-trip', () {
      final m = LinearAlgebraExtendedEngine.parseMatrix3x3(
        '1, 2, 3; 0, 1, 4; 5, 6, 0',
      );
      final metrics = LinearAlgebraExtendedEngine.matrix3x3Metrics(m);
      expect(metrics['determinant'], closeTo(1.0, 1e-10));
      expect(metrics['trace'], closeTo(2.0, 1e-10));
      expect(metrics['rank'], 3);
      expect(metrics['isInvertible'], isTrue);

      final invRes = LinearAlgebraExtendedEngine.matrix3x3Inverse(m);
      final inv = invRes['inverse'] as List<List<double>>;
      // Inverse of [[1,2,3],[0,1,4],[5,6,0]] is [[-24,18,5],[20,-15,-4],[-5,4,1]]
      expect(inv[0][0], closeTo(-24.0, 1e-9));
      expect(inv[0][1], closeTo(18.0, 1e-9));
      expect(inv[2][2], closeTo(1.0, 1e-9));

      final singular = LinearAlgebraExtendedEngine.parseMatrix3x3(
        '1, 2, 3; 4, 5, 6; 7, 8, 9',
      );
      expect(LinearAlgebraExtendedEngine.matrix3x3Metrics(singular)['rank'], 2);
      expect(
        () => LinearAlgebraExtendedEngine.matrix3x3Inverse(singular),
        throwsArgumentError,
      );
    });

    test('2x2 matrix arithmetic, polar 2D, scalar triple, LU, SVD', () {
      final arith = LinearAlgebraExtendedEngine.matrix2x2Arithmetic(
        a00: 1,
        a01: 2,
        a10: 3,
        a11: 4,
        b00: 2,
        b01: 0,
        b10: 1,
        b11: 2,
      );
      final ab = arith['productAB'] as List<List<double>>;
      expect(ab[0], [4.0, 4.0]);
      expect(ab[1], [10.0, 8.0]);

      final polar = LinearAlgebraExtendedEngine.vector2DPolar(
        mode: 'toPolar',
        first: 3,
        second: 4,
      );
      expect(polar['magnitude'], closeTo(5.0, 1e-10));
      expect(polar['angleDeg'], closeTo(53.130102, 1e-4));

      final triple = LinearAlgebraExtendedEngine.scalarTripleProduct(
        [1, 0, 0],
        [0, 1, 0],
        [0, 0, 1],
      );
      expect(triple['parallelepipedVolume'], closeTo(1.0, 1e-10));
      expect(triple['isCoplanar'], isFalse);

      final lu = LinearAlgebraExtendedEngine.luDecomposition2x2(4, 3, 6, 3);
      expect(lu['determinant'], closeTo(-6.0, 1e-10));

      final svd = LinearAlgebraExtendedEngine.svdAndCondition2x2(3, 0, 0, 1);
      expect(svd['sigma1'], closeTo(3.0, 1e-10));
      expect(svd['sigma2'], closeTo(1.0, 1e-10));
      expect(svd['conditionNumber'], closeTo(3.0, 1e-10));
    });
  });

  group('Group B: Algebra & Polynomial Engine', () {
    test('Cubic, Biquadratic, Synthetic Division, Complete Square', () {
      final cubic = AlgebraPolynomialEngine.solveCubic(1, -6, 11, -6);
      final realRoots = cubic['realRoots'] as List<double>;
      expect(realRoots.length, 3);
      expect(realRoots[0], closeTo(1.0, 1e-8));
      expect(realRoots[1], closeTo(2.0, 1e-8));
      expect(realRoots[2], closeTo(3.0, 1e-8));

      final biq = AlgebraPolynomialEngine.solveBiquadratic(1, -5, 4);
      expect((biq['roots'] as List<String>).length, 4);

      final syn = AlgebraPolynomialEngine.syntheticDivision([1, -3, 2], 2);
      expect(syn['remainder'], closeTo(0.0, 1e-10));
      expect(syn['isFactor'], isTrue);

      final sq = AlgebraPolynomialEngine.completeTheSquare(2, -8, 11);
      expect(sq['h'], closeTo(2.0, 1e-10));
      expect(sq['k'], closeTo(3.0, 1e-10));
    });

    test('Partial Fractions, Abs Inequality, Exp/Log, De Moivre', () {
      final pf = AlgebraPolynomialEngine.partialFractionsLinear(5, -1, 1, -2);
      expect(pf['A'], closeTo(4.0 / 3.0, 1e-9));
      expect(pf['B'], closeTo(11.0 / 3.0, 1e-9));

      final absSol = AlgebraPolynomialEngine.solveAbsoluteValue(
        a: 2,
        b: -4,
        c: 6,
        op: '<=',
      );
      expect(absSol['bounds'], [-1.0, 5.0]);

      final expSol = AlgebraPolynomialEngine.solveExpLog(
        mode: 'exponential',
        a: 5,
        b: 2,
        c: 40,
        kOrD: 1,
      );
      expect(expSol['x'], closeTo(3.0, 1e-10));

      final dm = AlgebraPolynomialEngine.deMoivrePowersAndRoots(
        real: 1,
        imag: 1,
        powerN: 4,
        rootM: 3,
      );
      // (1 + i)^4 = -4
      expect(dm['powerReal'], closeTo(-4.0, 1e-9));
      expect(dm['powerImag'], closeTo(0.0, 1e-9));
      expect((dm['rootsList'] as List<String>).length, 3);
    });
  });

  group('Group C: Geometry Extended Engine', () {
    test('Quadrilaterals, Frustum, Ellipsoid, Platonic, Cap, Triangles', () {
      final trap = GeometryExtendedEngine.quadrilateralMetrics(
        type: 'trapezoid',
        a: 10,
        b: 6,
        thirdParam: 4,
      );
      expect(trap['area'], closeTo(32.0, 1e-10));

      final frust = GeometryExtendedEngine.coneFrustum(3, 0, 4);
      expect(frust['volume'], closeTo(12.0 * math.pi, 1e-9));

      final ell = GeometryExtendedEngine.ellipsoid(3, 4, 5);
      expect(ell['volume'], closeTo(80.0 * math.pi, 1e-9));

      final dod = GeometryExtendedEngine.platonicSolid('dodecahedron', 1);
      expect(dod['faces'], 12);
      expect(dod['edges'], 30);
      expect(dod['vertices'], 20);

      final cap = GeometryExtendedEngine.sphericalCap(5, 5); // Hemisphere
      expect(cap['sphereFractionPercent'], closeTo(50.0, 1e-9));

      final sas = GeometryExtendedEngine.solveObliqueTriangle(
        mode: 'SAS',
        v1: 3,
        v2: 90,
        v3: 4,
      );
      expect(sas['c'], closeTo(5.0, 1e-10));
      expect(sas['area'], closeTo(6.0, 1e-10));
    });

    test('3D Point-Plane, Shoelace, Line Intersection, Spherical Coords', () {
      final dist = GeometryExtendedEngine.distance3DAndPlane(
        x1: 0,
        y1: 0,
        z1: 5,
        x2: 3,
        y2: 4,
        z2: 5,
        planeA: 0,
        planeB: 0,
        planeC: 1,
        planeD: -2,
      );
      expect(dist['pointDistance'], closeTo(5.0, 1e-10));
      expect(dist['pointToPlaneDistance'], closeTo(3.0, 1e-10));

      final poly = GeometryExtendedEngine.shoelacePolygon('0,0; 4,0; 4,3; 0,3');
      expect(poly['area'], closeTo(12.0, 1e-10));
      expect(poly['centroidX'], closeTo(2.0, 1e-10));
      expect(poly['centroidY'], closeTo(1.5, 1e-10));

      final line = GeometryExtendedEngine.lineIntersection2D(1, 0, 3, 0, 1, 4);
      expect(line['x'], closeTo(3.0, 1e-10));
      expect(line['y'], closeTo(4.0, 1e-10));
      expect(line['angleDeg'], closeTo(90.0, 1e-6));

      final sph = GeometryExtendedEngine.convertCoordinates(
        mode: 'cartesianToSpherical',
        v1: 0,
        v2: 0,
        v3: 5,
      );
      expect(sph['c1'], closeTo(5.0, 1e-10));
      expect(sph['c3'], closeTo(0.0, 1e-10));
    });
  });

  group('Group D: Number Theory & Discrete Math Engine', () {
    test('Divisors, Sieve, Sequences, Continued Fraction, Combinatorics, Partitions', () {
      final div = NumberTheoryDiscreteEngine.analyzeDivisors(28);
      expect(div['classification'], 'Perfect Number');
      expect(div['aliquotSum'], 28);

      final sieve = NumberTheoryDiscreteEngine.primeSieveRange(1, 100);
      expect(sieve['rangeCount'], 25);

      final lucas = NumberTheoryDiscreteEngine.specialSequence('lucas', 6);
      expect(lucas['nthTerm'], '18');

      final cf = NumberTheoryDiscreteEngine.continuedFraction(
        3.245,
        maxTerms: 8,
      );
      expect(cf['notation'], '[3; 4, 12, 4]');

      final comb = NumberTheoryDiscreteEngine.combinatorialNumbers(5, 2);
      expect(comb['catalan'], '42');
      expect(comb['bell'], '52');
      expect(comb['derangements'], '44');

      final part = NumberTheoryDiscreteEngine.integerPartitionCount(5);
      expect(part['partitionsP'], '7');
      expect(part['distinctPartitionsQ'], '3');
    });

    test('Sets, Linear Congruence, Jacobi Symbol, Binomial Expansion', () {
      final sets = NumberTheoryDiscreteEngine.setOperations(
        '1, 2, 3',
        '2, 3, 4',
      );
      expect(sets['intersection'], '{2, 3}');
      expect(sets['cardUnion'], 4);
      expect(sets['jaccard'], closeTo(0.5, 1e-10));

      final cong = NumberTheoryDiscreteEngine.solveLinearCongruence(6, 9, 15);
      expect(cong['hasSolution'], isTrue);
      expect(cong['smallestSolution'], 4);
      expect(cong['solutionCount'], 3);

      final jac = NumberTheoryDiscreteEngine.jacobiLegendreSymbol(3, 13);
      expect(jac['symbol'], 1); // 4^2 = 16 ≡ 3 (mod 13)

      final bin = NumberTheoryDiscreteEngine.pascalAndBinomialExpansion(
        a: 1,
        b: 1,
        n: 4,
      );
      expect(bin['pascalRow'], '1  4  6  4  1');
      expect(bin['rowSum'], '16');
    });
  });

  group('Group E: Trigonometry & Special Functions Engine', () {
    test(
      'Hyperbolic, DMS, Reciprocal Trig, Unit Circle, Phasor, Erf, Means',
      () {
        final hyp = TrigSpecialFunctionsEngine.evaluateHyperbolic(0);
        expect(hyp['cosh'], closeTo(1.0, 1e-10));
        expect(hyp['identityCheck'], closeTo(1.0, 1e-10));

        final dms = TrigSpecialFunctionsEngine.convertAngle(
          mode: 'dmsToAll',
          value1: 45,
          minutes: 30,
          seconds: 0,
        );
        expect(dms['decimalDegrees'], closeTo(45.5, 1e-10));

        final recip = TrigSpecialFunctionsEngine.reciprocalAndInverseTrig(
          60,
          AngleMode.degrees,
        );
        expect(recip['sec'], closeTo(2.0, 1e-10));

        final uc = TrigSpecialFunctionsEngine.analyzeUnitCircle(405);
        expect(uc['coterminalDeg'], closeTo(45.0, 1e-10));
        expect(uc['referenceAngleDeg'], closeTo(45.0, 1e-10));

        final phasor = TrigSpecialFunctionsEngine.addSinusoidsPhasor(
          amp1: 3,
          phase1Deg: 0,
          amp2: 4,
          phase2Deg: 90,
        );
        expect(phasor['resultantAmplitude'], closeTo(5.0, 1e-10));

        final erf = TrigSpecialFunctionsEngine.errorFunctionAnalysis(
          1.0,
          inverseTargetY: 0.84270079,
        );
        expect(erf['erf'], closeTo(0.84270079, 1e-5));
        expect(erf['invErf'], closeTo(1.0, 1e-4));

        final means = TrigSpecialFunctionsEngine.pythagoreanMeans([2, 8]);
        expect(means['arithmeticMean'], closeTo(5.0, 1e-10));
        expect(means['geometricMean'], closeTo(4.0, 1e-10));
        expect(means['harmonicMean'], closeTo(3.2, 1e-10));
      },
    );
  });

  group('Group F: Calculus & Numerical Analysis Engine', () {
    test('Arc length, Partial derivatives, Integration, ODE RK4, Lagrange, Series, Weighted Mean', () {
      // Straight line f(x) = 3x from x=0 to x=4 -> length = sqrt(4^2 + 12^2) = sqrt(160)
      final arc = CalculusNumericalEngine.curveArcLength(
        exprX: '3*x',
        a: 0,
        b: 4,
      );
      expect(arc['arcLength'], closeTo(math.sqrt(160), 1e-5));

      final pd = CalculusNumericalEngine.partialDerivatives(
        exprXY: 'x^2 * y + 2*y',
        x: 3,
        y: 4,
      );
      // df/dx = 2xy = 24, df/dy = x^2 + 2 = 11
      expect(pd['dfDx'], closeTo(24.0, 1e-5));
      expect(pd['dfDy'], closeTo(11.0, 1e-5));

      final intCmp = CalculusNumericalEngine.compareNumericalIntegration(
        exprX: 'x^2',
        a: 0,
        b: 3,
        intervals: 20,
      );
      expect(intCmp['simpson'], closeTo(9.0, 1e-6));

      // y' = y, y(0) = 1 -> y(1) = e
      final ode = CalculusNumericalEngine.solveFirstOrderOde(
        exprXY: 'y',
        x0: 0,
        y0: 1,
        xEnd: 1,
        steps: 50,
      );
      expect(ode['rk4Final'], closeTo(math.e, 1e-6));

      // y = x^2 + 1 at x=1.5 -> 3.25
      final lag = CalculusNumericalEngine.lagrangeInterpolation(
        rawPoints: '0, 1; 1, 2; 2, 5; 3, 10',
        targetX: 1.5,
      );
      expect(lag['interpolatedY'], closeTo(3.25, 1e-10));

      final geo = CalculusNumericalEngine.seriesConvergence(
        type: 'geometric',
        scaleA: 1,
        param: 0.5,
        nTerms: 30,
      );
      expect(geo['converges'], isTrue);
      expect(geo['partialSum'], closeTo(2.0, 1e-7));

      final wm = CalculusNumericalEngine.weightedMean(
        rawValues: '80, 100',
        rawWeights: '1, 3',
      );
      expect(wm['weightedMean'], closeTo(95.0, 1e-10));
    });
  });
}
