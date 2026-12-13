import 'dart:math' as math;

/// Pure-Dart Number Theory & Discrete Mathematics extended engine.
/// Uses BigInt for fast-growing combinatorics, partitions, and binomial terms.
class NumberTheoryDiscreteEngine {
  NumberTheoryDiscreteEngine._();

  /// Divisors list, τ(n), σ(n), aliquot sum s(n), and Perfect/Abundant/Deficient check.
  static Map<String, dynamic> analyzeDivisors(int n) {
    if (n <= 0 || n > 1000000000) {
      throw ArgumentError(
        'Enter a positive integer n between 1 and 1,000,000,000',
      );
    }
    final small = <int>[];
    final large = <int>[];
    final limit = math.sqrt(n).floor();
    for (int d = 1; d <= limit; d++) {
      if (n % d == 0) {
        small.add(d);
        if (d != n ~/ d) large.add(n ~/ d);
      }
    }
    final divisors = [...small, ...large.reversed];
    final sigma = divisors.fold<int>(0, (a, b) => a + b);
    final aliquot = sigma - n;
    final classification = n == 1
        ? 'Unit'
        : (aliquot == n
              ? 'Perfect Number'
              : (aliquot > n ? 'Abundant Number' : 'Deficient Number'));

    return {
      'divisors': divisors,
      'tau': divisors.length,
      'sigma': sigma,
      'aliquotSum': aliquot,
      'classification': classification,
    };
  }

  /// Prime sieve in [start, end] and Prime Counting Theorem π(end) vs end/ln(end).
  static Map<String, dynamic> primeSieveRange(int start, int end) {
    if (start < 0 || end < start) {
      throw ArgumentError('Bounds must satisfy 0 ≤ start ≤ end');
    }
    if (end > 2000000) {
      throw ArgumentError('Upper bound cannot exceed 2,000,000');
    }

    final isPrime = List<bool>.filled(end + 1, true);
    if (end >= 0) isPrime[0] = false;
    if (end >= 1) isPrime[1] = false;
    for (int p = 2; p * p <= end; p++) {
      if (isPrime[p]) {
        for (int m = p * p; m <= end; m += p) {
          isPrime[m] = false;
        }
      }
    }

    final primesInRange = <int>[];
    int piUpToEnd = 0;
    for (int i = 2; i <= end; i++) {
      if (isPrime[i]) {
        piUpToEnd++;
        if (i >= start) primesInRange.add(i);
      }
    }

    int twinPairs = 0;
    for (int i = 0; i + 1 < primesInRange.length; i++) {
      if (primesInRange[i + 1] - primesInRange[i] == 2) twinPairs++;
    }

    final pntEstimate = end >= 2 ? end / math.log(end) : 0.0;

    return {
      'primes': primesInRange,
      'rangeCount': primesInRange.length,
      'piEnd': piUpToEnd,
      'twinPairsCount': twinPairs,
      'pntEstimate': pntEstimate,
      'preview':
          primesInRange.take(25).join(', ') +
          (primesInRange.length > 25 ? ', ...' : ''),
    };
  }

  /// Generates Lucas, Tribonacci, or Pell sequence terms using BigInt.
  static Map<String, dynamic> specialSequence(String kind, int n) {
    if (n < 0 || n > 150) {
      throw ArgumentError('Term index n must be between 0 and 150');
    }

    final terms = <BigInt>[];
    if (kind == 'lucas') {
      for (int i = 0; i <= n; i++) {
        if (i == 0) {
          terms.add(BigInt.from(2));
        } else if (i == 1) {
          terms.add(BigInt.one);
        } else {
          terms.add(terms[i - 1] + terms[i - 2]);
        }
      }
    } else if (kind == 'tribonacci') {
      for (int i = 0; i <= n; i++) {
        if (i == 0 || i == 1) {
          terms.add(BigInt.zero);
        } else if (i == 2) {
          terms.add(BigInt.one);
        } else {
          terms.add(terms[i - 1] + terms[i - 2] + terms[i - 3]);
        }
      }
    } else if (kind == 'pell') {
      for (int i = 0; i <= n; i++) {
        if (i == 0) {
          terms.add(BigInt.zero);
        } else if (i == 1) {
          terms.add(BigInt.one);
        } else {
          terms.add(BigInt.two * terms[i - 1] + terms[i - 2]);
        }
      }
    } else {
      throw ArgumentError('Unsupported sequence kind: $kind');
    }

    final nthTerm = terms[n];
    final sum = terms.fold<BigInt>(BigInt.zero, (a, b) => a + b);
    double? ratio;
    if (n >= 1 && terms[n - 1] > BigInt.zero && terms[n] < BigInt.from(1e15)) {
      ratio = terms[n].toDouble() / terms[n - 1].toDouble();
    }

    return {
      'nthTerm': nthTerm.toString(),
      'partialSum': sum.toString(),
      'ratio': ratio,
      'preview':
          terms.take(14).map((e) => e.toString()).join(', ') +
          (terms.length > 14 ? ', ...' : ''),
    };
  }

  /// Continued fraction expansion [a0; a1, ...] and convergents hk/kk.
  static Map<String, dynamic> continuedFraction(double x, {int maxTerms = 10}) {
    if (x.isNaN || x.isInfinite) {
      throw ArgumentError('Input must be a finite real number');
    }
    if (maxTerms < 1 || maxTerms > 20) {
      throw ArgumentError('Max terms must be between 1 and 20');
    }

    final coeffs = <int>[];
    double rem = x;
    for (int i = 0; i < maxTerms; i++) {
      final rounded = rem.round();
      if ((rem - rounded).abs() < 1e-8) {
        coeffs.add(rounded);
        break;
      }
      final a = rem.floor();
      coeffs.add(a);
      final frac = rem - a;
      if (frac.abs() < 1e-10) break;
      rem = 1.0 / frac;
      if (rem.abs() > 1e10) break;
    }

    // Convergents h_k / k_k
    final convergents = <String>[];
    int hPrev2 = 0, hPrev1 = 1;
    int kPrev2 = 1, kPrev1 = 0;
    double bestApprox = coeffs.first.toDouble();
    for (final a in coeffs) {
      final h = a * hPrev1 + hPrev2;
      final k = a * kPrev1 + kPrev2;
      convergents.add(k == 1 ? '$h' : '$h/$k');
      bestApprox = h / k;
      hPrev2 = hPrev1;
      hPrev1 = h;
      kPrev2 = kPrev1;
      kPrev1 = k;
    }

    final notation = coeffs.length == 1
        ? '[${coeffs[0]}]'
        : '[${coeffs[0]}; ${coeffs.sublist(1).join(', ')}]';

    return {
      'coefficients': coeffs,
      'notation': notation,
      'convergents': convergents,
      'bestConvergent': convergents.last,
      'approximationError': (x - bestApprox).abs(),
    };
  }

  /// BigInt Catalan Cn, Stirling 2nd kind S(n,k), Bell Bn, and Derangements !n.
  static Map<String, dynamic> combinatorialNumbers(int n, int k) {
    if (n < 0 || n > 80) {
      throw ArgumentError('n must be between 0 and 80');
    }
    if (k < 0 || k > n) {
      throw ArgumentError('k must satisfy 0 ≤ k ≤ n');
    }

    // Catalan C_n = (2n)! / ((n+1)! n!)
    BigInt binom(int nn, int kk) {
      if (kk == 0 || kk == nn) return BigInt.one;
      int r = math.min(kk, nn - kk);
      BigInt res = BigInt.one;
      for (int i = 1; i <= r; i++) {
        res = (res * BigInt.from(nn - i + 1)) ~/ BigInt.from(i);
      }
      return res;
    }

    final catalan = binom(2 * n, n) ~/ BigInt.from(n + 1);

    // Stirling table S(i, j) up to n
    final s = List.generate(n + 1, (_) => List.filled(n + 1, BigInt.zero));
    s[0][0] = BigInt.one;
    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= i; j++) {
        s[i][j] = BigInt.from(j) * s[i - 1][j] + s[i - 1][j - 1];
      }
    }
    final stirlingNK = s[n][k];
    final bellN = s[n].fold<BigInt>(BigInt.zero, (a, b) => a + b);

    // Derangements !n
    final der = List<BigInt>.filled(n + 1, BigInt.zero);
    der[0] = BigInt.one;
    if (n >= 1) der[1] = BigInt.zero;
    for (int i = 2; i <= n; i++) {
      der[i] = BigInt.from(i - 1) * (der[i - 1] + der[i - 2]);
    }

    return {
      'catalan': catalan.toString(),
      'stirling2': stirlingNK.toString(),
      'bell': bellN.toString(),
      'derangements': der[n].toString(),
    };
  }

  /// Unrestricted integer partitions p(n) and distinct-parts partitions q(n) via DP.
  static Map<String, dynamic> integerPartitionCount(int n) {
    if (n < 0 || n > 400) {
      throw ArgumentError('n must be between 0 and 400');
    }

    final p = List<BigInt>.filled(n + 1, BigInt.zero);
    p[0] = BigInt.one;
    for (int part = 1; part <= n; part++) {
      for (int sum = part; sum <= n; sum++) {
        p[sum] += p[sum - part];
      }
    }

    final q = List<BigInt>.filled(n + 1, BigInt.zero);
    q[0] = BigInt.one;
    for (int part = 1; part <= n; part++) {
      for (int sum = n; sum >= part; sum--) {
        q[sum] += q[sum - part];
      }
    }

    return {
      'n': n,
      'partitionsP': p[n].toString(),
      'distinctPartitionsQ': q[n].toString(),
    };
  }

  /// Set Theory operations on arbitrary comma-separated element lists.
  static Map<String, dynamic> setOperations(String rawA, String rawB) {
    final setA = rawA
        .split(RegExp(r'[,\s]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    final setB = rawB
        .split(RegExp(r'[,\s]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    final union = {...setA, ...setB}.toList()..sort();
    final intersection = setA.intersection(setB).toList()..sort();
    final diffAB = setA.difference(setB).toList()..sort();
    final diffBA = setB.difference(setA).toList()..sort();
    final symDiff = union.where((e) => !intersection.contains(e)).toList();

    final jaccard = union.isEmpty ? 1.0 : intersection.length / union.length;

    return {
      'union': _fmtSet(union),
      'intersection': _fmtSet(intersection),
      'diffAB': _fmtSet(diffAB),
      'diffBA': _fmtSet(diffBA),
      'symmetricDiff': _fmtSet(symDiff),
      'jaccard': jaccard,
      'cardA': setA.length,
      'cardB': setB.length,
      'cardUnion': union.length,
      'cardIntersection': intersection.length,
    };
  }

  static List<int> _extendedGcd(int a, int b) {
    if (b == 0) return [a, 1, 0];
    final res = _extendedGcd(b, a % b);
    return [res[0], res[2], res[1] - (a ~/ b) * res[2]];
  }

  /// Solves linear congruence ax ≡ b (mod m).
  static Map<String, dynamic> solveLinearCongruence(int a, int b, int m) {
    if (m <= 0) throw ArgumentError('Modulus m must be a positive integer');
    final aMod = ((a % m) + m) % m;
    final bMod = ((b % m) + m) % m;
    final egcd = _extendedGcd(aMod, m);
    final g = egcd[0];

    if (bMod % g != 0) {
      return {
        'hasSolution': false,
        'gcd': g,
        'solutionCount': 0,
        'solutionString': 'No solution (gcd($a, $m) = $g does not divide $b)',
      };
    }

    final mRed = m ~/ g;
    final x0 = (((egcd[1] * (bMod ~/ g)) % mRed) + mRed) % mRed;
    final allSolutions = <int>[];
    for (int k = 0; k < math.min(g, 16); k++) {
      allSolutions.add(x0 + k * mRed);
    }

    return {
      'hasSolution': true,
      'gcd': g,
      'solutionCount': g,
      'smallestSolution': x0,
      'reducedModulus': mRed,
      'solutionsPreview': allSolutions.join(', ') + (g > 16 ? ', ...' : ''),
      'solutionString': 'x ≡ $x0 (mod $mRed)',
    };
  }

  /// Computes Jacobi symbol (a/n) and Legendre quadratic residue test when n is prime.
  static Map<String, dynamic> jacobiLegendreSymbol(int a, int n) {
    if (n < 3 || n.isEven) {
      throw ArgumentError('Denominator n must be an odd integer ≥ 3');
    }
    int num = ((a % n) + n) % n;
    int den = n;
    int t = 1;
    while (num != 0) {
      while (num.isEven) {
        num ~/= 2;
        final r = den % 8;
        if (r == 3 || r == 5) t = -t;
      }
      final tmp = num;
      num = den;
      den = tmp;
      if (num % 4 == 3 && den % 4 == 3) t = -t;
      num %= den;
    }
    final symbol = den == 1 ? t : 0;
    final isOddPrime = _isPrimeSmall(n);
    final isQR = isOddPrime ? symbol == 1 : null;

    return {
      'symbol': symbol,
      'isPrimeModulus': isOddPrime,
      'isQuadraticResidue': isQR,
      'interpretation': symbol == 0
          ? 'Divisible by factor (symbol = 0)'
          : (symbol == 1
                ? (isOddPrime
                      ? 'Quadratic Residue mod $n'
                      : 'Jacobi +1 (congruence may/may not hold)')
                : 'Quadratic Non-Residue mod $n'),
    };
  }

  static bool _isPrimeSmall(int n) {
    if (n <= 1) return false;
    if (n <= 3) return true;
    if (n % 2 == 0 || n % 3 == 0) return false;
    for (int i = 5; i * i <= n; i += 6) {
      if (n % i == 0 || n % (i + 2) == 0) return false;
    }
    return true;
  }

  /// Pascal's triangle row n and binomial expansion (ax + by)^n using BigInt combinations.
  static Map<String, dynamic> pascalAndBinomialExpansion({
    required double a,
    required double b,
    required int n,
  }) {
    if (n < 0 || n > 15) {
      throw ArgumentError(
        'Exponent n must be between 0 and 15 for full expansion',
      );
    }

    final row = <BigInt>[];
    BigInt c = BigInt.one;
    for (int k = 0; k <= n; k++) {
      row.add(c);
      c = (c * BigInt.from(n - k)) ~/ BigInt.from(k + 1);
    }

    final rowSum = BigInt.one << n;
    final terms = <String>[];
    for (int k = 0; k <= n; k++) {
      final pX = n - k;
      final pY = k;
      final coeffVal = row[k].toDouble() * math.pow(a, pX) * math.pow(b, pY);
      if (coeffVal.abs() < 1e-12) continue;

      final coeffStr = (coeffVal - coeffVal.roundToDouble()).abs() < 1e-9
          ? coeffVal.round().toString()
          : coeffVal
                .toStringAsFixed(3)
                .replaceAll(RegExp(r'0+$'), '')
                .replaceAll(RegExp(r'\.$'), '');
      final xPart = pX == 0 ? '' : (pX == 1 ? 'x' : 'x^$pX');
      final yPart = pY == 0 ? '' : (pY == 1 ? 'y' : 'y^$pY');
      terms.add('$coeffStr$xPart$yPart');
    }

    return {
      'pascalRow': row.map((e) => e.toString()).join('  '),
      'rowSum': rowSum.toString(),
      'expansion': terms.isEmpty ? '0' : terms.join(' + '),
      'termsCount': n + 1,
    };
  }

  static String _fmtSet(List<String> items) => '{${items.join(', ')}}';
}
