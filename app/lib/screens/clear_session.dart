import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/clay.dart';
import '../core/theme/tokens.dart';
import '../state/session.dart';

/// ورقة تأكيد مسح الجلسة — تحذير واعٍ قبل حذف المحافظ من الذاكرة نهائياً.
void showClearSessionSheet(BuildContext context, WidgetRef ref, {required bool verified}) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: HZ.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: HZ.cream,
              borderRadius: BorderRadius.circular(17),
              boxShadow: HZ.raisedSm,
            ),
            child: const Icon(Icons.warning_amber_rounded, color: HZ.danger, size: 28),
          ),
          const SizedBox(height: 14),
          Text('ستُحذف جميع المحافظ نهائياً',
              style: HZ.serif(size: 23), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'حِرز لا يحفظ شيئاً. عند الخروج تختفي الكلمات من الذاكرة ولا يمكن استرجاعها.',
            style: HZ.sans(size: 13, c: HZ.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text('هل طبعت أو كتبت نسختك الاحتياطية؟',
              style: HZ.sans(size: 13, w: FontWeight.w700, c: HZ.ink),
              textAlign: TextAlign.center),
          const SizedBox(height: 20),
          GoldButton(
            label: 'نعم، طبعتُها — امسح كل شيء',
            danger: true,
            onTap: () {
              ref.read(walletSessionProvider.notifier).clear();
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
          const SizedBox(height: 10),
          GhostButton(label: 'رجوع', onTap: () => Navigator.pop(context)),
        ],
      ),
    ),
  );
}
