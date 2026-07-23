import 'dart:typed_data';
import 'package:hirz_core/src/bip32.dart';
import 'package:test/test.dart';

Uint8List hexToBytes(String h) => Uint8List.fromList([
      for (var i = 0; i < h.length; i += 2) int.parse(h.substring(i, i + 2), radix: 16)
    ]);
String bytesToHex(Uint8List b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test('BIP32 Vector 1: master key و chain code', () {
    final node = HdNode.fromSeed(hexToBytes('000102030405060708090a0b0c0d0e0f'));
    expect(bytesToHex(node.privateKey),
        'e8f32e723decf4051aefac8e2c93c9c5b214313817cdb01a1494b917c8436b35');
    expect(bytesToHex(node.chainCode),
        '873dff81c02f525623fd1fe5167eac3a55a049de3d314bb42ee227ffed37d508');
  });

  test('BIP32 Vector 1: m/0H المفتاح الخاص', () {
    final node = HdNode.fromSeed(hexToBytes('000102030405060708090a0b0c0d0e0f'))
        .derivePath("m/0'");
    expect(bytesToHex(node.privateKey),
        'edb2e14f9ee77d26dd93b4ecede8d16ed408ce149b6cd80b0715a2d911a0afea');
  });

  test('publicKey مضغوط طوله ٣٣', () {
    final node = HdNode.fromSeed(hexToBytes('000102030405060708090a0b0c0d0e0f'));
    expect(node.publicKey.length, 33);
    expect(node.publicKey[0], anyOf(0x02, 0x03));
  });

  test("BIP32 Vector 1: m/0'/1 (غير مُصلّب) المفتاح الخاص", () {
    final node = HdNode.fromSeed(hexToBytes('000102030405060708090a0b0c0d0e0f'))
        .derivePath("m/0'/1");
    expect(bytesToHex(node.privateKey),
        '3c6cb8d0f6a264c91ea8b5030fadaa8e538b020f0a387421a12de9319dc93368');
  });

  test('المفتاح العام المضغوط للجذر يطابق متجه Vector 1', () {
    final node = HdNode.fromSeed(hexToBytes('000102030405060708090a0b0c0d0e0f'));
    expect(bytesToHex(node.publicKey),
        '0339a36013301597daef41fbe593a02cc513d0b55527ec2df1050e2e8ff49c85c2');
  });
}
