import 'package:flutter/material.dart';
import 'tokens.dart';

/// عناصر الكلاي‑مورفيزم لحِرز (نمط قسط `clay.dart`).
/// بطاقة بارزة، حقل غائر، زر ذهبي بطل — كلها على الأساس الكريمي.

/// بطاقة طينية بارزة.
class ClayCard extends StatelessWidget {
  const ClayCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = HZ.rMd,
    this.small = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: HZ.cream,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: small ? HZ.raisedSm : HZ.raised,
      ),
      child: child,
    );
  }
}

/// سطح غائر (حقول، أشرطة، خانات).
class ClayInset extends StatelessWidget {
  const ClayInset({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = HZ.rSm,
    this.glow = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;

  /// حدّ ذهبي رفيع (حقل نشِط).
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: HZ.cream,
        borderRadius: BorderRadius.circular(radius),
        border: glow ? Border.all(color: HZ.gold, width: 1.5) : null,
        // ظل غائر مُقلّد بحدّ داخلي مزدوج (Flutter لا يدعم inset shadow أصلاً).
        boxShadow: const [
          BoxShadow(color: Color(0x8CA09278), offset: Offset(3, 3), blurRadius: 7, spreadRadius: -3),
          BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(-3, -3), blurRadius: 7, spreadRadius: -3),
        ],
      ),
      child: child,
    );
  }
}

/// الزر الذهبي البطل (CTA).
class GoldButton extends StatelessWidget {
  const GoldButton(
      {super.key,
      required this.label,
      this.icon,
      this.imageAsset,
      this.onTap,
      this.danger = false});

  final String label;
  final IconData? icon;
  final String? imageAsset;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: danger
                ? const LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [Color(0xFFE88A92), Color(0xFFD25E68)])
                : HZ.goldGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x8CA09278), offset: Offset(5, 5), blurRadius: 12),
              BoxShadow(color: Color(0xFFFFFFFF), offset: Offset(-4, -4), blurRadius: 10),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (imageAsset != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset(imageAsset!, width: 30, height: 30, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
              ] else if (icon != null) ...[
                Icon(icon, size: 19, color: danger ? Colors.white : const Color(0xFF3A2E08)),
                const SizedBox(width: 8),
              ],
              Text(label,
                  style: HZ.sans(
                      size: 16,
                      w: FontWeight.w700,
                      c: danger ? Colors.white : const Color(0xFF3A2E08))),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر ثانوي طيني (شبح).
class GhostButton extends StatelessWidget {
  const GhostButton({super.key, required this.label, this.imageAsset, this.onTap});

  final String label;
  final String? imageAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: HZ.cream,
          borderRadius: BorderRadius.circular(16),
          boxShadow: HZ.raisedSm,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imageAsset != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(imageAsset!, width: 26, height: 26, fit: BoxFit.cover),
              ),
              const SizedBox(width: 9),
            ],
            Text(label, style: HZ.sans(size: 14, w: FontWeight.w600, c: HZ.ink)),
          ],
        ),
      ),
    );
  }
}
