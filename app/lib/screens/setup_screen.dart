import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/session.dart';
import '../widgets/step_bar.dart';
import 'entropy_screen.dart';

/// شاشة الإعداد — عدد المحافظ، طول العبارة، كلمة السرّ.
class SetupScreen extends ConsumerWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cfg = ref.watch(setupProvider);
    final ctrl = ref.read(setupProvider.notifier);

    return Scaffold(
      appBar: _bar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepBar(total: 5, active: 2),
              Text('الإعداد', style: HZ.serif(size: 27)),
              const SizedBox(height: 3),
              Text('اختر ما تريد توليده. يمكنك تسمية كل محفظة.',
                  style: HZ.sans(size: 13, c: HZ.muted)),
              const SizedBox(height: 16),

              // عدد المحافظ
              ClayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('عدد المحافظ', style: HZ.sans(size: 14)),
                        Text('1–7', style: HZ.mono(size: 13, c: HZ.muted)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _Stepper(
                      value: cfg.walletCount,
                      onDec: () => ctrl.setWalletCount(cfg.walletCount - 1),
                      onInc: () => ctrl.setWalletCount(cfg.walletCount + 1),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 13),

              // طول العبارة
              ClayCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('طول عبارة الاسترجاع', style: HZ.sans(size: 14)),
                    const SizedBox(height: 12),
                    _Segmented(
                      options: const ['١٢ كلمة', '٢٤ كلمة'],
                      selected: cfg.words == 24 ? 1 : 0,
                      onSelect: (i) => ctrl.setWords(i == 1 ? 24 : 12),
                    ),
                    const SizedBox(height: 10),
                    Text('١٢ كلمة كافية وآمنة. ٢٤ للحد الأقصى.',
                        style: HZ.sans(size: 11, c: HZ.muted)),
                  ],
                ),
              ),

              // كلمة السرّ الإضافية
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 2),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('كلمة سرّ إضافية', style: HZ.sans(size: 14, w: FontWeight.w600)),
                        Text('متقدّم — تُطبع منفصلة', style: HZ.sans(size: 11, c: HZ.muted)),
                      ],
                    ),
                    _Switch(
                      on: cfg.passphraseEnabled,
                      onTap: () => ctrl.togglePassphrase(!cfg.passphraseEnabled),
                    ),
                  ],
                ),
              ),
              // حقل الإدخال يظهر عند التفعيل
              if (cfg.passphraseEnabled)
                ClayCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClayInset(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: TextField(
                          onChanged: ctrl.setPassphrase,
                          autocorrect: false,
                          enableSuggestions: false,
                          textCapitalization: TextCapitalization.none,
                          style: HZ.mono(size: 15),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'اكتب كلمة السرّ الإضافية',
                            hintStyle: HZ.sans(size: 13, c: HZ.faint),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '⚠ تُنشئ محفظة مختلفة تماماً. نسيانها = ضياع كامل بلا استرجاع. '
                        'احفظها في مكان مختلف عن الكلمات.',
                        style: HZ.sans(size: 11, c: HZ.danger),
                      ),
                    ],
                  ),
                ),

              const Spacer(),
              GoldButton(
                label: 'التالي',
                icon: Icons.arrow_back,
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => const EntropyScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static AppBar _bar(BuildContext context) => AppBar(
        backgroundColor: HZ.cream,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: HZ.ink), // رجوع في RTL
          onPressed: () => Navigator.pop(context),
        ),
      );
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onDec, required this.onInc});
  final int value;
  final VoidCallback onDec, onInc;

  @override
  Widget build(BuildContext context) {
    return ClayInset(
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          _btn('−', onDec),
          Expanded(
            child: Center(
              child: Text(_ar(value), style: HZ.mono(size: 22, w: FontWeight.w700)),
            ),
          ),
          _btn('+', onInc),
        ],
      ),
    );
  }

  Widget _btn(String s, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 48,
          child: Center(child: Text(s, style: HZ.mono(size: 22, c: HZ.goldDeep))),
        ),
      );

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.options, required this.selected, required this.onSelect});
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return ClayInset(
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: Container(
                  margin: EdgeInsets.only(right: i == 0 ? 3 : 0, left: i == 0 ? 0 : 3),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: i == selected
                      ? BoxDecoration(
                          color: HZ.cream,
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: HZ.raisedSm,
                        )
                      : null,
                  child: Center(
                    child: Text(options[i],
                        style: HZ.mono(
                            size: 15,
                            w: i == selected ? FontWeight.w700 : FontWeight.w400,
                            c: i == selected ? HZ.goldDeep : HZ.muted)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 27,
        decoration: BoxDecoration(
          gradient: on ? HZ.goldGradient : null,
          color: on ? null : HZ.cream,
          borderRadius: BorderRadius.circular(20),
          boxShadow: HZ.raisedSm,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: on ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            width: 21,
            height: 21,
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
