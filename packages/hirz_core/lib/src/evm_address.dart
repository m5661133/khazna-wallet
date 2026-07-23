// اشتقاق عنوان EVM (إيثريوم وسلاسل متوافقة) وتحويل المفتاح الخاص إلى hex.
// نقيّ تماماً: بلا شبكة، بلا قرص، بلا طباعة لمواد سرية.
import 'dart:typed_data';
import 'hashes.dart';

/// يُرجع عنوان EVM (`0x` + ٤٠ hex بترميز EIP-55) من المفتاح العام غير المضغوط.
/// الخطوات: احذف بادئة 0x04، ثم keccak256 لآخر ٦٤ بايت، وخذ آخر ٢٠ بايت.
String evmAddress(Uint8List uncompressedPubKey65) {
  if (uncompressedPubKey65.length != 65 || uncompressedPubKey65[0] != 0x04) {
    throw ArgumentError(
        'المفتاح العام يجب أن يكون ٦٥ بايت وبادئة 0x04 (غير مضغوط)');
  }
  final body = Uint8List.sublistView(uncompressedPubKey65, 1);
  final hash = keccak256(body);
  final addr = Uint8List.sublistView(hash, 12); // ٢٠ بايت
  final hex = addr.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '0x${_toChecksumAddress(hex)}';
}

/// يحوّل المفتاح الخاص (٣٢ بايت) إلى `0x` + ٦٤ hex.
String privateKeyToHex(Uint8List privateKey32) {
  if (privateKey32.length != 32) {
    throw ArgumentError('المفتاح الخاص يجب أن يكون ٣٢ بايت');
  }
  return '0x${privateKey32.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
}

// EIP-55: يكبّر حروف العنوان الأبجدية حسب keccak256 لسلسلة الـhex الصغيرة.
// يُجزّأ الهاش على nibbles؛ الحرف يُكبَّر إن كان nibble المقابل >= 8.
String _toChecksumAddress(String hexLower) {
  final hashHex = keccak256(Uint8List.fromList(hexLower.codeUnits))
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  final sb = StringBuffer();
  for (var i = 0; i < hexLower.length; i++) {
    final c = hexLower[i];
    if (RegExp(r'[0-9]').hasMatch(c)) {
      sb.write(c);
    } else {
      final nibble = int.parse(hashHex[i], radix: 16);
      sb.write(nibble >= 8 ? c.toUpperCase() : c);
    }
  }
  return sb.toString();
}
