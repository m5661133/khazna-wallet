import 'package:hirz_core/src/bitcoin_address.dart';
import 'package:hirz_core/src/bip32.dart';
import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  const abandon =
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

  test('العنوان الأول BIP84 يطابق المتجه المنشور', () {
    final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
    final node = HdNode.fromSeed(seed).derivePath("m/84'/0'/0'/0/0");
    expect(p2wpkhAddress(node.publicKey),
        'bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu');
  });

  test('WIF يبدأ بـ K/L للمفتاح المضغوط', () {
    final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
    final node = HdNode.fromSeed(seed).derivePath("m/84'/0'/0'/0/0");
    final wif = privateKeyToWif(node.privateKey);
    expect(wif[0], anyOf('K', 'L'));
    expect(wif.length, 52);
  });
}
