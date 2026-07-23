import 'dart:typed_data';
import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

Uint8List hexToBytes(String h) => Uint8List.fromList([
      for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)
    ]);
String bytesToHex(Uint8List b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  final svc = MnemonicService(WordList.english());
  const abandon =
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

  test('entropy أصفار => عبارة abandon...about', () {
    expect(svc.entropyToMnemonic(Uint8List(16)), abandon);
  });

  test('mnemonicToEntropy عكس entropyToMnemonic', () {
    expect(bytesToHex(svc.mnemonicToEntropy(abandon)),
        '00000000000000000000000000000000');
  });

  test('٢٤ كلمة: entropy أصفار (٣٢ بايت)', () {
    final m = svc.entropyToMnemonic(Uint8List(32));
    expect(m.split(' ').length, 24);
    expect(bytesToHex(svc.mnemonicToEntropy(m)), '0' * 64);
  });

  test('validateMnemonic true للصحيح', () {
    expect(svc.validateMnemonic(abandon), isTrue);
  });

  test('validateMnemonic false لـ checksum خاطئ', () {
    const bad =
        'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon';
    expect(svc.validateMnemonic(bad), isFalse);
  });

  test('mnemonicToSeed يطابق متجه TREZOR', () {
    final seed = svc.mnemonicToSeed(abandon, passphrase: 'TREZOR');
    expect(bytesToHex(seed),
        'c55257c360c07c72029aebc1b53c05ed0362ada38ead3e3e9efa3708e53495531f09a6987599d18264c1e1c92f2cf141630c7a3c4ab7c81b2f001698e7463b04');
  });

  test('entropyToMnemonic يرمي لطول غير مدعوم', () {
    expect(() => svc.entropyToMnemonic(Uint8List(20)), throwsArgumentError);
  });
}
