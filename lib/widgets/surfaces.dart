import 'package:flutter/material.dart';

/// Permukaan VoluGreen di atas latar putih: kartu putih dengan garis tipis
/// dan bayangan lembut, bar navigasi dengan garis atas, dan lembar detail.
const kSurfaceLine = Color(0x1418201B); // tinta 8%
const kControlLine = Color(0x2418201B); // tinta 14%, batas kontrol
const kControlFill = Color(0xFFF4F5F3);

/// Satu kurva gerak untuk seluruh aplikasi.
const kEase = Cubic(0.22, 1, 0.36, 1);

const _shadow = [BoxShadow(color: Color(0x0A18201B), blurRadius: 16, offset: Offset(0, 4))];

/// Kartu standar. Menggantikan [Card] agar radius, garis, dan bayangan
/// seragam di semua layar.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(4),
    this.radius = 16,
    this.clipBehavior,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final double radius;

  /// Diterima agar setara dengan [Card]; kartu selalu memotong isinya.
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: r,
          border: Border.all(color: kSurfaceLine),
          boxShadow: _shadow,
        ),
        child: ClipRRect(
          borderRadius: r,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// Bar navigasi bawah: putih dengan garis tipis di atas.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(top: BorderSide(color: kSurfaceLine)),
    ),
    child: child,
  );
}

/// Isi bottom sheet: sudut atas 24 dan pegangan geser.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    child: ColoredBox(color: Colors.white, child: child),
  );
}
