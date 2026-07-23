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
}
