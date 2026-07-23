import 'dart:typed_data';
import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  final es = EntropySource();

  test('generate(16) يعطي ١٦ بايت', () {
    expect(es.generate(16).length, 16);
  });

  test('generate(32) يعطي ٣٢ بايت', () {
    expect(es.generate(32).length, 32);
  });

  test('نداءان متتاليان يختلفان (احتمالياً)', () {
    expect(es.generate(32), isNot(equals(es.generate(32))));
  });

  test('mixUserEntropy يبقي الطول ويتغير بتغير مُدخل المستخدم', () {
    final sys = Uint8List.fromList(List.filled(32, 7));
    final a = es.mixUserEntropy(sys, [1, 2, 3]);
    final b = es.mixUserEntropy(sys, [1, 2, 4]);
    expect(a.length, 32);
    expect(a, isNot(equals(b)));
  });

  test('mixUserEntropy يعتمد على مفتاح النظام (لا يضعف)', () {
    final a = es.mixUserEntropy(Uint8List.fromList(List.filled(32, 1)), [9]);
    final b = es.mixUserEntropy(Uint8List.fromList(List.filled(32, 2)), [9]);
    expect(a, isNot(equals(b)));
  });

  test('fromCoinTosses(256) => ٣٢ بايت', () {
    final tosses = List<bool>.generate(256, (i) => i.isEven);
    expect(es.fromCoinTosses(tosses).length, 32);
  });

  test('fromCoinTosses يرمي لعدد غير مدعوم', () {
    expect(() => es.fromCoinTosses(List.filled(100, true)), throwsArgumentError);
  });
}
