import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/session.dart';
import 'review_screen.dart';

/// شاشة القرعة — بديل النرد (بلا حرج شرعي).
/// يجمع المستخدم رميات عملة (صورة/كتابة) كبتات؛ تُمزَج مع عشوائية النظام
/// إجبارياً داخل النواة فتزيد الأمان ولا تُضعفه.
class CoinTossScreen extends ConsumerStatefulWidget {
  const CoinTossScreen({super.key});

  static const target = 128; // 128 بت = 16 بايت، كافٍ ويُمزَج مع النظام

  @override
  ConsumerState<CoinTossScreen> createState() => _CoinTossScreenState();
}

class _CoinTossScreenState extends ConsumerState<CoinTossScreen> {
  final List<bool> _bits = []; // true=صورة(1) · false=كتابة(0)

  bool get _done => _bits.length >= CoinTossScreen.target;

  void _toss(bool heads) {
    if (_done) return;
    setState(() => _bits.add(heads));
  }

  void _undo() {
    if (_bits.isEmpty) return;
    setState(() => _bits.removeLast());
  }

  List<int> _toBytes() {
    final out = <int>[];
    for (var i = 0; i < _bits.length; i += 8) {
      var b = 0;
      for (var j = 0; j < 8 && i + j < _bits.length; j++) {
        if (_bits[i + j]) b |= 1 << (7 - j);
      }
      out.add(b);
    }
    return out;
  }

  void _generate() {
    final cfg = ref.read(setupProvider);
    ref.read(walletSessionProvider.notifier).generate(
          count: cfg.walletCount,
          words: cfg.words,
          userEntropy: _toBytes(),
          passphrase: cfg.effectivePassphrase,
        );
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final progress = _bits.length / CoinTossScreen.target;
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
              Text('القرعة', style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text('ارمِ عملة معدنية وأدخِل النتيجة. عشوائيتك تُمزَج مع النظام فتزيد الأمان.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 18),

              // العدّاد + شريط التقدّم
              ClayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('التقدّم', style: HZ.sans(size: 13, c: HZ.muted)),
                        Text('${_ar(_bits.length)} / ${_ar(CoinTossScreen.target)}',
                            style: HZ.mono(size: 14, w: FontWeight.w700, c: HZ.goldDeep)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClayInset(
                      padding: const EdgeInsets.all(4),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0, 1),
                          minHeight: 10,
                          backgroundColor: Colors.transparent,
                          valueColor: const AlwaysStoppedAnimation(HZ.gold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // شريط البتات المجمّعة
              Expanded(
                child: ClayInset(
                  padding: const EdgeInsets.all(12),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final b in _bits)
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: b ? HZ.gold : HZ.cream2,
                              borderRadius: BorderRadius.circular(5),
                              boxShadow: HZ.raisedSm,
                            ),
                            alignment: Alignment.center,
                            child: Text(b ? '١' : '٠',
                                style: HZ.mono(
                                    size: 9,
                                    c: b ? const Color(0xFF3A2E08) : HZ.muted)),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (!_done)
                Row(
                  children: [
                    Expanded(
                        child: _TossBtn(
                            image: 'assets/icons/coin_sura.png',
                            label: 'صورة',
                            sub: '(١)',
                            onTap: () => _toss(true))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: _TossBtn(
                            image: 'assets/icons/coin_kataba.png',
                            label: 'كتابة',
                            sub: '(٠)',
                            onTap: () => _toss(false))),
                  ],
                ),
              const SizedBox(height: 10),
              if (_done)
                GoldButton(label: 'ولِّد المحافظ', icon: Icons.arrow_back, onTap: _generate)
              else
                GhostButton(label: 'تراجع عن آخر رمية', onTap: _undo),
            ],
          ),
        ),
      ),
    );
  }

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

class _TossBtn extends StatelessWidget {
  const _TossBtn(
      {required this.image, required this.label, required this.sub, required this.onTap});
  final String image, label, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: HZ.cream,
          borderRadius: BorderRadius.circular(18),
          boxShadow: HZ.raised,
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(image, width: 72, height: 72, fit: BoxFit.cover),
            ),
            const SizedBox(height: 8),
            Text('$label $sub',
                style: HZ.serif(size: 17, c: HZ.goldDeep)),
          ],
        ),
      ),
    );
  }
}
