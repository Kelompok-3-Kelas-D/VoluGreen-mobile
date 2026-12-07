import 'package:flutter/material.dart';

/// Ilustrasi sampul bawaan sesuai kategori kegiatan. Backend belum menyimpan
/// foto, jadi setiap kategori punya dua ilustrasi dan pilihannya bergantung
/// pada id agar kartu bersebelahan tidak kembar.
String activityCoverAsset(String kategori, int id) {
  final k = kategori.toLowerCase();
  bool has(List<String> words) => words.any(k.contains);
  final scene = has(['mangrove'])
      ? 'mangrove'
      : has(['pantai', 'sungai', 'bersih', 'pesisir'])
      ? 'pantai'
      : has(['sampah', 'daur', 'recycle'])
      ? 'sampah'
      : has(['pertanian', 'kebun', 'urban', 'tani'])
      ? 'kebun'
      : has(['konservasi', 'hutan', 'satwa'])
      ? 'konservasi'
      : has(['edukasi', 'kampanye', 'belajar'])
      ? 'edukasi'
      : 'alam';
  return 'assets/activities/${scene}_${id.isOdd ? 2 : 1}.jpg';
}

/// Gambar sampul kegiatan. [scrim] menggelapkan bagian bawah agar teks putih
/// di atasnya terbaca.
class ActivityCover extends StatelessWidget {
  const ActivityCover({
    super.key,
    required this.kategori,
    required this.id,
    this.height = 148,
    this.scrim = false,
    this.child,
  });

  final String kategori;
  final int id;
  final double height;
  final bool scrim;

  /// Isi di atas gambar, misalnya chip kategori atau judul.
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          activityCoverAsset(kategori, id),
          fit: BoxFit.cover,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFE4F1E2)),
        ),
        if (scrim)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.25, 1],
                colors: [Color(0x00000000), Color(0xB30B2418)],
              ),
            ),
          ),
        ?child,
      ],
    ),
  );
}

/// Label kecil berbentuk kapsul putih di atas sampul.
class CoverPill extends StatelessWidget {
  const CoverPill(this.label, {super.key, this.icon, this.color = const Color(0xFF14211A)});
  final String label;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xF2FFFFFF),
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 2))],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
