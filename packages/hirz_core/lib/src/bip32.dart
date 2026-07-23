// اشتقاق المفاتيح الهرمي الحتمي (BIP32) على منحنى secp256k1.
// نقيّ تماماً: بلا شبكة، بلا قرص، بلا طباعة لمواد سرية.
import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/ecc/curves/secp256k1.dart';
import 'package:pointycastle/ecc/api.dart';
import 'hashes.dart';

// معطيات المنحنى secp256k1: نقطة المولّد G ورتبة المنحنى n.
final ECDomainParameters _curve = ECCurve_secp256k1();
final BigInt _n = _curve.n;

/// عقدة اشتقاق هرمية: مفتاح خاص ٣٢ بايت مع رمز السلسلة ٣٢ بايت.
class HdNode {
  HdNode(this.privateKey, this.chainCode);

  /// المفتاح الخاص (٣٢ بايت).
  final Uint8List privateKey;

  /// رمز السلسلة chain code (٣٢ بايت) — يُغذّي اشتقاق الأبناء.
  final Uint8List chainCode;

  /// العقدة الجذر من البذرة: I = HMAC-SHA512(key="Bitcoin seed", seed).
  /// النصف الأيسر مفتاح خاص، والأيمن رمز السلسلة.
  factory HdNode.fromSeed(Uint8List seed) {
    final i = hmacSha512(
        Uint8List.fromList(utf8.encode('Bitcoin seed')), seed);
    return HdNode(
      Uint8List.fromList(i.sublist(0, 32)),
      Uint8List.fromList(i.sublist(32, 64)),
    );
  }

  /// المفتاح العام المضغوط (٣٣ بايت): بادئة 0x02/0x03 ثم إحداثي x.
  Uint8List get publicKey {
    final d = _bytesToBigInt(privateKey);
    final q = _curve.G * d;
    return _encodePoint(q!, true);
  }

  /// المفتاح العام غير المضغوط (٦٥ بايت): بادئة 0x04 ثم إحداثيا x وy.
  /// يحتاجه اشتقاق عناوين EVM (Keccak-256 لآخر ٦٤ بايت).
  Uint8List get uncompressedPublicKey {
    final d = _bytesToBigInt(privateKey);
    final q = _curve.G * d;
    return _encodePoint(q!, false);
  }

  /// اشتقاق ابن عند الفهرس index (مُصلّب hardened إن كان >= 0x80000000).
  HdNode deriveChild(int index) {
    final data = Uint8List(37);
    final hardened = index >= 0x80000000;
    if (hardened) {
      // المُصلّب: 0x00 ثم المفتاح الخاص للأب.
      data[0] = 0;
      data.setRange(1, 33, privateKey);
    } else {
      // العادي: المفتاح العام المضغوط للأب.
      data.setRange(0, 33, publicKey);
    }
    // الفهرس كبير النهاية (big-endian) على ٤ بايت.
    data[33] = (index >> 24) & 0xff;
    data[34] = (index >> 16) & 0xff;
    data[35] = (index >> 8) & 0xff;
    data[36] = index & 0xff;

    final i = hmacSha512(chainCode, data);
    final il = _bytesToBigInt(Uint8List.fromList(i.sublist(0, 32)));
    final ir = i.sublist(32, 64);
    // ki = (IL + kpar) mod n.
    final ki = (il + _bytesToBigInt(privateKey)) % _n;
    // وفق BIP32: إن كان IL >= n أو ki == 0 فالمشتق غير صالح (احتمال ~2⁻¹²٧
    // عملياً مستحيل الحدوث) ويجب تخطّي الفهرس — هنا نرمي بدل التخطّي
    // الصامت لأن الاستدعاء أحادي الفهرس ولا يوجد "الفهرس التالي" ضمني.
    if (il >= _n || ki == BigInt.zero) {
      throw StateError('مفتاح مشتق غير صالح — احتمال نادر جداً (BIP32)');
    }
    return HdNode(_bigIntToBytes(ki, 32), Uint8List.fromList(ir));
  }

  /// اشتقاق مسار كامل مثل "m/84'/0'/0'/0/0" (' أو h تعني مُصلّب).
  HdNode derivePath(String path) {
    final parts = path.split('/');
    if (parts.first != 'm') throw ArgumentError('المسار يبدأ بـ m');
    var node = this;
    for (final p in parts.skip(1)) {
      final hardened = p.endsWith("'") || p.endsWith('h');
      final n = int.parse(hardened ? p.substring(0, p.length - 1) : p);
      node = node.deriveChild(hardened ? n + 0x80000000 : n);
    }
    return node;
  }

  // تحويل بايتات كبيرة النهاية إلى عدد كبير.
  static BigInt _bytesToBigInt(Uint8List b) {
    var r = BigInt.zero;
    for (final x in b) {
      r = (r << 8) | BigInt.from(x);
    }
    return r;
  }

  // تحويل عدد كبير إلى بايتات كبيرة النهاية بطول ثابت (مع حشو أصفار يسار).
  static Uint8List _bigIntToBytes(BigInt v, int len) {
    final out = Uint8List(len);
    var t = v;
    for (var i = len - 1; i >= 0; i--) {
      out[i] = (t & BigInt.from(0xff)).toInt();
      t = t >> 8;
    }
    return out;
  }

  // ترميز نقطة المنحنى: مضغوط (٣٣ بايت) أو غير مضغوط (٦٥ بايت).
  static Uint8List _encodePoint(ECPoint p, bool compressed) {
    final x = _bigIntToBytes(p.x!.toBigInteger()!, 32);
    if (!compressed) {
      final y = _bigIntToBytes(p.y!.toBigInteger()!, 32);
      return Uint8List.fromList([0x04, ...x, ...y]);
    }
    // البادئة تعتمد على تكافؤ إحداثي y.
    final yOdd = p.y!.toBigInteger()!.isOdd;
    return Uint8List.fromList([yOdd ? 0x03 : 0x02, ...x]);
  }
}
