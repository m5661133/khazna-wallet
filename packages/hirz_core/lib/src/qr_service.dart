import 'models.dart';
import 'networks.dart';

/// خدمة توليد نصوص أكواد QR.
///
/// توفّر واجهات بسيطة لإنتاج النصوص المراد ترميزها في أكواد QR،
/// دون الاهتمام برسمها — الرسم من مسؤولية طبقة الواجهة.
class QrService {
  /// يُرجع نص البذرة (العبارة) كما هو، للترميز QR.
  String seedQr(String mnemonic) => mnemonic;

  /// يُرجع نص العنوان مع بادئة الشبكة.
  /// للبتكوين: `bitcoin:$address`
  /// لـ EVM: `ethereum:$address`
  String addressQr(DerivedAccount a) => switch (a.network) {
        HirzNetwork.bitcoin => 'bitcoin:${a.address}',
        HirzNetwork.evm => 'ethereum:${a.address}',
      };

  /// يُرجع نص المفتاح الخاص كما هو، للترميز QR.
  String privateKeyQr(DerivedAccount a) => a.privateKey;
}
