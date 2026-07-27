import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hirz_core/hirz_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'khazna.dart';

// ألوان الطباعة (هوية قسط الذهبية على ورق أبيض)
const _gold = PdfColor.fromInt(0xFFB8912B);
const _goldDeep = PdfColor.fromInt(0xFF8A6A2E);
const _ink = PdfColor.fromInt(0xFF1A1A1A);
const _line = PdfColor.fromInt(0xFFE0D6BE);
const _faint = PdfColor.fromInt(0xFFF3EEDF);
const _red = PdfColor.fromInt(0xFFB0453E);
const _grey = PdfColor.fromInt(0xFF6B6B6B);

/// يبني مستند PDF لبطاقات المحافظ.
/// - محفظة واحدة → تخطيط غنيّ في صفحة كاملة.
/// - أكثر من محفظة → تخطيط مدمج (نفس المعلومات مصغّرة) يتدفّق ويملأ كل صفحة.
///
/// كل بطاقة تحمل: باركود عبارة الاسترجاع كاملة، الكلمات (إنجليزي + عربي خزنة)،
/// ولكل شبكة: عنوان التحويل (QR) والمفتاح الخاص (QR). خطوط مضمّنة بلا جلب شبكي.
Future<Uint8List> buildWalletsPdf(List<WalletCard> cards) async {
  final doc = pw.Document(title: 'حِرز — بطاقات المحافظ');

  final amiri = pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  final amiriBold = pw.Font.ttf(await rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  final mono = pw.Font.courier();

  final b = _CardBuilder(amiri: amiri, amiriBold: amiriBold, mono: mono);

  if (cards.length == 1) {
    doc.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(30),
      build: (_) => b.richCard(cards.first, 0),
    ));
  } else {
    // محفظتان في كل صفحة — بطاقات كاملة لا تنقسم بين الصفحات
    // (كلمات محفظة يجب ألا تُفصَل عن مفاتيحها).
    const perPage = 2;
    for (var i = 0; i < cards.length; i += perPage) {
      final group = <pw.Widget>[];
      for (var j = i; j < i + perPage && j < cards.length; j++) {
        if (j > i) group.add(pw.SizedBox(height: 16));
        group.add(b.denseCard(cards[j], j));
      }
      doc.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: group,
        ),
      ));
    }
  }
  return doc.save();
}

/// يفتح ورقة مشاركة/طباعة النظام للـ PDF.
Future<void> sharePrintPdf(List<WalletCard> cards) async {
  final bytes = await buildWalletsPdf(cards);
  await Printing.sharePdf(bytes: bytes, filename: 'hirz-wallets.pdf');
}

class _CardBuilder {
  _CardBuilder({required this.amiri, required this.amiriBold, required this.mono});
  final pw.Font amiri, amiriBold, mono;

  pw.Widget _ar(String s, {double size = 9, PdfColor c = _ink, bool bold = false}) =>
      pw.Text(s,
          style: pw.TextStyle(font: bold ? amiriBold : amiri, fontSize: size, color: c),
          textDirection: pw.TextDirection.rtl);

  pw.Widget _m(String s, {double size = 9, PdfColor c = _ink}) =>
      pw.Text(s, style: pw.TextStyle(font: mono, fontSize: size, color: c));

  pw.Widget _qr(String data, double sz) =>
      pw.BarcodeWidget(barcode: pw.Barcode.qrCode(), data: data, width: sz, height: sz);

  String _arabicOf(String en) => Khazna.instance.arabicForEnglish(en) ?? '';

  /// شبكة الكلمات كصفوف يدوية (3 أعمدة) — pw.GridView لا يُرسَم داخل Column.
  pw.Widget _wordsGrid(List<String> words, {double fs = 8}) {
    final rows = <pw.Widget>[];
    for (var r = 0; r * 3 < words.length; r++) {
      rows.add(pw.Row(children: [
        for (var c = 0; c < 3; c++)
          if (r * 3 + c < words.length)
            pw.Expanded(
              child: pw.Container(
                decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: _line),
                    borderRadius: pw.BorderRadius.circular(4)),
                margin: const pw.EdgeInsets.all(2),
                padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                child: pw.Row(children: [
                  _m('${r * 3 + c + 1}', size: fs - 1, c: _gold),
                  pw.SizedBox(width: 4),
                  _m(words[r * 3 + c], size: fs, c: _ink),
                  pw.Spacer(),
                  _ar(_arabicOf(words[r * 3 + c]), size: fs, c: _grey),
                ]),
              ),
            )
          else
            pw.Expanded(child: pw.SizedBox()),
      ]));
    }
    return pw.Column(children: rows);
  }

  // ── التخطيط الغني (محفظة/صفحة) ──

  /// عمود QR واحد (باركود فوق التسمية فوق القيمة) — للتجاور الأفقي.
  pw.Widget _qrCol(String label, String value, String qrData, double qsz,
          {PdfColor labelColor = _goldDeep}) =>
      pw.Expanded(
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
            _qr(qrData, qsz),
            pw.SizedBox(width: 7),
            pw.Expanded(child: _ar(label, size: 8, c: labelColor, bold: true)),
          ]),
          pw.SizedBox(height: 3),
          _m(value, size: 6.5, c: _ink),
        ]),
      );

  pw.Widget _netBlock(DerivedAccount a) {
    final isBtc = a.network == HirzNetwork.bitcoin;
    final title = isBtc ? 'بتكوين — ${a.derivationPath}' : 'EVM / Base — ${a.derivationPath}';
    final addrQr = isBtc ? 'bitcoin:${a.address}' : 'ethereum:${a.address}';
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      padding: const pw.EdgeInsets.all(9),
      decoration: pw.BoxDecoration(color: _faint, borderRadius: pw.BorderRadius.circular(6)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        _ar(title, size: 9.5, c: _goldDeep, bold: true),
        pw.SizedBox(height: 6),
        // باركودان جنباً لجنب (استلام يسار · مفتاح يمين) لمنع تداخل المسح
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          _qrCol('عنوان التحويل (للاستقبال)', a.address, addrQr, 46),
          pw.Container(width: 1, height: 54, color: _line, margin: const pw.EdgeInsets.symmetric(horizontal: 8)),
          _qrCol('المفتاح الخاص (لا تشاركه)', a.privateKey, a.privateKey, 46, labelColor: _red),
        ]),
      ]),
    );
  }

  pw.Widget richCard(WalletCard c, int idx) {
    final words = c.mnemonic.split(' ');
    return pw.Container(
      decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _line, width: 1.5),
          borderRadius: pw.BorderRadius.circular(9)),
      padding: const pw.EdgeInsets.all(16),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Container(
          decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _line))),
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
            _ar(c.label, size: 15, c: _goldDeep, bold: true),
            _ar('حِرز · HIRZ · محفظة ${idx + 1}', size: 10, c: _gold, bold: true),
          ]),
        ),
        pw.SizedBox(height: 10),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
              _ar('عبارة الاسترجاع — ${words.length} كلمة', size: 10, c: _goldDeep, bold: true),
              pw.SizedBox(height: 6),
              _wordsGrid(words, fs: 8.5),
            ]),
          ),
          pw.SizedBox(width: 10),
          pw.Column(children: [
            _qr(c.mnemonic, 78),
            pw.SizedBox(height: 3),
            _ar('امسح الكلمات', size: 7, c: _goldDeep),
          ]),
        ]),
        for (final a in c.accounts) _netBlock(a),
        if (c.passphrase != null) ...[
          pw.SizedBox(height: 8),
          _ar('✂ - - - قُصّ · كلمة السرّ: ${c.passphrase} — احفظها منفصلة - - -',
              size: 8, c: _gold),
        ],
        pw.SizedBox(height: 8),
        _ar(
            'من يملك هذه الورقة يملك المال. لا تصوّرها ولا ترفعها على أي جهاز متصل. الاسترجاع بالكلمات الإنجليزية — العربية للفهم.',
            size: 7.5,
            c: _red),
      ]),
    );
  }

  // ── التخطيط المدمج (عدة محافظ/صفحة، نفس المعلومات مصغّرة) ──

  pw.Widget _miniQr(String label, String value, String qrData, PdfColor lc) => pw.Expanded(
        child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          _qr(qrData, 30),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              _ar(label, size: 6.5, c: lc, bold: true),
              _m(value, size: 5),
            ]),
          ),
        ]),
      );

  pw.Widget _denseNet(DerivedAccount a) {
    final isBtc = a.network == HirzNetwork.bitcoin;
    final title = isBtc ? 'BTC — ${a.derivationPath}' : 'EVM/Base — ${a.derivationPath}';
    final addrQr = isBtc ? 'bitcoin:${a.address}' : 'ethereum:${a.address}';
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 5),
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(color: _faint, borderRadius: pw.BorderRadius.circular(5)),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        _ar(title, size: 7.5, c: _goldDeep, bold: true),
        pw.SizedBox(height: 4),
        pw.Row(children: [
          _miniQr('عنوان التحويل', a.address, addrQr, _goldDeep),
          pw.SizedBox(width: 8),
          _miniQr('المفتاح الخاص', a.privateKey, a.privateKey, _red),
        ]),
      ]),
    );
  }

  pw.Widget denseCard(WalletCard c, int idx) {
    final words = c.mnemonic.split(' ');
    return pw.Container(
      decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _line, width: 1.2),
          borderRadius: pw.BorderRadius.circular(8)),
      padding: const pw.EdgeInsets.all(11),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
          _ar(c.label, size: 12, c: _goldDeep, bold: true),
          _ar('حِرز · محفظة ${idx + 1}', size: 8, c: _gold, bold: true),
        ]),
        pw.Divider(color: _line, height: 8),
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Expanded(child: _wordsGrid(words, fs: 7)),
          pw.SizedBox(width: 6),
          pw.Column(children: [
            _qr(c.mnemonic, 46),
            pw.SizedBox(height: 1),
            _ar('الكلمات', size: 5.5, c: _goldDeep),
          ]),
        ]),
        for (final a in c.accounts) _denseNet(a),
        if (c.passphrase != null) ...[
          pw.SizedBox(height: 4),
          _ar('✂ كلمة السرّ: ${c.passphrase} — احفظها منفصلة', size: 6.5, c: _gold),
        ],
        pw.SizedBox(height: 4),
        _ar('من يملك هذه الورقة يملك المال. لا تصوّرها. الاسترجاع بالإنجليزية.', size: 6.5, c: _red),
      ]),
    );
  }
}
