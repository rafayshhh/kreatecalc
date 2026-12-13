import 'package:flutter/material.dart';

import '../../../../domain/tool_definition.dart';
import '../../../domain/number_theory_discrete_engine.dart';
import '../math_tool_spec.dart';

/// Group D: 10 Number Theory & Discrete Mathematics Tools (#27 - #36).
final List<MathToolSpec> numberTheorySpecs = [
  // 27. Divisors, Sigma(n) & Perfect Classifier
  MathToolSpec(
    id: 'divisors_perfect_numbers',
    title: 'Divisors, σ(n) & Perfect Classifier',
    description: 'Lists all integer divisors, count τ(n), sum σ(n), aliquot sum s(n), and classifies Perfect/Abundant/Deficient numbers.',
    icon: Icons.tag_rounded,
    subcategory: ToolSubcategory.numberTheory,
    keywords: [
      'divisors',
      'perfect number',
      'aliquot',
      'abundant',
      'deficient',
      'sigma',
      'tau',
    ],
    formula: 'τ(n) = Σ 1,  σ(n) = Σ d | n,  s(n) = σ(n) - n',
    fields: [
      MathFieldSpec.integer(
        key: 'n',
        label: 'Positive Integer n',
        defaultValue: '28',
      ),
    ],
    presets: const [
      MathPreset('Perfect 28', {'n': '28'}),
      MathPreset('Abundant 12', {'n': '12'}),
      MathPreset('Perfect 496', {'n': '496'}),
    ],
    compute: (v) {
      final n = MathToolSpec.reqInt(v, 'n', 'Integer n');
      final res = NumberTheoryDiscreteEngine.analyzeDivisors(n);
      final divs = res['divisors'] as List<int>;
      final preview =
          divs.take(25).join(', ') + (divs.length > 25 ? ', ...' : '');
      return MathToolOutput(
        primaryLabel: 'Divisor Count τ($n)',
        primaryValue: '${res['tau']}',
        secondaryLabel: 'Classification',
        secondaryValue: res['classification'] as String,
        details: 'Divisors: [$preview]',
        stats: [
          MathStatItem(
            'Sum of Divisors σ(n)',
            '${res['sigma']}',
            highlighted: true,
          ),
          MathStatItem('Aliquot Sum s(n)', '${res['aliquotSum']}'),
        ],
      );
    },
  ),

  // 28. Prime Sieve [A, B] & Counting pi(x)
  MathToolSpec(
    id: 'fermat_miller_primality',
    title: 'Prime Sieve & Prime Counting π(x)',
    description: 'Runs Sieve of Eratosthenes over [A, B], counts twin primes, and compares π(B) to B/ln(B).',
    icon: Icons.filter_list_rounded,
    subcategory: ToolSubcategory.numberTheory,
    keywords: [
      'prime sieve',
      'eratosthenes',
      'prime counting',
      'twin primes',
      'number theory',
    ],
    formula: 'Prime Number Theorem: π(x) ~ x / ln(x)',
    fields: [
      MathFieldSpec.integer(
        key: 'start',
        label: 'Start Bound A',
        defaultValue: '1',
      ),
      MathFieldSpec.integer(
        key: 'end',
        label: 'End Bound B',
        defaultValue: '100',
      ),
    ],
    compute: (v) {
      final res = NumberTheoryDiscreteEngine.primeSieveRange(
        MathToolSpec.reqInt(v, 'start', 'Start A'),
        MathToolSpec.reqInt(v, 'end', 'End B'),
      );
      return MathToolOutput(
        primaryLabel: 'Primes in Range Count',
        primaryValue: '${res['rangeCount']}',
        secondaryLabel: 'π(B) Total Primes ≤ B',
        secondaryValue: '${res['piEnd']}',
        details: 'Primes: ${res['preview']}',
        stats: [
          MathStatItem('Twin Prime Pairs in Range', '${res['twinPairsCount']}'),
          MathStatItem(
            'PNT Estimate B / ln(B)',
            MathToolSpec.fmt(res['pntEstimate'] as double, decimals: 2),
          ),
        ],
      );
    },
  ),

  // 29. Lucas, Tribonacci & Pell Sequences
  MathToolSpec(
    id: 'lucas_tribonacci',
    title: 'Lucas, Tribonacci & Pell Sequences',
    description: 'Computes arbitrary-precision BigInt terms and partial sums for Lucas, Tribonacci, and Pell sequences.',
    icon: Icons.format_list_numbered_rounded,
    subcategory: ToolSubcategory.discreteMath,
    keywords: [
      'lucas',
      'tribonacci',
      'pell',
      'recurrence',
      'sequence',
      'metallic ratio',
    ],
    formula: 'Lucas: Lₙ = Lₙ₋₁ + Lₙ₋₂ | Pell: Pₙ = 2Pₙ₋₁ + Pₙ₋₂',
    fields: [
      MathFieldSpec.choice(
        key: 'kind',
        label: 'Sequence Family',
        defaultValue: 'lucas',
        choices: const [
          MathFieldChoice('lucas', 'Lucas (2,1,3...)'),
          MathFieldChoice('tribonacci', 'Tribonacci'),
          MathFieldChoice('pell', 'Pell (0,1,2,5...)'),
        ],
      ),
      MathFieldSpec.integer(
        key: 'n',
        label: 'Term Index n (0–150)',
        defaultValue: '10',
      ),
    ],
    compute: (v) {
      final kind = v['kind'] ?? 'lucas';
      final n = MathToolSpec.reqInt(v, 'n', 'Index n');
      final res = NumberTheoryDiscreteEngine.specialSequence(kind, n);
      final ratio = res['ratio'] as double?;
      return MathToolOutput(
        primaryLabel: 'Term a_$n',
        primaryValue: res['nthTerm'] as String,
        secondaryLabel: 'Partial Sum (0..$n)',
        secondaryValue: res['partialSum'] as String,
        details: 'Leading Terms: ${res['preview']}',
        stats: [
          if (ratio != null)
            MathStatItem(
              'Ratio a_$n / a_${n - 1}',
              MathToolSpec.fmt(ratio, decimals: 8),
            ),
        ],
      );
    },
  ),

  // 30. Continued Fraction & Convergents
  MathToolSpec(
    id: 'continued_fraction',
    title: 'Continued Fraction & Convergents',
    description: 'Expands real numbers into simple continued fraction [a₀; a₁, ...] and rational convergents hₖ/kₖ.',
    icon: Icons.linear_scale_rounded,
    subcategory: ToolSubcategory.numberTheory,
    keywords: [
      'continued fraction',
      'convergents',
      'rational approximation',
      'diophantine',
    ],
    formula: 'x = a₀ + 1 / (a₁ + 1 / (a₂ + ...))',
    fields: [
      MathFieldSpec.number(
        key: 'x',
        label: 'Real Value x',
        defaultValue: '3.141592653589793',
      ),
      MathFieldSpec.integer(
        key: 'terms',
        label: 'Max Terms (1–20)',
        defaultValue: '6',
      ),
    ],
    presets: const [
      MathPreset('π ≈ 3.14159...', {'x': '3.141592653589793', 'terms': '5'}),
      MathPreset('Golden Ratio φ', {'x': '1.618033988749895', 'terms': '8'}),
    ],
    compute: (v) {
      final x = MathToolSpec.reqNum(v, 'x', 'Real value x');
      final terms = MathToolSpec.reqInt(v, 'terms', 'Max terms');
      final res = NumberTheoryDiscreteEngine.continuedFraction(
        x,
        maxTerms: terms,
      );
      final convs = res['convergents'] as List<String>;
      return MathToolOutput(
        primaryLabel: 'Continued Fraction Notation',
        primaryValue: res['notation'] as String,
        secondaryLabel: 'Best Rational Convergent',
        secondaryValue: res['bestConvergent'] as String,
        details: 'Convergent Sequence: ${convs.join(' → ')}',
        stats: [
          MathStatItem(
            'Approximation Error',
            MathToolSpec.fmt(res['approximationError'] as double, decimals: 10),
          ),
        ],
      );
    },
  ),

  // 31. Catalan, Stirling, Bell & Derangements
  MathToolSpec(
    id: 'catalan_stirling_bell',
    title: 'Catalan, Stirling, Bell & Derangements',
    description: 'Computes exact BigInt Catalan Cₙ, Stirling S(n,k), Bell Bₙ, and subfactorial derangements !n.',
    icon: Icons.grid_view_rounded,
    subcategory: ToolSubcategory.discreteMath,
    keywords: [
      'catalan',
      'stirling',
      'bell number',
      'derangements',
      'subfactorial',
      'combinatorics',
    ],
    formula: 'Cₙ = C(2n,n)/(n+1)  |  Bₙ = Σ S(n,k)',
    fields: [
      MathFieldSpec.integer(
        key: 'n',
        label: 'Set Size n (0–80)',
        defaultValue: '6',
      ),
      MathFieldSpec.integer(
        key: 'k',
        label: 'Partition Blocks k (0 ≤ k ≤ n)',
        defaultValue: '3',
      ),
    ],
    compute: (v) {
      final n = MathToolSpec.reqInt(v, 'n', 'n');
      final k = MathToolSpec.reqInt(v, 'k', 'k');
      final res = NumberTheoryDiscreteEngine.combinatorialNumbers(n, k);
      return MathToolOutput(
        primaryLabel: 'Catalan Number C_$n',
        primaryValue: res['catalan'] as String,
        secondaryLabel: 'Bell Number B_$n',
        secondaryValue: res['bell'] as String,
        stats: [
          MathStatItem(
            'Stirling S($n, $k)',
            res['stirling2'] as String,
            highlighted: true,
          ),
          MathStatItem(
            'Derangements !$n',
            res['derangements'] as String,
            highlighted: true,
          ),
        ],
      );
    },
  ),

  // 32. Integer Partition Function p(n)
  MathToolSpec(
    id: 'integer_partition',
    title: 'Integer Partition Count p(n)',
    description: 'Computes exact BigInt partition count p(n) and distinct-part partitions q(n).',
    icon: Icons.segment_rounded,
    subcategory: ToolSubcategory.discreteMath,
    keywords: [
      'integer partition',
      'euler partition',
      'distinct parts',
      'combinatorics',
    ],
    formula: 'Σ p(n)xⁿ = Π (1 - xᵏ)⁻¹',
    fields: [
      MathFieldSpec.integer(
        key: 'n',
        label: 'Integer n (0–400)',
        defaultValue: '25',
      ),
    ],
    compute: (v) {
      final n = MathToolSpec.reqInt(v, 'n', 'n');
      final res = NumberTheoryDiscreteEngine.integerPartitionCount(n);
      return MathToolOutput(
        primaryLabel: 'Total Partitions p($n)',
        primaryValue: res['partitionsP'] as String,
        secondaryLabel: 'Distinct-Parts Partitions q($n)',
        secondaryValue: res['distinctPartitionsQ'] as String,
      );
    },
  ),

  // 33. Set Theory Operations
  MathToolSpec(
    id: 'pigeonhole_set_operations',
    title: 'Set Theory (Union, Intersection & Diff)',
    description: 'Computes A ∪ B, A ∩ B, A \\ B, B \\ A, symmetric difference A Δ B, and Jaccard similarity.',
    icon: Icons.join_inner_rounded,
    subcategory: ToolSubcategory.discreteMath,
    keywords: [
      'set theory',
      'union',
      'intersection',
      'symmetric difference',
      'jaccard',
      'venn',
    ],
    formula: 'J(A, B) = |A ∩ B| / |A ∪ B|',
    fields: [
      MathFieldSpec.text(
        key: 'setA',
        label: 'Set A (comma-separated)',
        defaultValue: '1, 2, 3, 4, 5',
      ),
      MathFieldSpec.text(
        key: 'setB',
        label: 'Set B (comma-separated)',
        defaultValue: '3, 4, 5, 6, 7',
      ),
    ],
    compute: (v) {
      final res = NumberTheoryDiscreteEngine.setOperations(
        v['setA'] ?? '',
        v['setB'] ?? '',
      );
      return MathToolOutput(
        primaryLabel: 'Union (A ∪ B)',
        primaryValue: res['union'] as String,
        secondaryLabel: 'Intersection (A ∩ B)',
        secondaryValue: res['intersection'] as String,
        details:
            'Symmetric Diff (A Δ B): ${res['symmetricDiff']}\nDifference (A \\ B): ${res['diffAB']}\nDifference (B \\ A): ${res['diffBA']}',
        stats: [
          MathStatItem('|A| / |B|', '${res['cardA']} / ${res['cardB']}'),
          MathStatItem(
            'Jaccard Similarity',
            '${MathToolSpec.fmt((res['jaccard'] as double) * 100, decimals: 2)}%',
          ),
        ],
      );
    },
  ),

  // 34. Linear Congruence Solver (ax ≡ b mod m)
  MathToolSpec(
    id: 'linear_congruence_solver',
    title: 'Linear Congruence Solver',
    description: 'Solves ax ≡ b (mod m), finding existence criterion gcd(a,m) | b and all incongruent solutions.',
    icon: Icons.percent_rounded,
    subcategory: ToolSubcategory.numberTheory,
    keywords: ['linear congruence', 'modulo', 'number theory', 'euclidean'],
    formula: 'ax ≡ b (mod m)  ⟺  gcd(a, m) | b',
    fields: [
      MathFieldSpec.integer(
        key: 'a',
        label: 'Coefficient a',
        defaultValue: '6',
      ),
      MathFieldSpec.integer(key: 'b', label: 'Remainder b', defaultValue: '9'),
      MathFieldSpec.integer(
        key: 'm',
        label: 'Modulus m (> 0)',
        defaultValue: '15',
      ),
    ],
    compute: (v) {
      final res = NumberTheoryDiscreteEngine.solveLinearCongruence(
        MathToolSpec.reqInt(v, 'a', 'a'),
        MathToolSpec.reqInt(v, 'b', 'b'),
        MathToolSpec.reqInt(v, 'm', 'm'),
      );
      if (res['hasSolution'] != true) {
        return MathToolOutput(
          primaryLabel: 'Congruence Status',
          primaryValue: 'No Integer Solutions',
          details: res['solutionString'] as String,
        );
      }
      return MathToolOutput(
        primaryLabel: 'General Congruence Solution',
        primaryValue: res['solutionString'] as String,
        secondaryLabel: 'Solutions mod m (${res['solutionCount']})',
        secondaryValue: res['solutionsPreview'] as String,
        stats: [
          MathStatItem('gcd(a, m)', '${res['gcd']}'),
          MathStatItem(
            'Smallest Non-Negative x₀',
            '${res['smallestSolution']}',
            highlighted: true,
          ),
        ],
      );
    },
  ),

  // 35. Legendre & Jacobi Symbol
  MathToolSpec(
    id: 'jacobi_legendre_symbol',
    title: 'Legendre & Jacobi Symbol (a/n)',
    description: 'Computes the Legendre/Jacobi symbol (a/n) and checks quadratic residue properties mod odd n.',
    icon: Icons.functions_outlined,
    subcategory: ToolSubcategory.numberTheory,
    keywords: [
      'legendre symbol',
      'jacobi symbol',
      'quadratic residue',
      'modular',
      'euler criterion',
    ],
    formula: '(a/p) ≡ a^((p-1)/2) (mod p) ∈ {-1, 0, 1}',
    fields: [
      MathFieldSpec.integer(
        key: 'a',
        label: 'Numerator Integer a',
        defaultValue: '7',
      ),
      MathFieldSpec.integer(
        key: 'n',
        label: 'Odd Denominator n (≥ 3)',
        defaultValue: '13',
      ),
    ],
    compute: (v) {
      final a = MathToolSpec.reqInt(v, 'a', 'a');
      final n = MathToolSpec.reqInt(v, 'n', 'n');
      final res = NumberTheoryDiscreteEngine.jacobiLegendreSymbol(a, n);
      return MathToolOutput(
        primaryLabel: 'Symbol ($a / $n)',
        primaryValue: '${res['symbol']}',
        secondaryLabel: 'Classification',
        secondaryValue: res['interpretation'] as String,
        stats: [
          MathStatItem(
            'Is n Prime (Legendre)?',
            (res['isPrimeModulus'] as bool)
                ? 'Yes (Prime)'
                : 'No (Composite Jacobi)',
          ),
        ],
      );
    },
  ),

  // 36. Pascal's Triangle & Binomial Expansion
  MathToolSpec(
    id: 'pascals_triangle_binomial',
    title: "Pascal's Triangle & Binomial Expansion",
    description: "Generates row n of Pascal's Triangle and full algebraic expansion (ax + by)ⁿ.",
    icon: Icons.change_history_outlined,
    subcategory: ToolSubcategory.discreteMath,
    keywords: [
      'pascal triangle',
      'binomial theorem',
      'expansion',
      'coefficients',
    ],
    formula: '(ax + by)ⁿ = Σ C(n, k) · (ax)^(n-k) · (by)^k',
    fields: [
      MathFieldSpec.number(
        key: 'a',
        label: 'Coeff a (in ax)',
        defaultValue: '2',
      ),
      MathFieldSpec.number(
        key: 'b',
        label: 'Coeff b (in by)',
        defaultValue: '1',
      ),
      MathFieldSpec.integer(
        key: 'n',
        label: 'Power n (0–15)',
        defaultValue: '4',
      ),
    ],
    compute: (v) {
      final res = NumberTheoryDiscreteEngine.pascalAndBinomialExpansion(
        a: MathToolSpec.reqNum(v, 'a', 'a'),
        b: MathToolSpec.reqNum(v, 'b', 'b'),
        n: MathToolSpec.reqInt(v, 'n', 'Exponent n'),
      );
      return MathToolOutput(
        primaryLabel: 'Algebraic Binomial Expansion',
        primaryValue: res['expansion'] as String,
        secondaryLabel: "Pascal Row ${v['n']}",
        secondaryValue: res['pascalRow'] as String,
        stats: [
          MathStatItem('Row Sum (2ⁿ)', res['rowSum'] as String),
          MathStatItem('Terms Count', '${res['termsCount']}'),
        ],
      );
    },
  ),
];
