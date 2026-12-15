/// Shows paise-free rupee text, for example 450 -> "₹450".
String formatMoney(num value) {
  final text = value.toStringAsFixed(2);
  if (text.endsWith('.00')) {
    return '₹${text.substring(0, text.length - 3)}';
  }
  return '₹$text';
}
