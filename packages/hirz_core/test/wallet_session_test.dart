import 'dart:math';
import 'dart:typed_data';

import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  test('generate(12) ينشئ كرتاً بـ ١٢ كلمة وحسابين', () {
    final s = WalletSession();
    final card = s.generate(words: 12, label: 'مدخراتي');
    expect(card.mnemonic.split(' ').length, 12);
    expect(card.label, 'مدخراتي');
    expect(card.accounts.length, 2);
    expect(s.cards.length, 1);
  });

  test('generate(24) ينشئ ٢٤ كلمة', () {
    final s = WalletSession();
    final card = s.generate(words: 24);
    expect(card.mnemonic.split(' ').length, 24);
  });

  test('remove يحذف الكرت بمعرّفه', () {
    final s = WalletSession();
    final c = s.generate(words: 12);
    s.remove(c.id);
    expect(s.cards, isEmpty);
  });

  test('clear يفرّغ الجلسة', () {
    final s = WalletSession();
    s.generate(words: 12);
    s.generate(words: 12);
    s.clear();
    expect(s.cards, isEmpty);
  });

  test('passphrase يغيّر العناوين المشتقّة', () {
    final s = WalletSession();
    final a = s.generate(words: 12);
    // ignore: unused_local_variable
    final b = WalletSession().generate(words: 12); // مختلف عشوائياً
    // نفس البذرة مع/بدون passphrase تعطي عناوين مختلفة:
    final mnem = a.mnemonic;
    final s2 = WalletSession();
    final withPass = s2.generateFromMnemonic(mnem, passphrase: 'حماية');
    final noPass = s2.generateFromMnemonic(mnem, passphrase: '');
    expect(withPass.accounts.first.address,
        isNot(noPass.accounts.first.address));
  });

  test('generateFromMnemonic يرمي ArgumentError لعبارة بـ checksum خاطئ', () {
    final s = WalletSession();
    const invalid =
        'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon';
    expect(() => s.generateFromMnemonic(invalid), throwsArgumentError);
  });

  group('خاصية أمنية I-2: النواة تفرض مزج userEntropy ولا تستخدمه خاماً', () {
    const seed = 424242;
    final userBytes = List<int>.generate(16, (i) => i);

    test('حتمي: نفس الـRandom المحقون + نفس userEntropy ⇒ نفس الناتج', () {
      final s1 = WalletSession(entropy: EntropySource(Random(seed)));
      final card1 = s1.generate(words: 12, userEntropy: userBytes);

      final s2 = WalletSession(entropy: EntropySource(Random(seed)));
      final card2 = s2.generate(words: 12, userEntropy: userBytes);

      expect(card1.mnemonic, card2.mnemonic);
    });

    test('الناتج يختلف عمّا كان لينتج لو استُخدم userEntropy خاماً كإنتروبيا',
        () {
      final s = WalletSession(entropy: EntropySource(Random(seed)));
      final card = s.generate(words: 12, userEntropy: userBytes);

      final rawMnemonic = MnemonicService(WordList.english())
          .entropyToMnemonic(Uint8List.fromList(userBytes));

      expect(card.mnemonic, isNot(rawMnemonic));
    });

    test('تغيّر userEntropy (مع تثبيت الـRandom المحقون) يغيّر الناتج', () {
      final s1 = WalletSession(entropy: EntropySource(Random(seed)));
      final card1 = s1.generate(words: 12, userEntropy: userBytes);

      final otherUserBytes = List<int>.generate(16, (i) => 255 - i);
      final s2 = WalletSession(entropy: EntropySource(Random(seed)));
      final card2 = s2.generate(words: 12, userEntropy: otherUserBytes);

      expect(card1.mnemonic, isNot(card2.mnemonic));
    });
  });
}
