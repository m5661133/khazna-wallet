import 'package:flutter/material.dart';

/// رموز تصميم حِرز — هوية قسط الذهبية (كلاي‑مورفيزم).
/// المصدر: نظام تصميم قسط المعتمد (خلفية كريمية + ذهبي بطل + ظلال طينية).
class HZ {
  HZ._();

  // الألوان
  static const cream = Color(0xFFEDE7DB); // الخلفية الكريمية (الكلاي يحتاجها لا الأبيض)
  static const cream2 = Color(0xFFE7E0D2);
  static const gold = Color(0xFFD4AF37); // الذهبي البطل
  static const goldDeep = Color(0xFFA67F1F);
  static const mint = Color(0xFF3FCAA0); // إيجابي/نجاح
  static const success = Color(0xFF2E9E6B);
  static const danger = Color(0xFFE0707A); // خطر/حذف
  static const amber = Color(0xFFC9773D); // تنبيه
  static const ink = Color(0xFF2F2A22); // نص أساسي دافئ
  static const muted = Color(0xFF8A8172); // نص ثانوي
  static const faint = Color(0xFFB4AC9C);
  static const line = Color(0xFFDDD3C2); // خط فاصل خفيف

  // ظلال الكلاي (أساس كريمي: ظل داكن + إضاءة بيضاء)
  static const _shDark = Color(0x8CA09278); // rgba(160,146,120,.55)
  static const _shLight = Color(0xFFFFFFFF);

  /// ظل بارز (بطاقة ترتفع عن السطح).
  static const List<BoxShadow> raised = [
    BoxShadow(color: _shDark, offset: Offset(6, 6), blurRadius: 14),
    BoxShadow(color: _shLight, offset: Offset(-6, -6), blurRadius: 14),
  ];

  static const List<BoxShadow> raisedSm = [
    BoxShadow(color: _shDark, offset: Offset(4, 4), blurRadius: 9),
    BoxShadow(color: _shLight, offset: Offset(-4, -4), blurRadius: 9),
  ];

  // نصف القطر (نمط قسط: 16/22/26)
  static const rSm = 14.0;
  static const rMd = 20.0;
  static const rLg = 26.0;

  // تدرّج الذهبي للأزرار البطلة
  static const goldGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFE0C05A), Color(0xFFB8912B)],
  );

  // الخطوط مضمّنة (بلا جلب شبكي — وعد العزل):
  // Amiri للعناوين العربية، NotoSansArabic للنص، JetBrainsMono للكلمات
  // والعناوين التقنية (تمييز 0/O و 1/l حرج عند النسخ اليدوي).
  static TextStyle serif({double size = 24, FontWeight w = FontWeight.w700, Color? c}) =>
      TextStyle(fontFamily: 'Amiri', fontSize: size, fontWeight: w, color: c ?? ink, height: 1.3);

  static TextStyle sans({double size = 14, FontWeight w = FontWeight.w400, Color? c}) =>
      TextStyle(
          fontFamily: 'NotoSansArabic', fontSize: size, fontWeight: w, color: c ?? ink, height: 1.5);

  static TextStyle mono({double size = 13, FontWeight w = FontWeight.w500, Color? c}) =>
      TextStyle(fontFamily: 'JetBrainsMono', fontSize: size, fontWeight: w, color: c ?? ink);
}
