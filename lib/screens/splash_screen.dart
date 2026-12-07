import 'package:flutter/material.dart';

import '../widgets/common.dart';

/// Logo VoluGreen: tunas kuning matahari di ubin hutan, sama dengan ikon aplikasi.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * .23),
      boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 24, offset: Offset(0, 10))],
    ),
    child: Image.asset('assets/brand/volugreen_icon.png', width: size, height: size, semanticLabel: 'Logo VoluGreen'),
  );
}

/// Layar pembuka setiap aplikasi dibuka: logo dan slogan di atas foto
/// pepohonan, selama sesi dipulihkan. Memanggil [onFinished] setelah animasi.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..forward().whenComplete(() {
      if (mounted) widget.onFinished();
    });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _step(double from, double to) => CurvedAnimation(
    parent: _c,
    curve: Interval(from, to, curve: kEase),
  );

  @override
  Widget build(BuildContext context) {
    final mark = _step(0, .45);
    final words = _step(.2, .65);
    return Scaffold(
      backgroundColor: kPage,
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFE3F1E1), kPage, Color(0xFFFFF6E0)],
              stops: [0, .55, 1],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 5),
                FadeTransition(opacity: words, child: const EyebrowPill('Aksi lingkungan bersama')),
                const SizedBox(height: 24),
                ScaleTransition(
                  scale: Tween(begin: .8, end: 1.0).animate(mark),
                  child: FadeTransition(opacity: mark, child: const BrandMark(size: 88)),
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: words,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, .3), end: Offset.zero).animate(words),
                    child: const Column(
                      children: [
                        Text.rich(
                          TextSpan(
                            text: 'VoluGreen',
                            children: [
                              TextSpan(
                                text: '.',
                                style: TextStyle(color: kSun),
                              ),
                            ],
                          ),
                          style: TextStyle(
                            color: Color(0xFF14211A),
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -2,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Aksi kecil hari ini, bumi lebih hijau esok',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: kInkSecondary, fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 6),
                FadeTransition(
                  opacity: words,
                  child: const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Text(
                      'Kelompok 3 Kelas D · PBP 2026',
                      style: TextStyle(color: kInkMuted, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kapsul putih kecil dengan titik hijau, penanda konteks di atas judul.
class EyebrowPill extends StatelessWidget {
  const EyebrowPill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: Color(0x141B4332), blurRadius: 16, offset: Offset(0, 4))],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: kLeaf),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: kLeaf, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: .2),
        ),
      ],
    ),
  );
}
