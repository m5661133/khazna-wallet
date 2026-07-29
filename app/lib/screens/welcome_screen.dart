import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/connectivity.dart';
import '../widgets/hirz_logo.dart';
import 'setup_screen.dart';
import 'recovery_screen.dart';

/// شاشة الاستقبال — حالة العزل + الدخول لإنشاء أو استرجاع.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _IsolationBadge(),
              const Spacer(flex: 2),
              const Center(child: HirzLogo(size: 84)),
              const SizedBox(height: 18),
              Center(child: Text('حِرز', style: HZ.serif(size: 34))),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'تولِّد مفاتيح تتحكّم بمالك، هنا على جهازك وحده. لا تُحفَظ ولا تُرسَل.',
                  textAlign: TextAlign.center,
                  style: HZ.sans(size: 13, c: HZ.muted),
                ),
              ),
              const SizedBox(height: 22),
              ClayCard(
                child: Column(
                  children: const [
                    _GuaranteeRow(icon: '🔒', label: 'لا تخزين', state: 'مضمون'),
                    SizedBox(height: 11),
                    _GuaranteeRow(icon: '🌐', label: 'لا اتصال شبكي', state: 'مضمون'),
                    SizedBox(height: 11),
                    _GuaranteeRow(icon: '🖨️', label: 'طباعة أوفلاين', state: 'جاهز'),
                  ],
                ),
              ),
              const Spacer(flex: 3),
              GoldButton(
                label: 'أنشئ محفظة جديدة',
                imageAsset: 'assets/icons/opt_create.png',
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const SetupScreen())),
              ),
              const SizedBox(height: 10),
              GhostButton(
                label: 'استرجاع محفظة موجودة',
                imageAsset: 'assets/icons/opt_recover.png',
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const RecoveryScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IsolationBadge extends ConsumerWidget {
  const _IsolationBadge();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iso = ref.watch(isolationProvider);
    // أثناء الفحص نتحفّظ ونعرض «متصل» (الأسوأ) حتى نتأكّد من العزل.
    final isolated = iso.valueOrNull ?? false;
    final color = isolated ? HZ.success : HZ.amber;
    return ClayInset(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isolated ? Icons.check_circle_outline : Icons.wifi_tethering,
              size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            isolated
                ? 'الجهاز معزول — لا اتصال بالإنترنت'
                : 'تحذير: الجهاز متصل — يُفضّل فصل الإنترنت',
            style: HZ.mono(size: 12, c: color),
          ),
        ],
      ),
    );
  }
}

class _GuaranteeRow extends StatelessWidget {
  const _GuaranteeRow({required this.icon, required this.label, required this.state});
  final String icon, label, state;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('$icon  $label', style: HZ.sans(size: 13, c: HZ.muted)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            color: HZ.cream,
            borderRadius: BorderRadius.circular(7),
            boxShadow: HZ.raisedSm,
          ),
          child: Text(state, style: HZ.mono(size: 10, c: HZ.success)),
        ),
      ],
    );
  }
}
