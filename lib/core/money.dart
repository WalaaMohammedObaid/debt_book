/// المبالغ تُخزَّن كأعداد صحيحة (بالقروش) لتجنّب أخطاء الفاصلة العائمة في double.
class Money {
  static int? parse(String input) {
    final value = double.tryParse(input.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) return null;
    return (value * 100).round();
  }

  static String format(int cents) {
    final abs = cents.abs();
    final whole = abs ~/ 100;
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '$whole.$fraction';
  }
}
