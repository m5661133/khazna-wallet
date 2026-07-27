import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hirz_core/hirz_core.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../data/khazna.dart';
import '../state/session.dart';
import 'clear_session.dart';

/// شاشة التحقّق (اختيارية) — تسأل عن ٣ كلمات عشوائية لتأكيد صحة النسخ.
/// يكتب المستخدم بالعربي أو الإنجليزي مع تخمين، وتظهر «صح ✓» أو «غلط ✗».
/// لا علاقة لها بالحذف — اختيارية بالكامل.
class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key});

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  final _svc = VerificationService();
  final _input = TextEditingController();
  bool _arabic = true;
  late List<int> _asks; // فهارس الكلمات المطلوبة
  int _step = 0;
  int _correct = 0;
  int? _result; // null=لم يُتحقّق · 1=صح · 0=غلط

  Khazna get _kh => Khazna.instance;

  @override
  void initState() {
    super.initState();
    final cards = ref.read(walletSessionProvider);
    final words = cards.isNotEmpty ? cards.first.mnemonic.split(' ').length : 12;
    _asks = _svc.pickIndices(words, 3);
  }

  List<String> get _suggestions => _kh.suggest(_input.text, arabic: _arabic, limit: 3);

  /// الكلمة الصحيحة المتوقّعة (باللغة المختارة) للسؤال الحالي.
  String _expected(String mnemonic) {
    final en = mnemonic.split(' ')[_asks[_step]];
    return _arabic ? (_kh.arabicForEnglish(en) ?? en) : en;
  }

  void _pick(String word) {
    _input.text = word;
    _check();
  }

  void _check() {
    final card = ref.read(walletSessionProvider).first;
    final answer = _input.text.trim();
    if (answer.isEmpty) return;
    final ok = answer.toLowerCase() == _expected(card.mnemonic).toLowerCase();
    setState(() {
      _result = ok ? 1 : 0;
      if (ok) {
        _correct++;
        Future.delayed(const Duration(milliseconds: 650), _advance);
      }
    });
  }

  void _advance() {
    if (!mounted) return;
    setState(() {
      _input.clear();
      _result = null;
      if (_step < _asks.length - 1) {
        _step++;
      } else {
        // اكتمل — نجاح
        _step = _asks.length;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(walletSessionProvider);
    if (cards.isEmpty) return const Scaffold(body: SizedBox());
    final card = cards.first;
    final done = _step >= _asks.length;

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
              Text('تأكّد من نسختك', style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text('اختياري لكن موصى به — اكتب الكلمات المطلوبة قبل إرسال أي مال.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 16),
              if (done)
                _SuccessCard(label: card.label)
              else
                Expanded(child: _quiz(card)),
              const SizedBox(height: 12),
              if (done)
                GoldButton(
                  label: 'تمّ — عد للمراجعة',
                  onTap: () => Navigator.pop(context),
                )
              else
                GhostButton(
                  label: 'تخطّي — سأتحقّق لاحقاً',
                  onTap: () => showClearSessionSheet(context, ref, verified: false),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quiz(WalletCard card) {
    final askNum = _asks[_step] + 1;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // التقدّم + مبدّل اللغة
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                    color: HZ.cream, borderRadius: BorderRadius.circular(12), boxShadow: HZ.raisedSm),
                child: Text('${_ar(_correct)} / ${_ar(_asks.length)}',
                    style: HZ.mono(size: 14, w: FontWeight.w700, c: HZ.success)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _LangToggle(
                  arabic: _arabic,
                  onChange: (v) => setState(() {
                    _arabic = v;
                    _input.clear();
                    _result = null;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClayCard(
            padding: const EdgeInsets.all(22),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                    color: HZ.cream, borderRadius: BorderRadius.circular(7), boxShadow: HZ.raisedSm),
                child: Text('محفظة «${card.label}»', style: HZ.mono(size: 10, c: HZ.goldDeep)),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'ما الكلمة رقم ', style: HZ.serif(size: 24)),
                  TextSpan(text: _ar(askNum), style: HZ.serif(size: 24, c: HZ.goldDeep)),
                  TextSpan(text: '؟', style: HZ.serif(size: 24)),
                ]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ClayInset(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                glow: true,
                child: TextField(
                  controller: _input,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  autocorrect: false,
                  enableSuggestions: false,
                  textCapitalization: TextCapitalization.none,
                  keyboardType: _arabic ? TextInputType.text : TextInputType.visiblePassword,
                  onChanged: (_) => setState(() => _result = null),
                  onSubmitted: (_) => _check(),
                  style: _arabic ? HZ.sans(size: 17) : HZ.mono(size: 17),
                  decoration: const InputDecoration(border: InputBorder.none, hintText: '…'),
                ),
              ),
              // نتيجة صح/غلط
              if (_result != null) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_result == 1 ? Icons.check_circle : Icons.cancel,
                        size: 20, color: _result == 1 ? HZ.success : HZ.danger),
                    const SizedBox(width: 7),
                    Text(_result == 1 ? 'صح' : 'غلط — راجع بطاقتك',
                        style: HZ.serif(size: 18, c: _result == 1 ? HZ.success : HZ.danger)),
                  ],
                ),
              ],
            ]),
          ),
          const SizedBox(height: 12),
          // شريط التخمين
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                Expanded(
                  child: i < _suggestions.length
                      ? _Suggest(
                          word: _suggestions[i],
                          arabic: _arabic,
                          onTap: () => _pick(_suggestions[i]),
                        )
                      : const SizedBox(),
                ),
                if (i < 2) const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          GoldButton(label: 'تحقّق', onTap: _check),
        ],
      ),
    );
  }

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                  color: HZ.cream, borderRadius: BorderRadius.circular(22), boxShadow: HZ.raised),
              child: const Icon(Icons.verified, color: HZ.success, size: 38),
            ),
            const SizedBox(height: 16),
            Text('نسختك صحيحة ✓', style: HZ.serif(size: 24, c: HZ.success)),
            const SizedBox(height: 6),
            Text('تطابقت كلمات محفظة «$label». احفظ بطاقتك في مكان آمن.',
                style: HZ.sans(size: 13, c: HZ.muted), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _LangToggle extends StatelessWidget {
  const _LangToggle({required this.arabic, required this.onChange});
  final bool arabic;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    return ClayInset(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          Expanded(child: _seg('أكتب بالعربي', arabic, () => onChange(true))),
          const SizedBox(width: 5),
          Expanded(child: _seg('English', !arabic, () => onChange(false))),
        ],
      ),
    );
  }

  Widget _seg(String s, bool on, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: on
              ? BoxDecoration(
                  color: HZ.cream, borderRadius: BorderRadius.circular(10), boxShadow: HZ.raisedSm)
              : null,
          alignment: Alignment.center,
          child: Text(s, style: HZ.sans(size: 13, w: FontWeight.w600, c: on ? HZ.goldDeep : HZ.muted)),
        ),
      );
}

class _Suggest extends StatelessWidget {
  const _Suggest({required this.word, required this.arabic, required this.onTap});
  final String word;
  final bool arabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
        decoration: BoxDecoration(
            color: HZ.cream, borderRadius: BorderRadius.circular(12), boxShadow: HZ.raisedSm),
        alignment: Alignment.center,
        child: Text(word,
            style: (arabic ? HZ.sans(size: 13) : HZ.mono(size: 13)).copyWith(color: HZ.ink),
            overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
