import 'package:flutter_test/flutter_test.dart';
import 'package:kreatecalc/features/calculator/domain/math_engine.dart';
import 'package:kreatecalc/features/calculator/domain/smart_formatter.dart';
import 'package:kreatecalc/features/tools/math/domain/math_utilities_engine.dart';
import 'package:kreatecalc/features/tools/financial/domain/financial_engine.dart';
import 'package:kreatecalc/features/tools/chemistry/domain/chemistry_engine.dart';
import 'package:kreatecalc/features/tools/math/domain/linear_algebra_engine.dart';
import 'package:kreatecalc/features/tools/finance/domain/finance_engine.dart';

void main() {
  group('Codebase Flaw Fixes & Domain Invariant Tests', () {
    test('Fix 1: Tangent asymptote throws ArgumentError at 90°, 270°, and -90° in DEG and 100 in GRAD', () {
      expect(
        () =>
            CalculatorEngine.calculate('tan(90)', angleMode: AngleMode.degrees),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => CalculatorEngine.calculate(
          'tan(270)',
          angleMode: AngleMode.degrees,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => CalculatorEngine.calculate(
          'tan(-90)',
          angleMode: AngleMode.degrees,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => CalculatorEngine.calculate(
          'tan(100)',
          angleMode: AngleMode.gradians,
        ),
        throwsA(isA<ArgumentError>()),
      );
      // Valid tangent still works
      expect(
        double.parse(
          CalculatorEngine.calculate('tan(45)', angleMode: AngleMode.degrees),
        ),
        closeTo(1.0, 1e-10),
      );
    });

    test('Fix 2: Zero base with negative exponent throws division by zero', () {
      expect(
        () => CalculatorEngine.calculate('0^-1'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => CalculatorEngine.calculate('0^-5'),
        throwsA(isA<ArgumentError>()),
      );
      // 0^0 is 1
      expect(CalculatorEngine.calculate('0^0'), '1');
      // 0^2 is 0
      expect(CalculatorEngine.calculate('0^2'), '0');
    });

    test('Fix 3: Small numbers format accurately in scientific notation instead of rounding to 0', () {
      final res = CalculatorEngine.calculate('1/1000000000000'); // 1e-12
      expect(res, '1e-12');

      final smartFormatted = SmartFormatter.format(1e-12);
      expect(smartFormatted, '1e-12');
    });

    test('Fix 4: Negative fractions simplify and format with proper signs and mixed numbers', () {
      final res1 = MathUtilitiesEngine.simplifyFraction(-1, 3);
      expect(res1.numerator, -1);
      expect(res1.denominator, 3);
      expect(res1.wholeNumber, 0);
      expect(res1.mixedFraction, '-1/3');
      expect(res1.decimal, closeTo(-0.3333333333, 1e-6));

      final res2 = MathUtilitiesEngine.simplifyFraction(-7, 3);
      expect(res2.wholeNumber, -2);
      expect(res2.numerator, 1);
      expect(res2.denominator, 3);
      expect(res2.mixedFraction, '-2 1/3');
      expect(res2.decimal, closeTo(-2.3333333333, 1e-6));

      final res3 = MathUtilitiesEngine.simplifyFraction(7, -3);
      expect(res3.wholeNumber, -2);
      expect(res3.mixedFraction, '-2 1/3');

      final res4 = MathUtilitiesEngine.simplifyFraction(-6, 2);
      expect(res4.wholeNumber, -3);
      expect(res4.mixedFraction, '-3');
      expect(res4.numerator, 0);
    });

    test('Fix 5: Compound interest with monthly contributions at 0% annual rate calculates positive principal and 0 interest', () {
      final res = FinancialEngine.calculateCompoundInterest(
        principal: 1000,
        annualRate: 0,
        years: 1,
        monthlyContribution: 100,
        compoundsPerYear: 12,
      );

      expect(res.finalAmount, 2200.0);
      expect(res.totalPrincipal, 2200.0);
      expect(res.totalInterest, 0.0);
    });

    test('Fix 6: Chemical formula parser handles unicode subscripts and catches malformed brackets', () {
      final water = ChemistryEngine.calculateMolarMass('H₂O');
      expect(water.elements.firstWhere((e) => e.symbol == 'H').count, 2);
      expect(water.elements.firstWhere((e) => e.symbol == 'O').count, 1);
      expect(water.totalMolarMass, closeTo(18.015, 0.01));

      final calciumHydroxide = ChemistryEngine.calculateMolarMass('Ca(OH)₂');
      expect(
        calciumHydroxide.elements.firstWhere((e) => e.symbol == 'Ca').count,
        1,
      );
      expect(
        calciumHydroxide.elements.firstWhere((e) => e.symbol == 'O').count,
        2,
      );
      expect(
        calciumHydroxide.elements.firstWhere((e) => e.symbol == 'H').count,
        2,
      );

      // Malformed parentheses throw ArgumentError
      expect(
        () => ChemistryEngine.calculateMolarMass('Ca(OH'),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => ChemistryEngine.calculateMolarMass('H2O)'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Fix 7: Vector projection validates vector dimensions', () {
      final invalid = LinearAlgebraEngine.vectorProjection(
        u: [1.0, 2.0],
        v: [1.0, 2.0, 3.0],
      );
      expect(invalid['error'], isNotNull);

      final valid = LinearAlgebraEngine.vectorProjection(
        u: [1.0, 0.0, 0.0],
        v: [2.0, 3.0, 0.0],
      );
      expect(valid['error'], isNull);
      expect(valid['scalarProjection'], closeTo(2.0, 1e-10));
    });

    test(
      'Fix 8: Reverse percentage at -100% does not divide by zero or crash',
      () {
        final res = FinanceEngine.calculatePercentage(
          mode: 'reversePercent',
          val1: -100.0,
          val2: 50.0,
        );
        expect(res['result'].isNaN, isTrue);
      },
    );
  });
}
