import 'dart:typed_data';

import 'package:hirz_core/src/evm_address.dart';
import 'package:hirz_core/src/bip32.dart';
import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  const abandon =
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

  test('عنوان EVM الأول يطابق المتجه المنشور', () {
    final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
    final node = HdNode.fromSeed(seed).derivePath("m/44'/60'/0'/0/0");
    expect(evmAddress(node.uncompressedPublicKey),
        '0x9858EfFD232B4033E47d90003D41EC34EcaEda94');
  });

  test('privateKeyToHex طوله ٦٦ ويبدأ 0x ويطابق المتجه المنشور', () {
    final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
    final node = HdNode.fromSeed(seed).derivePath("m/44'/60'/0'/0/0");
    final hex = privateKeyToHex(node.privateKey);
    expect(hex.startsWith('0x'), isTrue);
    expect(hex.length, 66);
    expect(hex,
        '0x1ab42cc412b618bdea3a599e3c9bae199ebf030895b039e9db1e30dafb12b727');
  });

  test('evmAddress يرمي ArgumentError لطول أو بادئة خاطئة', () {
    expect(() => evmAddress(Uint8List(64)), throwsArgumentError);
    final wrongPrefix = Uint8List(65)..[0] = 0x02;
    expect(() => evmAddress(wrongPrefix), throwsArgumentError);
  });

  test('privateKeyToHex يرمي ArgumentError لطول مفتاح خاطئ', () {
    expect(() => privateKeyToHex(Uint8List(31)), throwsArgumentError);
  });
}
