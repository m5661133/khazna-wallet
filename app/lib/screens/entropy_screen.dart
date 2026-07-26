import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/session.dart';
import '../widgets/step_bar.dart';
import 'coin_toss_screen.dart';
import 'review_screen.dart';

/// شاشة مصدر العشوائية — النظام (افتراضي) / القرعة / وضع محترف.
class EntropyScreen extends ConsumerStatefulWidget {
  const EntropyScreen({super.key});

  @override
  ConsumerState<EntropyScreen> createState() => _EntropyScreenState();
}

class _EntropyScreenState extends ConsumerState<EntropyScreen> {
  int _selected = 0; // 0=النظام · 1=القرعة

  void _proceed() {
    if (_selected == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CoinTossScreen()));
      return;
    }
    // النظام: توليد مباشر
    final cfg = ref.read(setupProvider);
    ref.read(walletSessionProvider.notifier).generate(count: cfg.walletCount, words: cfg.words);
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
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
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepBar(total: 5, active: 3),
              Text('مصدر العشوائية', style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text('افتراضياً من مولّد الجهاز الآمن. تقدر تضيف عشوائيتك.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 16),

              _Option(
                icon: '✓',
                title: 'عشوائية النظام',
                badge: 'افتراضي',
                body: 'مولّد آمن مدمج. لا يحتاج أي خطوة منك.',
                selected: _selected == 0,
                onTap: () => setState(() => _selected = 0),
              ),
              _Option(
                icon: '🪙',
                title: 'القرعة — أضِف عشوائيتك',
                body: 'ارمِ عملة معدنية؛ تُمزَج مع النظام فتزيد الأمان ولا تُضعفه. (بديل النرد)',
                selected: _selected == 1,
                onTap: () => setState(() => _selected = 1),
              ),
              const _Option(
                icon: '⚙️',
                title: 'وضع محترف — اختيار الكلمات يدوياً 🔒',
                warn:
                    'اختيار كلمات سهلة التوقّع من أشهر أسباب سرقة المال. عقلك ليس عشوائياً — ما يخطر ببالك يخطر ببال غيرك.',
                soon: true,
              ),

              const Spacer(),
              GoldButton(
                label: _selected == 1 ? 'ابدأ القرعة' : 'ولِّد المحافظ',
                icon: Icons.arrow_back,
                onTap: _proceed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.title,
    this.body,
    this.badge,
    this.warn,
    this.selected = false,
    this.soon = false,
    this.onTap,
  });

  final String icon, title;
  final String? body, badge, warn;
  final bool selected, soon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: HZ.cream,
          borderRadius: BorderRadius.circular(18),
          boxShadow: selected ? HZ.raised : HZ.raisedSm,
          border: selected ? Border.all(color: HZ.gold.withValues(alpha: 0.5), width: 1.5) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: HZ.cream,
                borderRadius: BorderRadius.circular(12),
                boxShadow: HZ.raisedSm,
              ),
              alignment: Alignment.center,
              child: Text(icon, style: const TextStyle(fontSize: 17)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(child: Text(title, style: HZ.sans(size: 15, w: FontWeight.w700))),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        _chip(badge!, HZ.success),
                      ],
                      if (soon) ...[
                        const SizedBox(width: 8),
                        _chip('قريباً', HZ.muted),
                      ],
                    ],
                  ),
                  if (body != null) ...[
                    const SizedBox(height: 3),
                    Text(body!, style: HZ.sans(size: 12, c: HZ.muted)),
                  ],
                  if (warn != null) ...[
                    const SizedBox(height: 8),
                    ClayInset(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                      child: Text(warn!, style: HZ.sans(size: 11.5, c: const Color(0xFFB85049))),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String s, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: HZ.cream,
          borderRadius: BorderRadius.circular(7),
          boxShadow: HZ.raisedSm,
        ),
        child: Text(s, style: HZ.mono(size: 9, c: c)),
      );
}
