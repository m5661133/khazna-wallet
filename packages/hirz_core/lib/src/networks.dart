// الواجهة الموحّدة للشبكات المدعومة: بتكوين وEVM.

/// الشبكات المدعومة لاشتقاق الحسابات.
enum HirzNetwork { bitcoin, evm }

/// معلومات كل شبكة: مسار الاشتقاق القياسي والاسم المعروض.
extension HirzNetworkInfo on HirzNetwork {
  /// مسار الاشتقاق الهرمي BIP32 القياسي لهذه الشبكة.
  String get path => switch (this) {
        HirzNetwork.bitcoin => "m/84'/0'/0'/0/0",
        HirzNetwork.evm => "m/44'/60'/0'/0/0",
      };

  /// الاسم المعروض للشبكة (بالعربية).
  String get label => switch (this) {
        HirzNetwork.bitcoin => 'بتكوين',
        HirzNetwork.evm => 'EVM / Base',
      };
}
