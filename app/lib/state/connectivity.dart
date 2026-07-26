import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// حالة عزل الجهاز — إشارة صادقة عن الراديو (لا تُرسل أي طلب شبكي).
/// «معزول» = لا واي‑فاي ولا بيانات؛ «متصل» = راديو فعّال (تحذير).
///
/// ملاحظة: هذا يعكس حالة الراديو لا وجود إنترنت فعلي — وهو التحفّظ الصحيح
/// لأداة باردة: أي راديو مفتوح يُعدّ خطراً.
final isolationProvider = StreamProvider<bool>((ref) async* {
  final conn = Connectivity();
  bool isolated(List<ConnectivityResult> r) =>
      r.isEmpty || r.every((x) => x == ConnectivityResult.none);

  yield isolated(await conn.checkConnectivity());
  await for (final r in conn.onConnectivityChanged) {
    yield isolated(r);
  }
});
