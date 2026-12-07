import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Identitas VoluGreen: halaman terang bernuansa mint, kartu putih yang
/// melayang, hijau daun untuk momen utama, dan hijau hutan untuk aksi.
const kForest = Color(0xFF1B4332);
const kForestDeep = Color(0xFF12301F);
const kSun = Color(0xFFF5CE4A);
const kSunInk = Color(0xFF1C2A1F);

/// Hijau hutan situs web (`--green-deep`), dipakai untuk selubung foto.
const kWebForest = Color(0xFF0A382A);

/// Hijau daun untuk panel sorotan; teks putih di atasnya tetap terbaca.
const kLeaf = Color(0xFF1F8A53);
const kLeafDeep = Color(0xFF0F5E37);

/// Mint lembut untuk ubin ikon dan chip.
const kMint = Color(0xFFE4F1E2);

/// Latar halaman: putih dengan sedikit rona mint.
const kPageTint = Color(0xFFF3F7F1);

const kSurfaceLine = Color(0x0F18201B); // tinta 6%
const kControlLine = Color(0x1F18201B); // tinta 12%, batas kontrol
const kControlFill = Color(0xFFEDF3EC);

/// Teks di atas panel hijau.
const kOnForest = Colors.white;
const kOnForestMuted = Color(0xC7FFFFFF);
const kGlassOnForest = Color(0x24FFFFFF);

/// Satu kurva gerak untuk seluruh aplikasi.
const kEase = Cubic(0.22, 1, 0.36, 1);

const _shadow = [
  BoxShadow(color: Color(0x0D1B4332), blurRadius: 28, offset: Offset(0, 10)),
  BoxShadow(color: Color(0x081B4332), blurRadius: 3, offset: Offset(0, 1)),
];

/// Kartu standar: putih, sudut 20, bayangan lembut, garis setipis rambut.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(4),
    this.radius = 22,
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

/// Momen utama tiap halaman: foto pepohonan dari situs web yang diselimuti
/// hijau hutan. Teks di dalamnya otomatis putih.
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
        boxShadow: const [BoxShadow(color: Color(0x2E0F5E37), blurRadius: 28, offset: Offset(0, 14))],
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
                  child: IconTheme.merge(
                    data: const IconThemeData(color: kOnForestMuted),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Foto pepohonan situs web yang diselimuti hijau hutan. Dipakai hero,
/// layar pembuka, dan layar masuk.
class ForestBackdrop extends StatelessWidget {
  const ForestBackdrop({super.key, this.alignment = const Alignment(0, -0.4), this.strength = .78});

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
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              kWebForest.withValues(alpha: strength - .08),
              kWebForest.withValues(alpha: (strength + .14).clamp(0, 1)),
            ],
          ),
        ),
      ),
    ],
  );
}

/// Panel kaca buram seperti kartu login dan kartu "Mulai aksimu" di situs
/// web: blur di belakangnya, garis tepi terang, dan bayangan lembut.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.dark = false,
    this.radius = 28,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;

  /// Gelap: hijau hutan transparan berteks putih. Terang: putih susu.
  final bool dark;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        color: dark ? const Color(0xBD0A382A) : const Color(0xD6FFFFFF),
        border: Border.all(color: dark ? const Color(0x4DFFFFFF) : const Color(0xB8FFFFFF)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark ? const [Color(0xC70E4A37), Color(0xB30A382A)] : const [Color(0xE6FFFFFF), Color(0xC7FFFFFF)],
        ),
      ),
      child: dark
          ? OnForest(
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: kOnForest),
                child: IconTheme.merge(
                  data: const IconThemeData(color: kOnForestMuted),
                  child: child,
                ),
              ),
            )
          : child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [BoxShadow(color: Color(0x38000000), blurRadius: 48, offset: Offset(0, 20))],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20), child: body),
      ),
    );
  }
}

/// Kapsul kaca gelap dengan ikon tunas kuning, seperti "Ayo jaga lingkungan"
/// di situs web.
class SproutPill extends StatelessWidget {
  const SproutPill(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0x1FFFFFFF),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: const Color(0x26FFFFFF)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.spa_outlined, size: 16, color: kSun),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Ikon garis di ubin mint bersudut lembut, seperti pintasan di beranda.
class GlassIcon extends StatelessWidget {
  const GlassIcon(this.icon, {super.key, this.color = kLeaf, this.size = 36});

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .32),
      color: Color.alphaBlend(color.withValues(alpha: .12), Colors.white),
    ),
    child: Icon(icon, size: size * .52, color: color),
  );
}

/// Satu tab di [GlassTabBar].
class GlassTab {
  const GlassTab({required this.icon, required this.selectedIcon, required this.label, this.badge = 0});
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badge;
}

/// Tab bar kaca hijau hutan yang mengambang di bawah layar. Setiap tab
/// menampilkan ikon dan namanya; tab aktif berwarna kuning matahari dengan
/// sorotan kaca di belakangnya.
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
        boxShadow: const [BoxShadow(color: Color(0x400A382A), blurRadius: 32, offset: Offset(0, 14))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 72,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xE6124A37), Color(0xF20A382A)],
              ),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Row(
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Expanded(
                    child: _GlassTabButton(
                      key: ValueKey('tab-${tabs[i].label}'),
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
  const _GlassTabButton({super.key, required this.tab, required this.selected, required this.onTap});
  final GlassTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? kSun : const Color(0xB3FFFFFF);
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: kEase,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            color: selected ? const Color(0x24FFFFFF) : Colors.transparent,
            border: Border.all(color: selected ? const Color(0x29FFFFFF) : Colors.transparent),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                isLabelVisible: tab.badge > 0,
                label: Text('${tab.badge}'),
                backgroundColor: const Color(0xFFE5533D),
                child: Icon(selected ? tab.selectedIcon : tab.icon, size: 22, color: color),
              ),
              const SizedBox(height: 4),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// App bar halaman utama tiap tab: judul besar rata kiri.
PreferredSizeWidget largeTitleBar(String title, {List<Widget>? actions}) => AppBar(
  toolbarHeight: 68,
  titleSpacing: 24,
  centerTitle: false,
  actions: actions,
  // Judul panjang seperti "Dashboard penyelenggara" diperkecil, tidak dipotong.
  title: FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      title,
      style: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
        color: Color(0xFF14211A),
      ),
    ),
  ),
);

/// App bar sapaan: inisial dalam lingkaran, sapaan kecil, lalu nama.
PreferredSizeWidget greetingBar(String name, {String eyebrow = 'Halo, relawan', List<Widget>? actions}) => AppBar(
  toolbarHeight: 72,
  titleSpacing: 24,
  centerTitle: false,
  actions: actions,
  title: Row(
    children: [
      CircleAvatar(
        radius: 22,
        backgroundColor: kMint,
        child: Text(
          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: const TextStyle(color: kForest, fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow,
              style: const TextStyle(color: Color(0xFF6B756E), fontSize: 12, fontWeight: FontWeight.w500),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF14211A),
                fontSize: 17,
                fontWeight: FontWeight.w800,
                letterSpacing: -.4,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

/// Judul dua warna: [lead] gelap, [accent] hijau daun, lalu [tail].
class HeadlineText extends StatelessWidget {
  const HeadlineText(this.lead, this.accent, {super.key, this.tail = '', this.size = 30});
  final String lead;
  final String accent;
  final String tail;
  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: lead,
      children: [
        TextSpan(
          text: accent,
          style: const TextStyle(color: kLeaf),
        ),
        TextSpan(text: tail),
      ],
    ),
    style: TextStyle(
      color: const Color(0xFF14211A),
      fontSize: size,
      height: 1.1,
      fontWeight: FontWeight.w800,
      letterSpacing: -size * .04,
    ),
  );
}

/// Tombol utama berbentuk kapsul hijau hutan dengan lingkaran panah di
/// ujung kanan.
class ArrowPillButton extends StatelessWidget {
  const ArrowPillButton({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(minimumSize: const Size(0, 56), padding: const EdgeInsets.only(left: 24, right: 6)),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x26FFFFFF)),
          child: const Icon(Icons.arrow_forward_rounded, size: 20),
        ),
      ],
    ),
  );
}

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
