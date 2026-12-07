import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Identitas VoluGreen, sama dengan situs web: hutan hijau tua, aksen
/// kuning matahari, dan foto pepohonan. Kerangka aplikasi tetap terang
/// (latar abu-hijau, kartu putih) supaya isi mudah dibaca.
const kForest = Color(0xFF0F3D2C);
const kForestDeep = Color(0xFF0A2C20);
const kSun = Color(0xFFF5CE4A);
const kSunInk = Color(0xFF1C2A1F);

/// Latar halaman bergaya daftar berkelompok iOS.
const kPageTint = Color(0xFFF1F4F1);

const kSurfaceLine = Color(0x1418201B); // tinta 8%
const kControlLine = Color(0x2418201B); // tinta 14%, batas kontrol
const kControlFill = Color(0xFFEDF1ED);

/// Teks di atas hutan.
const kOnForest = Colors.white;
const kOnForestMuted = Color(0xB8FFFFFF);
const kGlassOnForest = Color(0x1FFFFFFF);

/// Satu kurva gerak untuk seluruh aplikasi.
const kEase = Cubic(0.22, 1, 0.36, 1);

const _shadow = [
  BoxShadow(color: Color(0x0F0F3D2C), blurRadius: 24, offset: Offset(0, 8)),
  BoxShadow(color: Color(0x0A0F3D2C), blurRadius: 2, offset: Offset(0, 1)),
];

/// Kartu standar: putih, sudut 20, bayangan lembut, garis setipis rambut.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(4),
    this.radius = 20,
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
          border: Border.all(color: kSurfaceLine, width: .5),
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

/// Penanda bahwa widget berada di atas [ForestHero], agar isi seperti
/// deretan angka memakai warna terang.
class OnForest extends InheritedWidget {
  const OnForest({super.key, required super.child});

  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<OnForest>() != null;

  @override
  bool updateShouldNotify(OnForest oldWidget) => false;
}

/// Momen utama tiap halaman: panel hutan dengan foto pepohonan seperti
/// sampul situs web. Teks di dalamnya otomatis putih.
class ForestHero extends StatelessWidget {
  const ForestHero({
    super.key,
    required this.child,
    this.margin = EdgeInsets.zero,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Padding(
    padding: margin,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x330F3D2C), blurRadius: 24, offset: Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            const Positioned.fill(child: ForestBackdrop()),
            Padding(
              padding: padding,
              child: OnForest(
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: kOnForest),
                  child: IconTheme.merge(data: const IconThemeData(color: kOnForestMuted), child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Foto pepohonan yang diselimuti hijau hutan. Dipakai hero, layar pembuka,
/// dan layar masuk.
class ForestBackdrop extends StatelessWidget {
  const ForestBackdrop({super.key, this.alignment = const Alignment(0, -0.4), this.strength = .82});

  final Alignment alignment;

  /// Kepekatan selubung hijau (0 = foto polos, 1 = hijau penuh).
  final double strength;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: kForest),
      Image.asset(
        'assets/volugreen_auth.jpg',
        fit: BoxFit.cover,
        alignment: alignment,
        errorBuilder: (_, _, _) => const SizedBox(),
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              kForest.withValues(alpha: strength),
              kForestDeep.withValues(alpha: (strength + .1).clamp(0, 1)),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Ikon di dalam ubin kaca berwarna, seperti ikon pengaturan iOS.
class GlassIcon extends StatelessWidget {
  const GlassIcon(this.icon, {super.key, this.color = const Color(0xFF1F7A52), this.size = 36});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(color, Colors.white, .28)!;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * .3),
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [light, color]),
        border: Border.all(color: const Color(0x40FFFFFF), width: .8),
        boxShadow: [BoxShadow(color: color.withValues(alpha: .28), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Icon(icon, size: size * .52, color: Colors.white),
    );
  }
}

/// Satu tab di [GlassTabBar].
class GlassTab {
  const GlassTab({required this.icon, required this.selectedIcon, required this.label, this.badge = 0});
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badge;
}

/// Tab bar kaca mengambang di bawah layar, dipakai semua peran.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({super.key, required this.tabs, required this.index, required this.onSelect});

  final List<GlassTab> tabs;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [BoxShadow(color: Color(0x1F0F3D2C), blurRadius: 32, offset: Offset(0, 12))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              color: const Color(0xD9FFFFFF),
              border: Border.all(color: const Color(0xCCFFFFFF)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _GlassTabButton(
                      tab: tabs[i],
                      selected: i == index,
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onSelect(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _GlassTabButton extends StatelessWidget {
  const _GlassTabButton({required this.tab, required this.selected, required this.onTap});
  final GlassTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? kForest : const Color(0xFF6B756E);
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: kEase,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: selected ? const Color(0x2417694A) : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: tab.badge > 0,
                label: Text('${tab.badge}'),
                backgroundColor: const Color(0xFFD9483B),
                child: Icon(selected ? tab.selectedIcon : tab.icon, size: 22, color: color),
              ),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                  letterSpacing: -.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// App bar halaman utama tiap tab: judul besar rata kiri seperti iOS.
PreferredSizeWidget largeTitleBar(String title, {List<Widget>? actions}) => AppBar(
  toolbarHeight: 64,
  titleSpacing: 20,
  centerTitle: false,
  actions: actions,
  title: Text(
    title,
    style: const TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: Color(0xFF18201B),
    ),
  ),
);

/// Pembungkus lama, kini tanpa dekorasi karena tab bar menggambar dirinya sendiri.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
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
