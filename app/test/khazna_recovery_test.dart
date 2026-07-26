// اختبارات سلامة قاموس خزنة ومسار الاسترجاع العربي (مسار مال).
//
// يقرأ ملف خزنة مباشرة (بلا rootBundle) ويتحقق من:
// - العدد/المحاذاة/التطابق مع قائمة BIP39 الرسمية (عبر hirz_core).
// - التفرّد 1:1 (كل عربية → فهرس واحد).
// - **الأهم**: دورة كاملة إنجليزي→عربي→إنجليزي تعيد نفس العبارة ونفس العناوين،
//   أي أن الاسترجاع العربي يشتق نفس المحفظة تماماً كالإنجليزي.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hirz_core/hirz_core.dart';

void main() {
  // تحميل خزنة من الملف مباشرة (الاختبار يعمل على المضيف).
  final raw = File('assets/data/khazna_wordlist.json').readAsStringSync();
  final rows = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  final en = List<String>.filled(rows.length, '');
  final ar = List<String>.filled(rows.length, '');
  final enToIndex = <String, int>{};
  final arToIndex = <String, int>{};
  for (final r in rows) {
    final i = r['index'] as int;
    en[i] = r['en'] as String;
    ar[i] = r['ar'] as String;
    enToIndex[en[i]] = i;
    arToIndex[ar[i]] = i;
  }

  test('العدد 2048 والفهارس محاذية 0..2047', () {
    expect(rows.length, 2048);
    for (var i = 0; i < rows.length; i++) {
      expect(rows[i]['index'], i);
    }
  });

  test('العمود الإنجليزي = قائمة BIP39 الرسمية (عبر hirz_core)', () {
    final official = WordList.english().words;
    expect(en, official);
  });

  test('العربية فريدة 1:1 (كل عربية → فهرس واحد)', () {
    expect(ar.toSet().length, 2048);
    expect(arToIndex.length, 2048);
  });

  test('لا تشكيل ولا همزة ألف (أ/إ/آ)', () {
    final tashkeel = RegExp('[ً-ْ]');
    for (final w in ar) {
      expect(tashkeel.hasMatch(w), isFalse, reason: 'تشكيل في: $w');
      expect(w.contains('أ') || w.contains('إ') || w.contains('آ'), isFalse,
          reason: 'همزة ألف في: $w');
    }
  });

  test('دورة كاملة: إنجليزي→عربي→إنجليزي تعيد نفس المحفظة والعناوين', () {
    final mnemonicSvc = MnemonicService(WordList.english());
    final derivation = DerivationService();

    // ولّد عبارة صحيحة عبر النواة.
    final session = WalletSession();
    final card = session.generate(words: 12);
    final englishWords = card.mnemonic.split(' ');

    // إنجليزي → عربي (عرض) → إنجليزي (استرجاع) عبر خزنة.
    final arabicWords = [for (final w in englishWords) ar[enToIndex[w]!]];
    final backToEnglish = [for (final w in arabicWords) en[arToIndex[w]!]];

    expect(backToEnglish, englishWords, reason: 'الدورة يجب أن تعيد نفس الكلمات');

    // العبارة المُعاد بناؤها تشتق نفس العناوين تماماً.
    final seedA = mnemonicSvc.mnemonicToSeed(card.mnemonic);
    final seedB = mnemonicSvc.mnemonicToSeed(backToEnglish.join(' '));
    final accA = derivation.deriveAll(seedA);
    final accB = derivation.deriveAll(seedB);
    for (var i = 0; i < accA.length; i++) {
      expect(accB[i].address, accA[i].address, reason: 'عنوان ${accA[i].network}');
      expect(accB[i].privateKey, accA[i].privateKey);
    }
  });

  test('متجه معروف: abandon×11+about → عربي → استرجاع صحيح', () {
    const m =
        'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
    final arabic = [for (final w in m.split(' ')) ar[enToIndex[w]!]];
    final back = [for (final w in arabic) en[arToIndex[w]!]].join(' ');
    expect(back, m);
    // العبارة صالحة (checksum) بعد الدورة.
    expect(MnemonicService(WordList.english()).validateMnemonic(back), isTrue);
  });
}
