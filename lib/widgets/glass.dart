import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Material kaca VoluGreen: permukaan putih buram di atas lanskap pagi.
///
/// Satu kurva gerak untuk seluruh aplikasi, durasi pendek untuk umpan balik.
const kEase = Cubic(0.22, 1, 0.36, 1);
const kFast = Duration(milliseconds: 160);

const kGlassFill = Color(0x9EFFFFFF); // putih 62%
const kGlassFillStrong = Color(0xD9FFFFFF); // putih 85%, untuk bar & lembar
const kGlassEdge = Color(0xB3FFFFFF); // tepi terang 70%
const kGlassShade = Color(0x0F18201B); // garis gelap 6% untuk definisi
const kGlassBlur = 24.0;

const _shadow = [BoxShadow(color: Color(0x0D18201B), blurRadius: 24, offset: Offset(0, 8))];

/// Lanskap pagi: langit pucat, kabut matahari, dan tiga lapis bukit hijau
/// lembut. Dilukis sekali, menjadi warna yang diambil oleh semua kaca.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: _MorningPainter(), child: SizedBox.expand()),
  );
}

class _MorningPainter extends CustomPainter {
  const _MorningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE6F0EE), Color(0xFFF3F1EA), Color(0xFFEEF1E8)],
          stops: [0, .55, 1],
        ).createShader(rect),
    );

    // Kabut matahari di kanan atas.
    final sun = Offset(w * .82, h * .1);
    canvas.drawCircle(
      sun,
      w * .9,
      Paint()
        ..shader = RadialGradient(colors: const [Color(0x99FFF4D6), Color(0x00FFF4D6)])
            .createShader(Rect.fromCircle(center: sun, radius: w * .9)),
    );

    /// Punggung bukit lewat titik-titik tak beraturan (x, y sebagai pecahan
    /// layar), dihaluskan dengan kurva melalui titik tengah antartitik.
    void hill(List<(double, double)> ridge, Color top, Color bottom) {
      final pts = [for (final (x, y) in ridge) Offset(w * x, h * y)];
      final path = Path()
        ..moveTo(0, h)
        ..lineTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length - 1; i++) {
        final mid = Offset.lerp(pts[i], pts[i + 1], .5)!;
        path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
      }
      path
        ..lineTo(pts.last.dx, pts.last.dy)
        ..lineTo(w, h)
        ..close();
      final topY = pts.map((p) => p.dy).reduce((a, b) => a < b ? a : b);
      final bounds = Rect.fromLTRB(0, topY, w, h);
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ).createShader(bounds),
      );
    }

    // Jauh: punggung panjang yang landai.
    hill(
      const [(-.1, .6), (.15, .55), (.4, .585), (.62, .53), (.85, .565), (1.1, .545)],
      const Color(0xFFD9E6DB),
      const Color(0xFFE5EDE3),
    );
    // Tengah: satu bukit besar di kiri, lembah di kanan.
    hill(
      const [(-.1, .7), (.12, .64), (.32, .66), (.55, .72), (.78, .69), (1.1, .67)],
      const Color(0xFFC3D8C6),
      const Color(0xFFD4E3D4),
    );
    // Dekat: lereng yang naik ke kanan.
    hill(
      const [(-.1, .86), (.2, .84), (.45, .815), (.7, .79), (.9, .775), (1.1, .785)],
      const Color(0xFFABC8B0),
      const Color(0xFFC0D6C2),
    );
  }

  @override
  bool shouldRepaint(_MorningPainter oldDelegate) => false;
}

/// Kartu kaca. Menggantikan [Card]: blur latar + isi putih 62% + tepi terang.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(4),
    this.radius = 16,
    this.clipBehavior,
  });

  final Widget child;
  final EdgeInsetsGeometry margin;
  final double radius;

  /// Diterima agar setara dengan [Card]; kaca selalu memotong isinya.
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: r, boxShadow: _shadow),
        child: ClipRRect(
          borderRadius: r,
          child: BackdropFilter.grouped(
            filter: ImageFilter.blur(sigmaX: kGlassBlur, sigmaY: kGlassBlur),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: kGlassFill,
                borderRadius: r,
                border: Border.all(color: kGlassEdge),
              ),
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bar kaca untuk navigasi bawah: blur penuh dengan garis terang di atas.
class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: BackdropFilter.grouped(
      filter: ImageFilter.blur(sigmaX: kGlassBlur, sigmaY: kGlassBlur),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: kGlassFillStrong,
          border: Border(top: BorderSide(color: kGlassShade)),
        ),
        child: child,
      ),
    ),
  );
}

/// Laci samping kaca: blur kuat agar isi halaman di belakangnya tidak terbaca.
class GlassDrawer extends StatelessWidget {
  const GlassDrawer({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
    child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40), child: child),
  );
}

/// Lembar kaca untuk isi bottom sheet.
class GlassSheet extends StatelessWidget {
  const GlassSheet({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: kGlassFillStrong,
          border: Border(top: BorderSide(color: kGlassEdge)),
        ),
        child: child,
      ),
    ),
  );
}

/// Transisi halaman yang membawa lanskapnya sendiri, sehingga halaman
/// transparan tidak menumpuk dengan halaman di bawahnya saat berpindah.
class GlassPageTransitionsBuilder extends PageTransitionsBuilder {
  const GlassPageTransitionsBuilder();

  static const _inner = FadeForwardsPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    Stack(fit: StackFit.expand, children: [const GlassBackdrop(), child]),
  );
}
