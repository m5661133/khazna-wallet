import 'dart:typed_data';
import 'hashes.dart';

// طقم رموز bech32 (BIP173) — كل رمز يمثّل ٥ بتات.
const _bech32Charset = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';

// أبجدية base58 المستخدمة في base58check.
const _b58Alphabet =
    '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';

/// يشتق عنوان P2WPKH (bech32، witness v0) من مفتاح عام مضغوط ٣٣ بايت.
/// النتيجة سلسلة `bc1...` على الشبكة الرئيسية.
String p2wpkhAddress(Uint8List publicKey33) {
  if (publicKey33.length != 33) {
    throw ArgumentError('المفتاح العام يجب أن يكون ٣٣ بايت (مضغوط)');
  }
  final program = hash160(publicKey33); // برنامج الشاهد ٢٠ بايت
  // البيانات = نسخة الشاهد (0) متبوعة بالبرنامج محوَّلاً من ٨ إلى ٥ بتات.
  final data = <int>[0, ..._convertBits(program, 8, 5, true)];
  return _bech32Encode('bc', data);
}

/// يحوّل مفتاحاً خاصاً ٣٢ بايت إلى صيغة WIF على الشبكة الرئيسية.
/// عند [compressed] تُضاف البايت 0x01 (النتيجة تبدأ بـ K/L بطول ٥٢ رمزاً).
String privateKeyToWif(Uint8List privateKey32, {bool compressed = true}) {
  if (privateKey32.length != 32) {
    throw ArgumentError('المفتاح الخاص يجب أن يكون ٣٢ بايت');
  }
  final payload = <int>[
    0x80, // بادئة الشبكة الرئيسية
    ...privateKey32,
    if (compressed) 0x01,
  ];
  // المجموع الاختباري = أول ٤ بايت من sha256d للحمولة.
  final checksum = sha256d(Uint8List.fromList(payload)).sublist(0, 4);
  return _base58Encode(Uint8List.fromList([...payload, ...checksum]));
}

// ---- bech32 (BIP173) ----

// دالة polymod لحساب سلامة سلسلة bech32.
int _polymod(List<int> values) {
  const gen = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
  var chk = 1;
  for (final v in values) {
    final b = chk >> 25;
    chk = ((chk & 0x1ffffff) << 5) ^ v;
    for (var i = 0; i < 5; i++) {
      if ((b >> i) & 1 == 1) chk ^= gen[i];
    }
  }
  return chk;
}

// توسيع الجزء البشري (hrp) إلى قيم ٥-بتية لحساب المجموع.
List<int> _hrpExpand(String hrp) => [
      for (final c in hrp.codeUnits) c >> 5,
      0,
      for (final c in hrp.codeUnits) c & 31,
    ];

// حساب المجموع الاختباري (٦ رموز) لسلسلة bech32.
List<int> _createChecksum(String hrp, List<int> data) {
  final values = [..._hrpExpand(hrp), ...data];
  final polymod = _polymod([...values, 0, 0, 0, 0, 0, 0]) ^ 1;
  return [for (var i = 0; i < 6; i++) (polymod >> (5 * (5 - i))) & 31];
}

// ترميز سلسلة bech32 كاملة: hrp + '1' + بيانات + مجموع اختباري.
String _bech32Encode(String hrp, List<int> data) {
  final combined = [...data, ..._createChecksum(hrp, data)];
  return '${hrp}1${combined.map((d) => _bech32Charset[d]).join()}';
}

// تحويل مصفوفة بايتات من عرض بت [from] إلى عرض بت [to] مع حشو اختياري.
List<int> _convertBits(List<int> data, int from, int to, bool pad) {
  var acc = 0, bits = 0;
  final out = <int>[];
  final maxv = (1 << to) - 1;
  for (final value in data) {
    acc = (acc << from) | value;
    bits += from;
    while (bits >= to) {
      bits -= to;
      out.add((acc >> bits) & maxv);
    }
  }
  if (pad && bits > 0) out.add((acc << (to - bits)) & maxv);
  return out;
}

// ---- base58check ----

// ترميز بايتات إلى base58 مع الحفاظ على الأصفار البادئة كرمز '1'.
String _base58Encode(Uint8List bytes) {
  var zeros = 0;
  while (zeros < bytes.length && bytes[zeros] == 0) {
    zeros++;
  }
  var acc = BigInt.zero;
  for (final b in bytes) {
    acc = acc * BigInt.from(256) + BigInt.from(b);
  }
  final sb = StringBuffer();
  final b58 = BigInt.from(58);
  while (acc > BigInt.zero) {
    final rem = (acc % b58).toInt();
    acc = acc ~/ b58;
    sb.write(_b58Alphabet[rem]);
  }
  for (var i = 0; i < zeros; i++) {
    sb.write(_b58Alphabet[0]);
  }
  return sb.toString().split('').reversed.join();
}
