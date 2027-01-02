/// Pure Dart Indian currency and metric formatters (no intl dependency required
/// for deterministic formatting in unit tests and Phase 0 shell).
class AppFormatters {
  const AppFormatters._();

  static final _trailingZeros = RegExp(r'0+$');
  static final _trailingDot = RegExp(r'\.$');

  /// Formats [amount] using Indian digit grouping (e.g., `123456` -> `₹1,23,456`).
  static String inr(double amount, {bool showSign = false, int decimals = 0}) {
    if (!amount.isFinite) return '₹0';
    final absVal = amount.abs();
    final fixed = absVal.toStringAsFixed(decimals);
    if (!fixed.contains('.') && decimals > 0) return '₹0';
    final isZero = (double.tryParse(fixed) ?? 0) == 0;
    final parts = fixed.split('.');
    final intPart = _groupIndianDigits(parts[0]);
    final fracPart = parts.length > 1 ? '.${parts[1]}' : '';

    final sign = isZero
        ? ''
        : amount < 0
        ? '-'
        : (showSign && amount > 0 ? '+' : '');
    return '$sign₹$intPart$fracPart';
  }

  static String rMultiple(double r) {
    if (!r.isFinite) return '0.0R';
    final fixed = r.abs().toStringAsFixed(1);
    final isZero = (double.tryParse(fixed) ?? 0) == 0;
    final sign = isZero ? '' : (r > 0 ? '+' : '-');
    return '$sign${fixed}R';
  }

  static String pct(double value, {bool showSign = false, int decimals = 1}) {
    if (!value.isFinite) return '0.0%';
    final fixed = value.abs().toStringAsFixed(decimals);
    final isZero = (double.tryParse(fixed) ?? 0) == 0;
    final sign = isZero
        ? ''
        : value < 0
        ? '-'
        : (showSign && value > 0 ? '+' : '');
    return '$sign$fixed%';
  }

  static String price(double value) {
    if (!value.isFinite) return '0';
    if (value % 1 == 0) return value.toStringAsFixed(0);
    final cents = value.toStringAsFixed(2);
    if (double.tryParse(cents) == value) return cents;
    final fixed = value.toStringAsFixed(10);
    if (fixed.contains('e') || double.tryParse(fixed) == 0) {
      return value.toString();
    }
    return fixed
        .replaceFirst(_trailingZeros, '')
        .replaceFirst(_trailingDot, '');
  }

  /// Formats [digits] using standard 3-digit comma grouping (`37347` -> `37,347`).
  static String groupThousands(String digits) {
    if (digits.length <= 3) return digits;
    final buf = StringBuffer();
    final first = digits.length % 3;
    if (first > 0) {
      buf.write(digits.substring(0, first));
    }
    for (var i = first; i < digits.length; i += 3) {
      if (buf.isNotEmpty) buf.write(',');
      buf.write(digits.substring(i, i + 3));
    }
    return buf.toString();
  }

  /// Currency symbol for common journal account currencies.
  static String currencySymbol(String? currency) =>
      switch ((currency ?? '').trim().toUpperCase()) {
        'INR' => '₹',
        'EUR' => '€',
        'GBP' => '£',
        'JPY' => '¥',
        'USD' || '' => '\$',
        _ => '',
      };

  /// Formats [value] with an explicit currency symbol when known.
  static String money(double value, {String? currency, bool showSign = false}) {
    if ((currency ?? '').trim().toUpperCase() == 'INR') {
      return inr(value, showSign: showSign, decimals: 2);
    }
    final symbol = currencySymbol(currency);
    final raw = amount(value, showSign: showSign);
    if (symbol.isEmpty) return raw;
    if (raw.startsWith('+') || raw.startsWith('-')) {
      return '${raw[0]}$symbol${raw.substring(1)}';
    }
    return '$symbol$raw';
  }

  /// Amount in the instrument's quote currency, with no implied FX conversion.
  static String amount(double value, {bool showSign = false}) {
    if (value == 0 || !value.isFinite) return '0.00';
    final absVal = value.abs();
    if (absVal < 0.005 && absVal > 0) {
      final sign = value < 0 ? '-' : (showSign ? '+' : '');
      final raw = price(absVal);
      return raw == '0' ? '0.00' : '$sign$raw';
    }
    final fixed = absVal.toStringAsFixed(2);
    if ((double.tryParse(fixed) ?? 0) == 0) return '0.00';
    if (!fixed.contains('.')) {
      final sign = value < 0 ? '-' : (showSign ? '+' : '');
      return '$sign$fixed';
    }
    final parts = fixed.split('.');
    final sign = value < 0 ? '-' : (showSign ? '+' : '');
    return '$sign${groupThousands(parts[0])}.${parts[1]}';
  }

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _ist = bool.fromEnvironment('JOURNAL_IST');
  static DateTime _display(DateTime dt) =>
      _ist ? dt.toUtc().add(const Duration(minutes: 330)) : dt.toLocal();

  static String shortDate(DateTime dt) {
    final local = _display(dt);
    return '${local.day.toString().padLeft(2, '0')} ${_months[local.month - 1]}';
  }

  static String dateTime(DateTime dt) {
    final local = _display(dt);
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${shortDate(dt)} • $h:$m $period${_ist ? ' IST' : ''}';
  }

  static String _groupIndianDigits(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final groups = <String>[];

    while (remaining.length > 2) {
      groups.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      groups.insert(0, remaining);
    }
    return '${groups.join(',')},$lastThree';
  }
}
