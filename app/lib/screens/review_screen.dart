import 'package:flutter/material.dart';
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
        // العناوين + QR
        ClayCard(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              for (final acc in card.accounts) ...[
                _AddressRow(acc: acc),
                if (acc != card.accounts.last) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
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

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.acc});
  final DerivedAccount acc;

  @override
  Widget build(BuildContext context) {
    final isBtc = acc.network == HirzNetwork.bitcoin;
    final qrData = isBtc ? 'bitcoin:${acc.address}' : 'ethereum:${acc.address}';
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
            boxShadow: HZ.raisedSm,
          ),
          child: QrImageView(
            data: qrData,
            size: 46,
            padding: EdgeInsets.zero,
            backgroundColor: Colors.white,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(isBtc ? '₿ بتكوين' : '⬡ EVM / Base',
                      style: HZ.sans(size: 11, w: FontWeight.w600, c: HZ.muted)),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: HZ.cream,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: HZ.raisedSm,
                    ),
                    child: Text(isBtc ? "m/84'" : "m/44'/60'",
                        style: HZ.mono(size: 9, c: HZ.goldDeep)),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                _short(acc.address),
                style: HZ.mono(size: 11, c: HZ.ink),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _short(String a) =>
      a.length > 22 ? '${a.substring(0, 14)}…${a.substring(a.length - 6)}' : a;
}
