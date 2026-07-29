import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hirz_core/hirz_core.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../data/card_pdf.dart';
import '../data/khazna.dart';
import '../state/session.dart';
import '../widgets/step_bar.dart';
import 'verify_screen.dart';

/// شاشة المراجعة — تصفّح المحافظ المولّدة، عرض الكلمات (إنجليزي + عربي خزنة)
/// والعناوين وأكواد QR، مع حذف وطباعة.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  final _page = PageController();

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(walletSessionProvider);
    if (cards.isEmpty) {
      return const Scaffold(body: Center(child: Text('لا محافظ')));
    }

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
              const StepBar(total: 5, active: 4),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: cards.length,
                  itemBuilder: (_, i) => SingleChildScrollView(
                    child: _WalletView(card: cards[i], index: i, total: cards.length),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GoldButton(
                label: '🖨️  طباعة / مشاركة PDF',
                onTap: () async {
                  try {
                    await sharePrintPdf(cards);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('تعذّرت الطباعة: $e')));
                    }
                  }
                },
              ),
              const SizedBox(height: 8),
              GhostButton(
                label: 'تحقّق من نسختي',
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const VerifyScreen())),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletView extends StatelessWidget {
  const _WalletView({required this.card, required this.index, required this.total});
  final WalletCard card;
  final int index, total;

  @override
  Widget build(BuildContext context) {
    final words = card.mnemonic.split(' ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(card.label, style: HZ.serif(size: 21, c: HZ.goldDeep)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: HZ.cream,
                borderRadius: BorderRadius.circular(8),
                boxShadow: HZ.raisedSm,
              ),
              child: Text('محفظة ${_ar(index + 1)} / ${_ar(total)}',
                  style: HZ.mono(size: 11, c: HZ.muted)),
            ),
          ],
        ),
        const SizedBox(height: 13),
        // شبكة الكلمات — إنجليزي + عربي (خزنة)
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 7,
            crossAxisSpacing: 7,
            mainAxisExtent: 40,
          ),
          itemCount: words.length,
          itemBuilder: (_, i) => _WordCell(n: i + 1, en: words[i]),
        ),
        const SizedBox(height: 12),
        // باركود عبارة الاسترجاع كاملة
        ClayCard(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              _QrTile(data: card.mnemonic),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('باركود عبارة الاسترجاع',
                        style: HZ.sans(size: 13, w: FontWeight.w700, c: HZ.goldDeep)),
                    const SizedBox(height: 3),
                    Text('امسحه لاسترجاع الكلمات الـ${words.length} كاملة',
                        style: HZ.sans(size: 11, c: HZ.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // لكل شبكة: عنوان التحويل + المفتاح الخاص (كلاهما بباركود)
        for (final acc in card.accounts) ...[
          _NetworkBlock(acc: acc),
          const SizedBox(height: 10),
        ],
        // كلمة السرّ الإضافية (إن وُجدت) — قسم منفصل بتحذير
        if (card.passphrase != null) _PassphraseCard(passphrase: card.passphrase!),
      ],
    );
  }

  static String _ar(int n) =>
      n.toString().replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);
}

class _WordCell extends StatelessWidget {
  const _WordCell({required this.n, required this.en});
  final int n;
  final String en;

  @override
  Widget build(BuildContext context) {
    final ar = Khazna.instance.arabicForEnglish(en);
    return ClayInset(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 18,
            child: Text('$n', style: HZ.mono(size: 10, w: FontWeight.w700, c: HZ.goldDeep)),
          ),
          Text(en, style: HZ.mono(size: 12.5)),
          const Spacer(),
          if (ar != null)
            Text(ar, style: HZ.sans(size: 12, c: HZ.muted)),
        ],
      ),
    );
  }
}

/// بطاقة كلمة السرّ الإضافية — قسم منفصل بتحذير «احفظها في مكان مختلف».
class _PassphraseCard extends StatelessWidget {
  const _PassphraseCard({required this.passphrase});
  final String passphrase;

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.key_outlined, size: 16, color: HZ.danger),
              const SizedBox(width: 7),
              Text('كلمة السرّ الإضافية',
                  style: HZ.sans(size: 13, w: FontWeight.w700, c: HZ.danger)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _QrTile(data: passphrase, size: 44),
              const SizedBox(width: 11),
              Expanded(
                child: Text(passphrase, style: HZ.mono(size: 13, c: HZ.ink)),
              ),
              const SizedBox(width: 8),
              _CopyBtn(value: passphrase, danger: true),
            ],
          ),
          const SizedBox(height: 8),
          Text('✂ احفظها في مكان مختلف عن الكلمات — من يجدها مع الكلمات يملك المال.',
              style: HZ.sans(size: 11, c: HZ.muted)),
        ],
      ),
    );
  }
}

/// مربّع QR أبيض صغير.
class _QrTile extends StatelessWidget {
  const _QrTile({required this.data, this.size = 52});
  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        boxShadow: HZ.raisedSm,
      ),
      child: QrImageView(
        data: data,
        size: size,
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white,
      ),
    );
  }
}

/// صندوق شبكة — عنوان التحويل والمفتاح الخاص، كلاهما بباركود.
class _NetworkBlock extends StatelessWidget {
  const _NetworkBlock({required this.acc});
  final DerivedAccount acc;

  @override
  Widget build(BuildContext context) {
    final isBtc = acc.network == HirzNetwork.bitcoin;
    final title = isBtc ? 'بتكوين' : 'EVM / Base';
    final addrQr = isBtc ? 'bitcoin:${acc.address}' : 'ethereum:${acc.address}';
    return ClayCard(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('${isBtc ? '₿' : '⬡'}  $title',
                  style: HZ.sans(size: 13, w: FontWeight.w700, c: HZ.goldDeep)),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: HZ.cream,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: HZ.raisedSm,
                ),
                child: Text(acc.derivationPath, style: HZ.mono(size: 9, c: HZ.muted)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // باركودان جنباً لجنب (استلام · مفتاح) لمنع تداخل المسح
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _KeyCol(
                  label: 'عنوان التحويل\n(للاستقبال)',
                  value: acc.address,
                  qrData: addrQr,
                  danger: false,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _KeyCol(
                  label: 'المفتاح الخاص\n(لا تشاركه)',
                  value: acc.privateKey,
                  qrData: acc.privateKey,
                  danger: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          // تحذير: المفتاح الخاص = مفتاح الخزنة
          ClayInset(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 15, color: HZ.danger),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'المفتاح الخاص هو مفتاح الخزنة — إذا ضاع أو سُرق، ضاعت فلوسك. '
                    'لا تشاركه، ولا تصوّره، ولا ترفعه على الإنترنت.',
                    style: HZ.sans(size: 11, c: const Color(0xFFB85049)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// عمود عنوان/مفتاح — QR فوق التسمية فوق القيمة المختصرة (للتجاور الأفقي).
class _KeyCol extends StatelessWidget {
  const _KeyCol({
    required this.label,
    required this.value,
    required this.qrData,
    required this.danger,
  });
  final String label, value, qrData;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _QrTile(data: qrData, size: 60),
        const SizedBox(height: 6),
        Text(label,
            textAlign: TextAlign.center,
            style: HZ.sans(size: 10.5, w: FontWeight.w600, c: danger ? HZ.danger : HZ.muted)),
        const SizedBox(height: 3),
        Text(_short(value), style: HZ.mono(size: 10, c: HZ.ink), textAlign: TextAlign.center),
        const SizedBox(height: 5),
        _CopyBtn(value: value, danger: danger),
      ],
    );
  }

  static String _short(String a) =>
      a.length > 16 ? '${a.substring(0, 9)}…${a.substring(a.length - 5)}' : a;
}

/// زر نسخ القيمة كاملة إلى الحافظة، مع تأكيد. للمفتاح الخاص يضيف تنبيه أمان.
class _CopyBtn extends StatelessWidget {
  const _CopyBtn({required this.value, required this.danger});
  final String value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: value));
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            backgroundColor: HZ.ink,
            content: Text(
              danger
                  ? 'نُسخ المفتاح الخاص ✓  امسح الحافظة بعد اللصق'
                  : 'نُسخ العنوان ✓',
              style: HZ.sans(size: 12.5, c: Colors.white),
            ),
          ));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: HZ.cream,
          borderRadius: BorderRadius.circular(9),
          boxShadow: HZ.raisedSm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.copy_rounded, size: 12, color: danger ? HZ.danger : HZ.goldDeep),
            const SizedBox(width: 5),
            Text('نسخ',
                style: HZ.sans(
                    size: 11, w: FontWeight.w700, c: danger ? HZ.danger : HZ.goldDeep)),
          ],
        ),
      ),
    );
  }
}
