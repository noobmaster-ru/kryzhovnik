/// Неразрывный пробел (разделитель тысяч и перед ₽).
const String nbsp = ' ';

/// Формат цены как на сайте: `Math.round(price) ₽`, с неразрывным пробелом между тысячами.
String formatPrice(num value, {bool withCurrency = true}) {
  final n = value.round();
  final s = n.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final left = s.length - i;
    buf.write(s[i]);
    if (left > 1 && left % 3 == 1) buf.write(nbsp);
  }
  final res = (n < 0 ? '−' : '') + buf.toString();
  return withCurrency ? '$res$nbsp₽' : res;
}
