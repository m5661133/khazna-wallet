import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/tokens.dart';
import 'data/khazna.dart';
import 'screens/welcome_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Khazna.load(); // تحميل قائمة خزنة المُجمّدة مرة واحدة
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const ProviderScope(child: HirzApp()));
}

class HirzApp extends StatelessWidget {
  const HirzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حِرز',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: HZ.cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: HZ.gold,
          brightness: Brightness.light,
          surface: HZ.cream,
        ),
      ),
      // فرض RTL على كامل الشجرة (واجهة عربية أصلية).
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const WelcomeScreen(),
    );
  }
}
