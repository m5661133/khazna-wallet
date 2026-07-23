// مصدر العشوائية لحِرز — عشوائية النظام فقط (Random.secure())، مع إمكانية
// مزج مُدخل إضافي من المستخدم (مثل رميات قرعة) دون أن يُضعِف قوة النظام أبداً.
import 'dart:math';
import 'dart:typed_data';

import 'hashes.dart';

/// يولّد عشوائية آمنة تشفيرياً من نظام التشغيل، ويمزجها اختيارياً بمُدخل
/// من المستخدم (رميات قرعة مثلاً) عبر HMAC-SHA512 حيث يكون مفتاح مزج
/// عشوائية النظام دائماً — بحيث لا يمكن لمُدخل ضعيف أن يُضعِف الناتج.
class EntropySource {
  /// البانِ الافتراضي يستخدم `Random.secure()`. المُعامل `random` مخصّص
  /// للاختبار فقط — لا تُمرِّر مولّداً غير آمن (غير `Random.secure`) في كود الإنتاج.
  EntropySource([Random? random]) : _random = random ?? Random.secure();

  final Random _random;

  /// يولّد `bytes` بايتاً من عشوائية النظام. يقبل ١٦ أو ٣٢ فقط
  /// (١٢٨ أو ٢٥٦ بت — أطوال إنتروبيا BIP39 الشائعة).
  Uint8List generate(int bytes) {
    if (bytes != 16 && bytes != 32) {
      throw ArgumentError('الطول يجب أن يكون ١٦ أو ٣٢ بايت');
    }
    final out = Uint8List(bytes);
    for (var i = 0; i < bytes; i++) {
      out[i] = _random.nextInt(256);
    }
    return out;
  }

  /// يمزج مُدخل المستخدم (`userBytes`) مع عشوائية النظام (`systemEntropy`)
  /// عبر HMAC-SHA512 حيث `systemEntropy` هو مفتاح الـHMAC دائماً — أي أن
  /// الناتج يعتمد على عشوائية النظام بالضرورة ولا يمكن لمُدخل ضعيف أو
  /// معروف من المستخدم أن يُضعِف الأمان. الناتج يُقصّ لطول `systemEntropy`.
  Uint8List mixUserEntropy(Uint8List systemEntropy, List<int> userBytes) {
    final mixed = hmacSha512(systemEntropy, Uint8List.fromList(userBytes));
    return Uint8List.sublistView(mixed, 0, systemEntropy.length);
  }

  /// يحوّل رميات قرعة (true/false) إلى بايتات خام. يقبل ١٢٨ أو ٢٥٦ رمية
  /// فقط (تطابق أطوال إنتروبيا BIP39). يجب مزج الناتج لاحقاً مع عشوائية
  /// النظام عبر [mixUserEntropy] قبل استخدامه كإنتروبيا فعلية.
  Uint8List fromCoinTosses(List<bool> tosses) {
    if (tosses.length != 128 && tosses.length != 256) {
      throw ArgumentError('عدد الرميات يجب أن يكون ١٢٨ أو ٢٥٦');
    }
    final out = Uint8List(tosses.length ~/ 8);
    for (var i = 0; i < tosses.length; i++) {
      if (tosses[i]) out[i ~/ 8] |= 1 << (7 - (i % 8));
    }
    return out;
  }
}
