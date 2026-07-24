// جلسة المحافظ: نموذج في الذاكرة فقط لإدارة كروت المحافظ المولَّدة خلال
// الجلسة الحالية. لا كتابة على القرص، لا شبكة، لا طباعة لمواد سرية —
// بمجرد إنهاء الجلسة (أو استدعاء clear) تُمسح كل المراجع.
import 'derivation_service.dart';
import 'entropy_source.dart';
import 'mnemonic_service.dart';
import 'models.dart';
import 'wordlist.dart';

/// يدير مجموعة من [WalletCard] المولَّدة في الذاكرة خلال جلسة العمل
/// الحالية، دون أي بقاء بعد إغلاق التطبيق.
class WalletSession {
  WalletSession({
    MnemonicService? mnemonic,
    EntropySource? entropy,
    DerivationService? derivation,
  })  : _mnemonic = mnemonic ?? MnemonicService(WordList.english()),
        _entropy = entropy ?? EntropySource(),
        _derivation = derivation ?? DerivationService();

  final MnemonicService _mnemonic;
  final EntropySource _entropy;
  final DerivationService _derivation;

  final List<WalletCard> _cards = [];
  int _counter = 0;

  /// كروت الجلسة الحالية (نسخة غير قابلة للتعديل خارجياً).
  List<WalletCard> get cards => List.unmodifiable(_cards);

  /// يولّد كرتاً جديداً بعبارة عشوائية من [words] كلمة (١٢ أو ٢٤ فقط).
  ///
  /// [userEntropy] اختياري — بايتات خام من مُدخل المستخدم (مثل رميات قرعة
  /// عبر [EntropySource.fromCoinTosses]). لا تُستخدم هذه البايتات وحدها
  /// أبداً كبذرة: تُولَّد عشوائية النظام دائماً أولاً، ثم تُمزَج معها
  /// [userEntropy] (إن وُجدت) عبر [EntropySource.mixUserEntropy] حيث
  /// عشوائية النظام هي مفتاح الـHMAC — بذلك لا يمكن لأي مُدخل ضعيف أو
  /// معروف من المستخدم أن يصل خاماً إلى البذرة (منع «محفظة الدماغ»).
  WalletCard generate({
    required int words,
    String label = '',
    String passphrase = '',
    List<int>? userEntropy,
  }) {
    if (words != 12 && words != 24) {
      throw ArgumentError('عدد الكلمات يجب أن يكون ١٢ أو ٢٤');
    }
    final bytes = words == 12 ? 16 : 32;
    final systemEntropy = _entropy.generate(bytes);
    final entropy = userEntropy == null
        ? systemEntropy
        : _entropy.mixUserEntropy(systemEntropy, userEntropy);
    final mnemonic = _mnemonic.entropyToMnemonic(entropy);
    return generateFromMnemonic(mnemonic, label: label, passphrase: passphrase);
  }

  /// يولّد كرتاً جديداً من عبارة استرجاع معطاة مسبقاً (استيراد أو اشتقاق
  /// متكرر من نفس العبارة بكلمات سر مختلفة).
  WalletCard generateFromMnemonic(
    String mnemonic, {
    String label = '',
    String passphrase = '',
  }) {
    if (!_mnemonic.validateMnemonic(mnemonic)) {
      throw ArgumentError('عبارة استرجاع غير صالحة (checksum خاطئ)');
    }
    final seed = _mnemonic.mnemonicToSeed(mnemonic, passphrase: passphrase);
    final accounts = _derivation.deriveAll(seed);
    final card = WalletCard(
      id: '${_counter++}',
      label: label,
      mnemonic: mnemonic,
      passphrase: passphrase.isEmpty ? null : passphrase,
      accounts: accounts,
    );
    _cards.add(card);
    return card;
  }

  /// يحذف الكرت صاحب المعرّف [id] من الجلسة.
  void remove(String id) => _cards.removeWhere((c) => c.id == id);

  /// يفرّغ الجلسة بالكامل ويمسح كل المراجع للكروت الحالية.
  void clear() => _cards.clear();
}
