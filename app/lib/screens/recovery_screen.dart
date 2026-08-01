import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hirz_core/hirz_core.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../data/khazna.dart';
import '../state/session.dart';
import 'review_screen.dart';

/// شاشة الاسترجاع — إدخال الكلمات بالعربي أو الإنجليزي مع تخمين ذكي.
///
/// العربية ممكنة لأن خزنة مُجمّدة 1:1؛ تُحوّل كل كلمة عربية إلى الإنجليزية
/// المعيارية ثم يُتحقّق من checksum عبر النواة (`generateFromMnemonic`).
class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key, this.professional = false});

  /// وضع محترف: إنشاء محفظة بكلمات يختارها المستخدم (بدل استرجاع موجودة).
  /// وظيفياً متطابقان: إدخال + تخمين + تحقّق checksum؛ يختلف العنوان فقط.
  final bool professional;

  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends ConsumerState<RecoveryScreen> {
  bool _arabic = true;
  int _wordCount = 12; // 12 | 24
  final List<String> _words = []; // الكلمات المؤكّدة (باللغة المختارة)
  final _input = TextEditingController();
  bool _usePassphrase = false; // هل استخدم المستخدم كلمة سرّ إضافية؟
  final _passCtrl = TextEditingController();
  String _error = '';

  @override
  void dispose() {
    _input.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Khazna get _kh => Khazna.instance;
  final _mnemonic = MnemonicService(WordList.english());

  /// هل نحن على الكلمة الأخيرة في الوضع المحترف؟
  /// عندها نُقيّد الاقتراحات على ما يُكمّل checksum صحيحاً، فلا يظهر خطأ.
  bool get _lastWordProfessional =>
      widget.professional && _words.length == _wordCount - 1;

  List<String> get _suggestions {
    if (_lastWordProfessional) return _validLastWords();
    return _kh.suggest(_input.text, arabic: _arabic, limit: 3);
  }

  /// اقتراحات الكلمة الأخيرة التي تُنتج عبارة صالحة (checksum صحيح).
  List<String> _validLastWords() {
    final prefix = _input.text.trim();
    if (prefix.isEmpty) return const [];
    // الكلمات الإنجليزية للـ (n-1) المُدخَلة
    final prior = <String>[];
    for (final w in _words) {
      final en = _arabic ? _kh.englishForArabic(w) : w;
      if (en == null) return const [];
      prior.add(en);
    }
    final out = <String>[];
    for (final cand in _kh.suggest(prefix, arabic: _arabic, limit: 2048)) {
      final en = _arabic ? _kh.englishForArabic(cand) : cand;
      if (en == null) continue;
      if (_mnemonic.validateMnemonic([...prior, en].join(' '))) {
        out.add(cand);
        if (out.length >= 3) break;
      }
    }
    return out;
  }

  bool get _complete => _words.length == _wordCount;

  void _pick(String word) {
    if (_words.length >= _wordCount) return;
    setState(() {
      _words.add(word);
      _input.clear();
      _error = '';
    });
  }

  void _removeLast() {
    if (_words.isEmpty) return;
    setState(() => _words.removeLast());
  }

  void _switchLang(bool arabic) {
    if (arabic == _arabic) return;
    // تحويل الكلمات المُدخلة للغة الجديدة (عبر الفهرس) — بلا فقدان.
    final converted = <String>[];
    for (final w in _words) {
      final en = _arabic ? _kh.englishForArabic(w) : w;
      if (en == null) continue;
      converted.add(arabic ? _kh.arabicForEnglish(en)! : en);
    }
    setState(() {
      _arabic = arabic;
      _words
        ..clear()
        ..addAll(converted);
      _input.clear();
    });
  }

  void _restore() {
    // بناء العبارة الإنجليزية المعيارية.
    final english = <String>[];
    for (final w in _words) {
      final en = _arabic ? _kh.englishForArabic(w) : w;
      if (en == null) {
        setState(() => _error = 'كلمة غير موجودة في قائمة خزنة: $w');
        return;
      }
      english.add(en);
    }
    try {
      ref.read(walletSessionProvider.notifier).restore(english.join(' '),
          label: widget.professional ? 'محفظة مختارة' : 'محفظة مسترجَعة',
          passphrase: _usePassphrase ? _passCtrl.text.trim() : '');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
    } catch (_) {
      setState(() => _error =
          'العبارة غير صحيحة (checksum خاطئ). تأكّد من الكلمات وترتيبها.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: HZ.cream,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: HZ.ink),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.professional ? 'كلمات مختارة' : 'استرجاع محفظة',
                  style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text(
                  widget.professional
                      ? 'أدخِل كلماتك المختارة؛ يجب أن يصحّ رقم التحقّق (checksum).'
                      : 'اكتب كلماتك؛ التطبيق يخمّن لتسرّع الكتابة. لا تُحفَظ ولا تُرسَل.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 14),

              // مبدّل اللغة + طول العبارة
              Row(
                children: [
                  Expanded(
                    child: _Toggle(
                      left: 'أكتب بالعربي',
                      right: 'English',
                      leftOn: _arabic,
                      onLeft: () => _switchLang(true),
                      onRight: () => _switchLang(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _CountToggle(
                    count: _wordCount,
                    onTap: () => setState(() {
                      _wordCount = _wordCount == 12 ? 24 : 12;
                      if (_words.length > _wordCount) {
                        _words.removeRange(_wordCount, _words.length);
                      }
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // شبكة الخانات
              Expanded(
                child: SingleChildScrollView(
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: 42,
                    ),
                    itemCount: _wordCount,
                    itemBuilder: (_, i) {
                      final filled = i < _words.length;
                      final active = i == _words.length;
                      return _Slot(
                        n: i + 1,
                        word: filled ? _words[i] : (active ? '${_input.text}|' : '…'),
                        arabic: _arabic,
                        active: active,
                        filled: filled,
                      );
                    },
                  ),
                ),
              ),

              // شريط التخمين
              if (!_complete) ...[
                Row(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      Expanded(
                        child: i < _suggestions.length
                            ? _Suggest(
                                word: _suggestions[i],
                                pick: i == 0,
                                arabic: _arabic,
                                onTap: () => _pick(_suggestions[i]),
                              )
                            : const SizedBox(),
                      ),
                      if (i < 2) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                // حقل الإدخال المخفي منطقياً (يقود التخمين)
                ClayInset(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  glow: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          autofocus: true,
                          // حرج: تعطيل تصحيح iOS/كبر الأحرف — وإلا يبدّل كلمات
                          // الاسترجاع صامتاً (aban→Anna) فيضيع المال.
                          autocorrect: false,
                          enableSuggestions: false,
                          textCapitalization: TextCapitalization.none,
                          keyboardType: _arabic
                              ? TextInputType.text
                              : TextInputType.visiblePassword,
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) {
                            if (_suggestions.isNotEmpty) _pick(_suggestions.first);
                          },
                          style: _arabic
                              ? HZ.sans(size: 15)
                              : HZ.mono(size: 15),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: _lastWordProfessional
                                ? 'الكلمة الأخيرة — اختر من المقترحات الصالحة'
                                : 'الكلمة ${_arNum(_words.length + 1)}',
                            hintStyle: HZ.sans(size: 14, c: HZ.faint),
                          ),
                        ),
                      ),
                      if (_words.isNotEmpty)
                        GestureDetector(
                          onTap: _removeLast,
                          child: const Icon(Icons.backspace_outlined,
                              size: 18, color: HZ.muted),
                        ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 10),
              // كلمة السرّ الإضافية — ضرورية إن استُخدمت عند الإنشاء، وإلا فتحت محفظة خاطئة
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _usePassphrase = !_usePassphrase),
                child: Row(
                  children: [
                    const Icon(Icons.key_outlined, size: 15, color: HZ.goldDeep),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text('استخدمتُ كلمة سرّ إضافية',
                          style: HZ.sans(size: 12.5, w: FontWeight.w600, c: HZ.ink)),
                    ),
                    _MiniSwitch(
                      on: _usePassphrase,
                      onTap: () => setState(() => _usePassphrase = !_usePassphrase),
                    ),
                  ],
                ),
              ),
              if (_usePassphrase) ...[
                const SizedBox(height: 8),
                ClayInset(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: TextField(
                    controller: _passCtrl,
                    autocorrect: false,
                    enableSuggestions: false,
                    textCapitalization: TextCapitalization.none,
                    keyboardType: TextInputType.visiblePassword,
                    onChanged: (_) => setState(() {}),
                    style: HZ.mono(size: 14),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'اكتب كلمة السرّ نفسها بالضبط',
                      hintStyle: HZ.sans(size: 12.5, c: HZ.faint),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text('يجب أن تطابق ما استخدمتَه عند الإنشاء حرفاً بحرف — غيرها = محفظة أخرى.',
                    style: HZ.sans(size: 11, c: HZ.danger)),
              ],
              const SizedBox(height: 10),
              _ValidBar(
                filled: _words.length,
                total: _wordCount,
                error: _error,
              ),
              const SizedBox(height: 12),
              GoldButton(
                label: widget.professional ? 'أنشئ واعرض العناوين' : 'استرجع واعرض العناوين',
                icon: Icons.arrow_back,
                onTap: _complete ? _restore : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _arNum(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

/// مفتاح صغير طيني (كلمة السرّ الإضافية).
class _MiniSwitch extends StatelessWidget {
  const _MiniSwitch({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 26,
        decoration: BoxDecoration(
          gradient: on ? HZ.goldGradient : null,
          color: on ? null : HZ.cream,
          borderRadius: BorderRadius.circular(20),
          boxShadow: HZ.raisedSm,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 160),
          alignment: on ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            width: 20,
            height: 20,
            margin: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: HZ.raisedSm,
            ),
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.left,
    required this.right,
    required this.leftOn,
    required this.onLeft,
    required this.onRight,
  });
  final String left, right;
  final bool leftOn;
  final VoidCallback onLeft, onRight;

  @override
  Widget build(BuildContext context) {
    return ClayInset(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          Expanded(child: _seg(left, leftOn, onLeft)),
          const SizedBox(width: 5),
          Expanded(child: _seg(right, !leftOn, onRight)),
        ],
      ),
    );
  }

  Widget _seg(String s, bool on, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: on
              ? BoxDecoration(
                  color: HZ.cream,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: HZ.raisedSm)
              : null,
          alignment: Alignment.center,
          child: Text(s,
              style: HZ.sans(
                  size: 14, w: FontWeight.w600, c: on ? HZ.goldDeep : HZ.muted)),
        ),
      );
}

class _CountToggle extends StatelessWidget {
  const _CountToggle({required this.count, required this.onTap});
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClayInset(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Text(count == 12 ? '١٢' : '٢٤',
            style: HZ.mono(size: 15, w: FontWeight.w700, c: HZ.goldDeep)),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.n,
    required this.word,
    required this.arabic,
    required this.active,
    required this.filled,
  });
  final int n;
  final String word;
  final bool arabic, active, filled;

  @override
  Widget build(BuildContext context) {
    return ClayInset(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      glow: active,
      child: Row(
        children: [
          SizedBox(
            width: 16,
            child: Text(_ar(n), style: HZ.mono(size: 10, w: FontWeight.w700, c: HZ.faint)),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              word,
              style: (arabic ? HZ.sans(size: 12.5) : HZ.mono(size: 12.5)).copyWith(
                color: filled ? HZ.ink : (active ? HZ.ink : HZ.faint),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

class _Suggest extends StatelessWidget {
  const _Suggest(
      {required this.word, required this.pick, required this.arabic, required this.onTap});
  final String word;
  final bool pick, arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
          gradient: pick ? HZ.goldGradient : null,
          color: pick ? null : HZ.cream,
          borderRadius: BorderRadius.circular(12),
          boxShadow: HZ.raisedSm,
        ),
        alignment: Alignment.center,
        child: Text(
          word,
          style: (arabic ? HZ.sans(size: 13) : HZ.mono(size: 13)).copyWith(
            fontWeight: pick ? FontWeight.w700 : FontWeight.w400,
            color: pick ? const Color(0xFF3A2E08) : HZ.ink,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _ValidBar extends StatelessWidget {
  const _ValidBar({required this.filled, required this.total, required this.error});
  final int filled, total;
  final String error;

  @override
  Widget build(BuildContext context) {
    final bad = error.isNotEmpty;
    final done = filled == total;
    return ClayInset(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      child: Row(
        children: [
          Icon(bad ? Icons.error_outline : (done ? Icons.check_circle_outline : Icons.edit_outlined),
              size: 16, color: bad ? HZ.danger : (done ? HZ.success : HZ.muted)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              bad
                  ? error
                  : done
                      ? 'اكتملت $total كلمة — اضغط للاسترجاع والتحقّق'
                      : 'أُدخلت $filled من $total · الكلمات تُطابق قائمة خزنة',
              style: HZ.sans(
                  size: 12, c: bad ? HZ.danger : (done ? HZ.success : HZ.muted)),
            ),
          ),
        ],
      ),
    );
  }
}
