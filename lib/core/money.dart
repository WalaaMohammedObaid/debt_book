/// المبالغ تُخزَّن كأعداد صحيحة (بالقروش) لتجنّب أخطاء الفاصلة العائمة في double.
class Money {
  static int? parse(String input) {
    String s = input.trim();

    // Convert Arabic-Indic digits to English digits.
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (int i = 0; i < 10; i++) {
      s = s.replaceAll(arabicDigits[i], i.toString());
    }

    final m = RegExp(
      r'^(\d{1,9})(?:[.,](\d{1,2}))?$',
    ).firstMatch(s);

    if (m == null) return null;

    final cents = int.parse(m.group(1)!) * 100 +
        int.parse((m.group(2) ?? '').padRight(2, '0'));

    return cents > 0 ? cents : null;
  }

  static String format(int cents) {
    final abs = cents.abs();
    final whole = abs ~/ 100;
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '$whole.$fraction';
  }
}
