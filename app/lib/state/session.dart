import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hirz_core/hirz_core.dart';

/// إعدادات جلسة التوليد (عدد المحافظ، طول العبارة، كلمة السرّ).
@immutable
class SetupConfig {
  const SetupConfig({
    this.walletCount = 3,
    this.words = 12,
    this.passphraseEnabled = false,
    this.passphrase = '',
  });

  final int walletCount; // 1..7
  final int words; // 12 | 24
  final bool passphraseEnabled;
  final String passphrase; // كلمة السرّ الإضافية (تُطبَّق على كل محافظ الجلسة)

  /// كلمة السرّ الفعّالة (فارغة إن كان المفتاح مطفأ).
  String get effectivePassphrase => passphraseEnabled ? passphrase.trim() : '';

  SetupConfig copyWith(
          {int? walletCount, int? words, bool? passphraseEnabled, String? passphrase}) =>
      SetupConfig(
        walletCount: walletCount ?? this.walletCount,
        words: words ?? this.words,
        passphraseEnabled: passphraseEnabled ?? this.passphraseEnabled,
        passphrase: passphrase ?? this.passphrase,
      );
}

class SetupController extends StateNotifier<SetupConfig> {
  SetupController() : super(const SetupConfig());

  void setWalletCount(int n) => state = state.copyWith(walletCount: n.clamp(1, 7));
  void setWords(int w) => state = state.copyWith(words: w == 24 ? 24 : 12);
  void togglePassphrase(bool v) => state = state.copyWith(passphraseEnabled: v);
  void setPassphrase(String p) => state = state.copyWith(passphrase: p);
}

final setupProvider =
    StateNotifierProvider<SetupController, SetupConfig>((ref) => SetupController());

/// جلسة المحافظ في الذاكرة — تغلّف [WalletSession] من النواة.
/// **لا تخزين على القرص إطلاقاً**؛ تُمسح عند [clear].
class WalletSessionController extends StateNotifier<List<WalletCard>> {
  WalletSessionController() : super(const []);

  final WalletSession _session = WalletSession();

  /// يولّد [count] محافظ بطول [words]. [labels] أسماء اختيارية.
  /// [userEntropy] بايتات المستخدم من القرعة (اختيارية) — تُمزَج مع عشوائية
  /// النظام إجبارياً داخل النواة لكل محفظة، فلا تُضعِف ولا تصل خاماً.
  void generate({
    required int count,
    required int words,
    List<String> labels = const [],
    String passphrase = '',
    List<int>? userEntropy,
  }) {
    _session.clear();
    for (var i = 0; i < count; i++) {
      final label = i < labels.length ? labels[i] : 'محفظة ${i + 1}';
      _session.generate(
        words: words,
        label: label,
        passphrase: passphrase,
        userEntropy: userEntropy,
      );
    }
    state = _session.cards;
  }

  /// يسترجع محفظة من عبارة معطاة (مسار الاسترجاع). يرمي إن كان الـchecksum خاطئاً.
  WalletCard restore(String mnemonic, {String label = 'محفظة مسترجَعة', String passphrase = ''}) {
    _session.clear();
    final card = _session.generateFromMnemonic(mnemonic, label: label, passphrase: passphrase);
    state = _session.cards;
    return card;
  }

  void remove(String id) {
    _session.remove(id);
    state = _session.cards;
  }

  void clear() {
    _session.clear();
    state = const [];
  }
}

final walletSessionProvider =
    StateNotifierProvider<WalletSessionController, List<WalletCard>>(
        (ref) => WalletSessionController());
