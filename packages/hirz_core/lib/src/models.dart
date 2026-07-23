// نماذج بيانات الحسابات المشتقة.
import 'networks.dart';

/// حساب مشتق لشبكة معيّنة: العنوان، المفتاح الخاص، ومسار الاشتقاق.
class DerivedAccount {
  const DerivedAccount({
    required this.network,
    required this.address,
    required this.privateKey,
    required this.derivationPath,
  });

  /// الشبكة التي اشتُقّ لها هذا الحساب.
  final HirzNetwork network;

  /// عنوان الحساب (bech32 لبتكوين، أو hex EIP-55 لـEVM).
  final String address;

  /// المفتاح الخاص (WIF لبتكوين، أو hex لـEVM).
  final String privateKey;

  /// مسار الاشتقاق الهرمي المستخدم.
  final String derivationPath;
}
