import 'dart:convert';
import 'dart:typed_data';
import 'package:hirz_core/src/hashes.dart';
import 'package:test/test.dart';

Uint8List hexToBytes(String h) => Uint8List.fromList([
      for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)
    ]);
String bytesToHex(Uint8List b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('sha256("abc") متجه معياري', () {
    expect(bytesToHex(sha256(Uint8List.fromList(utf8.encode('abc')))),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  });

  test('keccak256("") متجه معياري', () {
    expect(bytesToHex(keccak256(Uint8List(0))),
        'c5d2460186f7233c927e7db2dcc703c0e500b653ca82273b7bfad8045d85a470');
  });

  test('pbkdf2Sha512 يطابق بذرة BIP39 (TREZOR)', () {
    final pw = Uint8List.fromList(utf8.encode(
        'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about'));
    final salt = Uint8List.fromList(utf8.encode('mnemonicTREZOR'));
    final seed = pbkdf2Sha512(pw, salt, 2048, 64);
    expect(bytesToHex(seed),
        'c55257c360c07c72029aebc1b53c05ed0362ada38ead3e3e9efa3708e53495531f09a6987599d18264c1e1c92f2cf141630c7a3c4ab7c81b2f001698e7463b04');
  });

  test('hmacSha512 غير فارغ وطوله ٦٤', () {
    final out = hmacSha512(
        Uint8List.fromList(utf8.encode('key')), Uint8List.fromList(utf8.encode('data')));
    expect(out.length, 64);
  });
}
