// أغلفة البدائيات التشفيرية المستخدمة في اشتقاق المحافظ (BIP32/BIP39).
// كل الدوال هنا نقية (بلا شبكة، بلا قرص، بلا طباعة) وتُدخل/تُخرج Uint8List فقط.
import 'dart:typed_data';

import 'package:pointycastle/api.dart' show KeyParameter;
import 'package:pointycastle/digests/keccak.dart';
import 'package:pointycastle/digests/ripemd160.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/digests/sha512.dart';
import 'package:pointycastle/key_derivators/pbkdf2.dart';
import 'package:pointycastle/macs/hmac.dart';
import 'package:pointycastle/pointycastle.dart' show Pbkdf2Parameters;

/// SHA-256 لبيانات عشوائية.
Uint8List sha256(Uint8List data) => SHA256Digest().process(data);

/// SHA-256 مضاعف (يُستخدم في تحقق checksum لبعض تنسيقات بيتكوين).
Uint8List sha256d(Uint8List data) => sha256(sha256(data));

/// RIPEMD-160 لبيانات عشوائية.
Uint8List ripemd160(Uint8List data) => RIPEMD160Digest().process(data);

/// hash160 = RIPEMD160(SHA256(data)) — يُستخدم في اشتقاق عناوين بيتكوين.
Uint8List hash160(Uint8List data) => ripemd160(sha256(data));

/// Keccak-256 (تشفير إيثريوم؛ يختلف عن SHA3-256 القياسي).
Uint8List keccak256(Uint8List data) {
  final digest = KeccakDigest(256);
  return digest.process(data);
}

/// HMAC-SHA512 — يُستخدم في اشتقاق BIP32 (master key وسلاسل الأطفال).
Uint8List hmacSha512(Uint8List key, Uint8List data) {
  final mac = HMac(SHA512Digest(), 128)..init(KeyParameter(key));
  return mac.process(data);
}

/// PBKDF2-HMAC-SHA512 — يُستخدم في اشتقاق بذرة BIP39 من العبارة السرّية.
Uint8List pbkdf2Sha512(
    Uint8List password, Uint8List salt, int iterations, int dkLen) {
  final derivator = PBKDF2KeyDerivator(HMac(SHA512Digest(), 128))
    ..init(Pbkdf2Parameters(salt, iterations, dkLen));
  return derivator.process(password);
}
