import 'dart:math';

/// خدمة للتحقق من صحة نسخ العبارات الذاكرة.
/// تُستخدم في اختبار المستخدم من خلال اختيار كلمات عشوائية والتحقق من إجاباته.
class VerificationService {
  /// ينشئ خدمة تحقق جديدة.
  /// [random] للاختبار؛ البنّاء يستخدم [Random.secure()] افتراضياً.
  VerificationService([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  /// اختر [howMany] فهارس فريدة عشوائية من 0 إلى [wordCount]-1.
  /// النتيجة مرتبة تصاعدياً.
  List<int> pickIndices(int wordCount, int howMany) {
    final pool = List<int>.generate(wordCount, (i) => i);
    pool.shuffle(_random);
    return pool.take(howMany).toList()..sort();
  }

  /// تحقق من أن الكلمة في الموضع [index] من العبارة تطابق الإجابة [answer].
  /// يتم المقارنة بعد trim وتصغير الحروف.
  bool checkAnswer(String mnemonic, int index, String answer) {
    final words = mnemonic.split(' ');
    return words[index].toLowerCase() == answer.trim().toLowerCase();
  }
}
