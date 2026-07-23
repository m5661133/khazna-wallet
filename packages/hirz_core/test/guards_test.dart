import 'dart:io';
import 'package:test/test.dart';

// ملاحظة: هذا الاختبار يستخدم dart:io لكنه في مجلد test/ (ليس lib/) — مسموح.
void main() {
  final libDir = Directory('lib');
  final dartFiles = libDir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();

  test('لا استيراد dart:io في lib/', () {
    for (final f in dartFiles) {
      final src = f.readAsStringSync();
      expect(src.contains("import 'dart:io'"), isFalse,
          reason: 'dart:io ممنوع في ${f.path}');
    }
  });

  test('لا استيراد dart:html في lib/', () {
    for (final f in dartFiles) {
      final src = f.readAsStringSync();
      expect(src.contains("import 'dart:html'"), isFalse,
          reason: 'dart:html ممنوع في ${f.path}');
    }
  });

  test('لا استخدام Random() غير الآمن في lib/', () {
    for (final f in dartFiles) {
      final src = f.readAsStringSync();
      // يُسمح Random.secure() و Random مُحقَن كمعامل؛ يُمنع "Random()" حرفياً.
      expect(RegExp(r'Random\(\)').hasMatch(src), isFalse,
          reason: 'Random() غير الآمن ممنوع في ${f.path}');
    }
  });

  test('لا HttpClient ولا Socket في lib/', () {
    for (final f in dartFiles) {
      final src = f.readAsStringSync();
      expect(src.contains('HttpClient'), isFalse, reason: f.path);
      expect(src.contains('Socket'), isFalse, reason: f.path);
    }
  });
}
