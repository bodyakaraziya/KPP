/// Правильна українська множнина для лічильників.
///
/// Правила:
/// - 1, 21, 31 … → одиниця (наприклад, `виїзд`)
/// - 2, 3, 4, 22, 23, 24 … → двойка (наприклад, `виїзди`)
/// - 0, 5–20, 25 … → множина (наприклад, `виїздів`)
String pluralize(int count, String one, String few, String many) {
  final n = count.abs();
  final lastDigit = n % 10;
  final lastTwoDigits = n % 100;

  if (lastDigit == 1 && lastTwoDigits != 11) {
    return one;
  }
  if (lastDigit >= 2 && lastDigit <= 4 && (lastTwoDigits < 10 || lastTwoDigits > 20)) {
    return few;
  }
  return many;
}
