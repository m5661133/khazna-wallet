// خدمة الاشتقاق الموحّدة: تشتق حسابات بتكوين وEVM من بذرة واحدة.
// نقيّة تماماً: بلا شبكة، بلا قرص، بلا طباعة لمواد سرية.
import 'dart:typed_data';
import 'bip32.dart';
import 'bitcoin_address.dart';
import 'evm_address.dart';
import 'models.dart';
import 'networks.dart';

/// يشتق حسابات (عنوان + مفتاح خاص) من بذرة واحدة عبر واجهة موحّدة للشبكات.
class DerivationService {
  /// يشتق حساباً واحداً لشبكة [network] من البذرة [seed].
  DerivedAccount derive(Uint8List seed, HirzNetwork network) {
    final node = HdNode.fromSeed(seed).derivePath(network.path);
    switch (network) {
      case HirzNetwork.bitcoin:
        return DerivedAccount(
          network: network,
          address: p2wpkhAddress(node.publicKey),
          privateKey: privateKeyToWif(node.privateKey),
          derivationPath: network.path,
        );
      case HirzNetwork.evm:
        return DerivedAccount(
          network: network,
          address: evmAddress(node.uncompressedPublicKey),
          privateKey: privateKeyToHex(node.privateKey),
          derivationPath: network.path,
        );
    }
  }

  /// يشتق حسابات كل الشبكات المدعومة من البذرة [seed].
  List<DerivedAccount> deriveAll(Uint8List seed) =>
      [for (final n in HirzNetwork.values) derive(seed, n)];
}
