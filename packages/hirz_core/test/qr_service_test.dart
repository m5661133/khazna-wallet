import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  final qr = QrService();
  const btc = DerivedAccount(
    network: HirzNetwork.bitcoin,
    address: 'bc1qexample',
    privateKey: 'Kxexample',
    derivationPath: "m/84'/0'/0'/0/0",
  );
  const evm = DerivedAccount(
    network: HirzNetwork.evm,
    address: '0xabc',
    privateKey: '0xdef',
    derivationPath: "m/44'/60'/0'/0/0",
  );

  test('عنوان البتكوين يسبقه bitcoin:', () {
    expect(qr.addressQr(btc), 'bitcoin:bc1qexample');
  });
  test('عنوان EVM يسبقه ethereum:', () {
    expect(qr.addressQr(evm), 'ethereum:0xabc');
  });
  test('seedQr يُرجع العبارة كما هي', () {
    expect(qr.seedQr('a b c'), 'a b c');
  });
  test('privateKeyQr يُرجع المفتاح كما هو', () {
    expect(qr.privateKeyQr(btc), 'Kxexample');
  });
}
