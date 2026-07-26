import 'package:flutter/material.dart';
import '../core/theme/tokens.dart';

/// شريط تقدّم الخطوات (نقاط ذهبية غائرة).
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.total, required this.active});
  final int total;
  final int active; // 1-based

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: i <= active ? HZ.goldGradient : null,
                  color: i <= active ? null : HZ.cream,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: i <= active ? null : HZ.raisedSm,
                ),
              ),
            ),
            if (i < total) const SizedBox(width: 5),
          ],
        ],
      ),
    );
  }
}
