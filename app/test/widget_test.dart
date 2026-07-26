// اختبار دخان للواجهة — يتأكّد أن شاشة الاستقبال تُبنى وتعرض عناصرها.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hirz_app/screens/welcome_screen.dart';

void main() {
  testWidgets('شاشة الاستقبال تعرض العنوان والأزرار', (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: WelcomeScreen(),
        ),
      ),
    ));
    await tester.pump();

    expect(find.text('حِرز'), findsOneWidget);
    expect(find.text('أنشئ محفظة جديدة'), findsOneWidget);
    expect(find.text('استرجاع محفظة موجودة'), findsOneWidget);
  });
}
