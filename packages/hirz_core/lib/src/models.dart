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

/// كرت محفظة في الذاكرة: عبارة الاسترجاع وحساباتها المشتقّة. لا يُخزَّن
/// على القرص أبداً — يعيش فقط ضمن [WalletSession] الحالية.
class WalletCard {
  const WalletCard({
    required this.id,
    required this.label,
    required this.mnemonic,
    this.passphrase,
    required this.accounts,
  });

  /// معرّف داخلي للجلسة (تسلسلي).
  final String id;

  /// اسم اختياري يختاره المستخدم لتمييز الكرت.
  final String label;

  /// عبارة الاسترجاع (١٢ أو ٢٤ كلمة).
  final String mnemonic;

  /// كلمة السر الإضافية (اختيارية) المستخدمة في اشتقاق البذرة.
  final String? passphrase;

  /// الحسابات المشتقّة من هذا الكرت عبر كل الشبكات المدعومة.
  final List<DerivedAccount> accounts;
}
