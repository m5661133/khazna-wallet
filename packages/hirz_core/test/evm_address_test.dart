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

  test('privateKeyToHex طوله ٦٦ ويبدأ 0x', () {
    final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
    final node = HdNode.fromSeed(seed).derivePath("m/44'/60'/0'/0/0");
    final hex = privateKeyToHex(node.privateKey);
    expect(hex.startsWith('0x'), isTrue);
    expect(hex.length, 66);
  });
}
