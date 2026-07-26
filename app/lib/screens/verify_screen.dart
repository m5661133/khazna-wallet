import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hirz_core/hirz_core.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/session.dart';
import 'clear_session.dart';

/// شاشة التحقّق (اختيارية) — تسأل عن كلمات عشوائية من المحفظة لتأكيد صحة النسخ.
class VerifyScreen extends ConsumerStatefulWidget {
  const VerifyScreen({super.key});

  @override
  ConsumerState<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends ConsumerState<VerifyScreen> {
  final _svc = VerificationService();
  final _input = TextEditingController();
  late List<int> _asks; // فهارس الكلمات المطلوبة
  int _step = 0;
  int _correct = 0;
  String _feedback = '';

  @override
  void initState() {
    super.initState();
    final cards = ref.read(walletSessionProvider);
    final words = cards.isNotEmpty ? cards.first.mnemonic.split(' ').length : 12;
    _asks = _svc.pickIndices(words, 3);
  }

  void _check() {
    final card = ref.read(walletSessionProvider).first;
    final idx = _asks[_step];
    final ok = _svc.checkAnswer(card.mnemonic, idx, _input.text);
    setState(() {
      if (ok) {
        _correct++;
        _feedback = '';
        _input.clear();
        if (_step < _asks.length - 1) {
          _step++;
        } else {
          _done();
        }
      } else {
        _feedback = 'لا تطابق — راجع بطاقتك';
      }
    });
  }

  void _done() {
    showClearSessionSheet(context, ref, verified: true);
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(walletSessionProvider);
    if (cards.isEmpty) return const Scaffold(body: SizedBox());
    final card = cards.first;
    final askNum = _asks[_step] + 1;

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
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تأكّد من نسختك', style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text('يُفضّل اختبار كلماتك قبل إرسال أي مال — يمنع أشهر سبب للضياع: بطاقة مكتوبة خطأ.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 16),
              ClayCard(
                padding: const EdgeInsets.all(22),
                child: Column(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                        color: HZ.cream,
                        borderRadius: BorderRadius.circular(7),
                        boxShadow: HZ.raisedSm),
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
                      onSubmitted: (_) => _check(),
                      style: HZ.mono(size: 17),
                      decoration: const InputDecoration(
                          border: InputBorder.none, hintText: '…'),
                    ),
                  ),
                  if (_feedback.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(_feedback, style: HZ.sans(size: 12, c: HZ.danger)),
                  ],
                ]),
              ),
              const SizedBox(height: 14),
              ClayCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('التقدّم', style: HZ.sans(size: 13, c: HZ.muted)),
                    Text('${_ar(_correct)} / ${_ar(_asks.length)}',
                        style: HZ.mono(size: 12, c: HZ.success)),
                  ],
                ),
              ),
              const Spacer(),
              GoldButton(label: 'تحقّق', onTap: _check),
              const SizedBox(height: 10),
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

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}
