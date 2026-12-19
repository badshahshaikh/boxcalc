
import 'package:decimal/decimal.dart';

/// Exact numeric helpers for domain pricing/weight math.
class Money {
  static final Decimal zero = Decimal.zero;
  static final Decimal one = Decimal.one;
  static final Decimal hundred = Decimal.fromInt(100);

  static Decimal dec(Object value) {
    if (value is Decimal) return value;
    if (value is int) return Decimal.fromInt(value);
    if (value is BigInt) return Decimal.fromBigInt(value);
    if (value is double) return Decimal.parse(value.toString());
    if (value is String) return Decimal.parse(value);
    throw ArgumentError('Unsupported numeric value: $value');
  }

  static Decimal? decOrNull(Object? value) {
    if (value == null) return null;
    if (value is String && value.trim().isEmpty) return null;
    return dec(value);
  }

  static Decimal _fromScaledInt(BigInt value, int scale) {
    final neg = value.isNegative;
    final abs = neg ? -value : value;
    final s = abs.toString().padLeft(scale + 1, '0');
    final intPart = s.substring(0, s.length - scale);
    final frac = s.substring(s.length - scale);
    final str = scale == 0 ? intPart : '$intPart.$frac';
    return Decimal.parse(neg ? '-$str' : str);
  }

  static BigInt _toScaledInt(Decimal value, int scale) {
    final s = value.toString();
    final neg = s.startsWith('-');
    final t = neg ? s.substring(1) : s;
    final parts = t.split('.');
    final intPart = parts[0];
    final frac = parts.length > 1 ? parts[1] : '';
    final fracPadded = (frac + ('0' * scale)).substring(0, scale);
    final combined = (intPart + fracPadded).replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final bi = BigInt.parse(combined.isEmpty ? '0' : combined);
    return neg ? -bi : bi;
  }

  static BigInt _divRoundHalfUp(BigInt n, BigInt d) {
    if (d == BigInt.zero) throw ArgumentError('Division by zero');
    final neg = (n.isNegative) ^ (d.isNegative);
    final an = n.abs();
    final ad = d.abs();
    final q = an ~/ ad;
    final r = an % ad;
    final rounded = (r * BigInt.from(2) >= ad) ? (q + BigInt.one) : q;
    return neg ? -rounded : rounded;
  }

  /// Round half-up to [scale] decimal places.
  static Decimal round(Decimal value, {int scale = 2}) {
    final shifted = _toScaledInt(value, scale + 1); // one extra digit
    final rounded = _divRoundHalfUp(shifted, BigInt.from(10));
    return _fromScaledInt(rounded, scale);
  }

  /// Exact division with half-up rounding to [scale].
  static Decimal divide(Decimal numerator, Decimal denominator, {int scale = 10}) {
    final n = _toScaledInt(numerator, scale + 1);
    final d = _toScaledInt(denominator, 0);
    final q = _divRoundHalfUp(n, d);
    return _fromScaledInt(q, scale + 1); // keep extra precision; callers may round
  }

  static Decimal percentOf(Decimal base, Decimal percent, {int scale = 10}) {
    // (base * percent) / 100
    final n = _toScaledInt(base, scale) * _toScaledInt(percent, 0);
    final q = _divRoundHalfUp(n, BigInt.from(100));
    return _fromScaledInt(q, scale);
  }

  static String format(Decimal value, {int scale = 2}) => round(value, scale: scale).toStringAsFixed(scale);
}
