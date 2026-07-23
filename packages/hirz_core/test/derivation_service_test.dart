import 'package:hirz_core/hirz_core.dart';
import 'package:test/test.dart';

void main() {
  const abandon =
      'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
  final seed = MnemonicService(WordList.english()).mnemonicToSeed(abandon);
  final svc = DerivationService();

  test('deriveAll يعطي حسابين بالعناوين الصحيحة', () {
    final accounts = svc.deriveAll(seed);
    final btc = accounts.firstWhere((a) => a.network == HirzNetwork.bitcoin);
    final evm = accounts.firstWhere((a) => a.network == HirzNetwork.evm);
    expect(btc.address, 'bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu');
    expect(evm.address, '0x9858EfFD232B4033E47d90003D41EC34EcaEda94');
    expect(btc.derivationPath, "m/84'/0'/0'/0/0");
    expect(evm.derivationPath, "m/44'/60'/0'/0/0");
  });
}
