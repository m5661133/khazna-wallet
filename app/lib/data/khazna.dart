import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// قاموس «خزنة» — قائمة BIP-39 العربية المُجمّدة (2048 كلمة، 1:1 مع الإنجليزية).
///
/// يوفّر:
/// - تحويل الإنجليزية ⇄ فهرس ⇄ العربية.
/// - تخمين (autocomplete) بالبادئة للإنجليزية والعربية لتسريع الاسترجاع.
///
/// العربية تسترجع داخل حِرز فقط (العالم الخارجي يعرف الإنجليزية) — لكن لأن
/// خزنة مُجمّدة نهائياً، فالتحويل عربي→فهرس ثابت وموثوق أبداً.
class Khazna {
  Khazna._(this._en, this._ar, this._enToIndex, this._arToIndex);

  final List<String> _en; // الفهرس → إنجليزي (0..2047)
  final List<String> _ar; // الفهرس → عربي
  final Map<String, int> _enToIndex;
  final Map<String, int> _arToIndex;

  static Khazna? _instance;
  static Khazna get instance {
    final i = _instance;
    if (i == null) {
      throw StateError('Khazna غير مُحمَّل — استدعِ Khazna.load() أولاً');
    }
    return i;
  }

  /// يحمّل الأصل المضمّن مرة واحدة. آمن للاستدعاء المتكرر.
  static Future<Khazna> load() async {
    if (_instance != null) return _instance!;
    final raw = await rootBundle.loadString('assets/data/khazna_wordlist.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final en = List<String>.filled(list.length, '');
    final ar = List<String>.filled(list.length, '');
    final enIdx = <String, int>{};
    final arIdx = <String, int>{};
    for (final row in list) {
      final i = row['index'] as int;
      en[i] = row['en'] as String;
      ar[i] = row['ar'] as String;
      enIdx[en[i]] = i;
      arIdx[ar[i]] = i;
    }
    return _instance = Khazna._(en, ar, enIdx, arIdx);
  }

  int get length => _en.length;
  List<String> get englishWords => List.unmodifiable(_en);

  String enAt(int index) => _en[index];
  String arAt(int index) => _ar[index];

  /// عربي كلمة الفهرس المقابل لكلمة إنجليزية (للعرض جنب الإنجليزية).
  String? arabicForEnglish(String english) {
    final i = _enToIndex[english];
    return i == null ? null : _ar[i];
  }

  /// إنجليزي كلمة عربية معطاة (للاسترجاع العربي → عبارة معيارية).
  String? englishForArabic(String arabic) {
    final i = _arToIndex[arabic.trim()];
    return i == null ? null : _en[i];
  }

  bool isValidEnglish(String w) => _enToIndex.containsKey(w.trim());
  bool isValidArabic(String w) => _arToIndex.containsKey(w.trim());

  /// أفضل [limit] تخمينات بالبادئة. [arabic] يحدّد أي عمود يُبحَث فيه.
  List<String> suggest(String prefix, {required bool arabic, int limit = 3}) {
    final p = prefix.trim();
    if (p.isEmpty) return const [];
    final src = arabic ? _ar : _en;
    final out = <String>[];
    for (final w in src) {
      if (w.startsWith(p)) {
        out.add(w);
        if (out.length >= limit) break;
      }
    }
    return out;
  }
}
