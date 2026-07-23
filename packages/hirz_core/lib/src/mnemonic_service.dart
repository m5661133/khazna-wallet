// خدمة عبارات BIP39: إنتروبيا ⇄ كلمات، تحقّق checksum، واشتقاق البذرة (PBKDF2).
// نقية بالكامل (بلا شبكة، بلا قرص، بلا طباعة).
import 'dart:convert';
import 'dart:typed_data';
import 'hashes.dart';
import 'wordlist.dart';

/// يحوّل بين الإنتروبيا الخام وعبارة الاسترجاع BIP39، ويشتق البذرة منها.
class MnemonicService {
  MnemonicService(this._wordList);
  final WordList _wordList;

  /// يحوّل إنتروبيا (١٦ أو ٣٢ بايت ⇒ ١٢ أو ٢٤ كلمة) إلى عبارة BIP39.
  String entropyToMnemonic(Uint8List entropy) {
    if (entropy.length != 16 && entropy.length != 32) {
      throw ArgumentError('الإنتروبيا يجب أن تكون ١٦ أو ٣٢ بايت');
    }
    final entBits = entropy.length * 8;
    final csBits = entBits ~/ 32;
    final hash = sha256(entropy);
    final bits = _bytesToBits(entropy) + _bytesToBits(hash).substring(0, csBits);
    final words = <String>[];
    for (var i = 0; i < bits.length ~/ 11; i++) {
      final idx = int.parse(bits.substring(i * 11, (i + 1) * 11), radix: 2);
      words.add(_wordList.wordAt(idx));
    }
    return words.join(' ');
  }

  /// يستخرج الإنتروبيا الأصلية من عبارة BIP39 بعد التحقق من checksum.
  Uint8List mnemonicToEntropy(String mnemonic) {
    final words = mnemonic.split(' ');
    if (words.length != 12 && words.length != 24) {
      throw FormatException('عدد كلمات غير مدعوم: ${words.length}');
    }
    final bits = words.map((w) {
      final i = _wordList.indexOf(w);
      return i.toRadixString(2).padLeft(11, '0');
    }).join();
    final entBits = bits.length * 32 ~/ 33;
    final csBits = bits.length - entBits;
    final entropy = _bitsToBytes(bits.substring(0, entBits));
    final checksum = bits.substring(entBits);
    final expected = _bytesToBits(sha256(entropy)).substring(0, csBits);
    if (checksum != expected) {
      throw const FormatException('checksum غير صحيح');
    }
    return entropy;
  }

  /// يتحقق من صحة عبارة BIP39 (الكلمات ضمن القائمة + checksum سليم).
  bool validateMnemonic(String mnemonic) {
    try {
      mnemonicToEntropy(mnemonic);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// يشتق البذرة (٦٤ بايت) عبر PBKDF2-HMAC-SHA512 وفق معيار BIP39.
  Uint8List mnemonicToSeed(String mnemonic, {String passphrase = ''}) {
    final norm = _nfkd(mnemonic);
    final salt = _nfkd('mnemonic$passphrase');
    return pbkdf2Sha512(
      Uint8List.fromList(utf8.encode(norm)),
      Uint8List.fromList(utf8.encode(salt)),
      2048,
      64,
    );
  }

  // NFKD: Dart core لا يوفّر تطبيعاً مضمّناً. الكلمات الإنجليزية ASCII فلا تتأثر؛
  // للـ passphrase غير ASCII يجب تطبيع NFKD — يُعالَج في مهمة لاحقة عند دعم
  // عبارات سر غير لاتينية. حالياً يمرّ النص كما هو (كافٍ للمتجهات والإنجليزية).
  String _nfkd(String s) => s;

  String _bytesToBits(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join();

  Uint8List _bitsToBytes(String bits) {
    final out = Uint8List(bits.length ~/ 8);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(bits.substring(i * 8, (i + 1) * 8), radix: 2);
    }
    return out;
  }
}
