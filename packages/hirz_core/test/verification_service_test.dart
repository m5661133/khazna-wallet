import 'dart:math';
import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  const abandon =
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

  test('pickIndices يعطي فهارس فريدة ضمن المدى', () {
    final svc = VerificationService(Random(42));
    final idx = svc.pickIndices(12, 3);
    expect(idx.length, 3);
    expect(idx.toSet().length, 3);
    expect(idx.every((i) => i >= 0 && i < 12), isTrue);
  });

  test('checkAnswer صحيح للكلمة المطابقة', () {
    final svc = VerificationService();
    expect(svc.checkAnswer(abandon, 11, 'about'), isTrue);
    expect(svc.checkAnswer(abandon, 11, ' ABOUT '), isTrue);
  });

  test('checkAnswer خطأ لكلمة غير مطابقة', () {
    final svc = VerificationService();
    expect(svc.checkAnswer(abandon, 0, 'about'), isFalse);
  });
}
