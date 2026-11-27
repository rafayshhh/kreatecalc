class SmartFormatter {
  static String format(
    num value, {
    int precision = 8,
    bool thousandsSeparator = false,
  }) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value.isNegative ? '-Infinity' : 'Infinity';

    final absVal = value.abs();

    if (value == value.roundToDouble() && absVal < 1e15) {
      final intVal = value.toInt();
      if (!thousandsSeparator) return intVal.toString();
      final str = intVal.toString();
      final regex = RegExp(r'\B(?=(\d{3})+(?!\d))');
      return str.replaceAll(regex, ',');
    }

    if (absVal > 0 && (absVal < 1e-6 || absVal >= 1e14)) {
      String exp = value.toStringAsExponential(4);
      if (exp.contains('e')) {
        final parts = exp.split('e');
        var mantissa = parts[0];
        if (mantissa.contains('.')) {
          mantissa = mantissa.replaceAll(RegExp(r'0+$'), '');
          mantissa = mantissa.replaceAll(RegExp(r'\.$'), '');
        }
        return '${mantissa}e${parts[1]}';
      }
      return exp;
    }

    String formatted = value.toStringAsFixed(precision);
    if (formatted.contains('.')) {
      formatted = formatted.replaceAll(RegExp(r'0+$'), '');
      formatted = formatted.replaceAll(RegExp(r'\.$'), '');
    }
    return formatted;
  }
}
