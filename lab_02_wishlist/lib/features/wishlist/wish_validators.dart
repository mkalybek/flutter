/// Plain functions, so the rules are unit-tested without a widget.
abstract final class WishValidators {
  static String? title(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Give it a name' : null;

  static String? quantity(String? v) {
    final n = int.tryParse(v ?? '');
    if (n == null) return 'Enter a whole number';
    if (n < 1 || n > 99) return 'From 1 to 99';
    return null;
  }

  static String? notes(String? v) =>
      (v != null && v.length > 200) ? 'At most 200 characters' : null;

  static String? buyBy(DateTime? v) => v == null ? 'Pick a date' : null;
}
