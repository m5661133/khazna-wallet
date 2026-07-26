import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hirz_core/hirz_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'khazna.dart';

/// يبني مستند PDF لبطاقات المحافظ — **بطاقتان في صفحة A4**.
/// كل بطاقة: الاسم، الكلمات (إنجليزي + عربي خزنة)، عنوانا الشبكتين مع QR،
/// قسم قصّ لكلمة السرّ، وتحذير أمان. خط أحادي المسافة يميّز 0/O و 1/l.
Future<Uint8List> buildWalletsPdf(List<WalletCard> cards) async {
  final doc = pw.Document(title: 'حِرز — بطاقات المحافظ');

  // خطوط مضمّنة (بلا أي جلب شبكي — وعد العزل):
  // العربية عبر Amiri المضمّن، واللاتيني/التقني عبر Courier المدمج في pdf.
  final amiriBold =
      pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  final ar = pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  final mono = pw.Font.courier();

  const gold = PdfColor.fromInt(0xFFB8912B);
  const ink = PdfColor.fromInt(0xFF1A1A1A);
  const line = PdfColor.fromInt(0xFFE0D6BE);
  const red = PdfColor.fromInt(0xFFB0453E);

  pw.Widget wordCell(int n, String en) {
    final arWord = Khazna.instance.arabicForEnglish(en) ?? '';
    return pw.Expanded(
      child: pw.Container(
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: const PdfColor.fromInt(0xFFF0EAD8)),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        margin: const pw.EdgeInsets.all(2),
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        child: pw.Row(children: [
          pw.Text('$n', style: pw.TextStyle(font: mono, fontSize: 7, color: gold)),
          pw.SizedBox(width: 4),
          pw.Text(en, style: pw.TextStyle(font: mono, fontSize: 8, color: ink)),
          pw.Spacer(),
          pw.Text(arWord,
              style: pw.TextStyle(font: ar, fontSize: 8, color: const PdfColor.fromInt(0xFF6B6B6B)),
              textDirection: pw.TextDirection.rtl),
        ]),
      ),
    );
  }

  // شبكة الكلمات كصفوف يدوية (3 أعمدة) — pw.GridView لا يُرسَم داخل Column.
  pw.Widget wordsGrid(List<String> words) {
    final rows = <pw.Widget>[];
    for (var r = 0; r * 3 < words.length; r++) {
      rows.add(pw.Row(children: [
        for (var c = 0; c < 3; c++)
          if (r * 3 + c < words.length)
            wordCell(r * 3 + c + 1, words[r * 3 + c])
          else
            pw.Expanded(child: pw.SizedBox()),
      ]));
    }
    return pw.Column(children: rows);
  }

  pw.Widget addrRow(DerivedAccount acc) {
    final isBtc = acc.network == HirzNetwork.bitcoin;
    final label = isBtc ? 'عنوان بتكوين' : 'عنوان EVM / Base';
    final qr = isBtc ? 'bitcoin:${acc.address}' : 'ethereum:${acc.address}';
    return pw.Container(
      decoration: const pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: line))),
      padding: const pw.EdgeInsets.only(top: 6),
      margin: const pw.EdgeInsets.only(top: 6),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: qr,
          width: 46,
          height: 46,
        ),
        pw.SizedBox(width: 8),
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('$label — ${acc.derivationPath}',
                style: pw.TextStyle(font: amiriBold, fontSize: 8, color: gold),
                textDirection: pw.TextDirection.rtl),
            pw.SizedBox(height: 2),
            pw.Text(acc.address,
                style: pw.TextStyle(font: mono, fontSize: 7.5, color: ink)),
          ]),
        ),
      ]),
    );
  }

  pw.Widget card(WalletCard c, int index) {
    final words = c.mnemonic.split(' ');
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: line, width: 1.5),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        // رأس البطاقة
        pw.Container(
          decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: line))),
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            pw.Text(c.label,
                style: pw.TextStyle(font: amiriBold, fontSize: 15, color: const PdfColor.fromInt(0xFF8A6A2E)),
                textDirection: pw.TextDirection.rtl),
            pw.Text('حِرز · HIRZ · محفظة ${index + 1}',
                style: pw.TextStyle(font: amiriBold, fontSize: 10, color: gold),
                textDirection: pw.TextDirection.rtl),
          ]),
        ),
        pw.SizedBox(height: 10),
        wordsGrid(words),
        pw.SizedBox(height: 8),
        for (final acc in c.accounts) addrRow(acc),
        // قسم القصّ لكلمة السرّ
        if (c.passphrase != null) ...[
          pw.SizedBox(height: 10),
          pw.Text('✂ - - - - قُصّ هنا · كلمة السرّ: ${c.passphrase} — احفظها في مكان مختلف - - - -',
              style: pw.TextStyle(font: mono, fontSize: 8, color: gold),
              textDirection: pw.TextDirection.rtl),
        ],
        pw.SizedBox(height: 8),
        pw.Text(
          'من يملك هذه الورقة يملك المال. لا تصوّرها ولا ترفعها على أي جهاز متصل. الاسترجاع بالكلمات الإنجليزية — العربية للفهم.',
          style: pw.TextStyle(font: ar, fontSize: 7.5, color: red),
          textAlign: pw.TextAlign.center,
          textDirection: pw.TextDirection.rtl,
        ),
      ]),
    );
  }

  // بطاقتان في كل صفحة A4
  for (var i = 0; i < cards.length; i += 2) {
    final pair = cards.skip(i).take(2).toList();
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (ctx) => pw.Column(children: [
        card(pair[0], i),
        if (pair.length > 1) ...[
          pw.SizedBox(height: 16),
          card(pair[1], i + 1),
        ],
      ]),
    ));
  }

  return doc.save();
}

/// يفتح ورقة مشاركة/طباعة النظام للـ PDF.
Future<void> sharePrintPdf(List<WalletCard> cards) async {
  final bytes = await buildWalletsPdf(cards);
  await Printing.sharePdf(bytes: bytes, filename: 'hirz-wallets.pdf');
}
