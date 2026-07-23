import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  final wl = WordList.english();

  test('القائمة الإنجليزية تحوي ٢٠٤٨ كلمة', () {
    expect(wl.words.length, 2048);
  });

  test('الكلمات فريدة', () {
    expect(wl.words.toSet().length, 2048);
  });

  test('الكلمات مرتبة أبجدياً', () {
    final sorted = [...wl.words]..sort();
    expect(wl.words, sorted);
  });

  test('كل كلمة تُميَّز بأول ٤ أحرف', () {
    final prefixes = wl.words
        .map((w) => w.length >= 4 ? w.substring(0, 4) : w)
        .toSet();
    expect(prefixes.length, 2048);
  });

  test('indexOf و wordAt متطابقان', () {
    expect(wl.wordAt(0), 'abandon');
    expect(wl.indexOf('abandon'), 0);
    expect(wl.wordAt(2047), 'zoo');
    expect(wl.indexOf('zoo'), 2047);
  });

  test('indexOf يرمي على كلمة غير موجودة', () {
    expect(() => wl.indexOf('notaword'), throwsArgumentError);
  });
}
