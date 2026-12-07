import 'package:flutter/material.dart';

import '../widgets/common.dart';
import '../widgets/photo_credits.dart';

/// Kebijakan privasi VoluGreen. Isinya sama dengan PRIVACY.md di repositori.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const updated = '8 Desember 2026';

  static const _sections = [
    (
      Icons.badge_outlined,
      'Data yang kami simpan',
      'Nama, email, nomor HP, dan kota domisili saat kamu mendaftar. Penyelenggara juga mengisi nama, jenis, '
          'dan deskripsi organisasi. Pendaftaran kegiatan, kehadiran, jam kontribusi, refleksi, dan laporan '
          'yang kamu kirim tersimpan agar riwayat dan dampakmu bisa ditampilkan.',
    ),
    (
      Icons.dns_outlined,
      'Tempat data disimpan',
      'Semua data akun dan kegiatan disimpan di server situs web VoluGreen (PWS Fasilkom UI) dan dikirim '
          'lewat HTTPS. Aplikasi hanya menyimpan token sesi di perangkatmu; token dihapus saat kamu keluar, '
          'dan cadangan otomatis Android untuk aplikasi ini dimatikan.',
    ),
    (
      Icons.my_location_outlined,
      'Lokasi perangkat',
      'Lokasi hanya diminta saat kamu menekan "Terdekat" di Jelajah, untuk mengurutkan kegiatan dari yang '
          'paling dekat. Perhitungan jarak dilakukan di perangkat dan lokasimu tidak dikirim ke server. '
          'Izin bisa dicabut kapan saja dari pengaturan HP.',
    ),
    (
      Icons.login_rounded,
      'Masuk dengan Google',
      'Bila kamu memilih masuk dengan Google, kami hanya menerima nama dan email terverifikasi dari Google '
          'untuk mencocokkan atau membuat akun. Kami tidak meminta akses ke kontak, Drive, atau data Google lain.',
    ),
    (
      Icons.visibility_outlined,
      'Siapa yang melihat datamu',
      'Penyelenggara melihat nama dan kontak pendaftar pada kegiatan mereka sendiri. Admin melihat data '
          'yang perlu untuk verifikasi dan moderasi. Data tidak dijual dan tidak dibagikan ke pengiklan. '
          'Aplikasi tidak memakai iklan, analitik, atau pelacak pihak ketiga.',
    ),
    (
      Icons.tune_rounded,
      'Kendali atas datamu',
      'Kamu bisa mengubah profil dan kata sandi dari tab Profil. Untuk meminta salinan atau penghapusan akun, '
          'kirim permintaan lewat "Laporkan masalah" di Profil; admin menindaklanjuti dalam 14 hari.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kebijakan privasi')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ForestHero(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined, color: kSun, size: 28),
              const SizedBox(height: 12),
              const Text(
                'Datamu dipakai untuk kegiatan relawan, bukan untuk iklan',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -.6, height: 1.2),
              ),
              const SizedBox(height: 8),
              Text('Berlaku sejak $updated', style: const TextStyle(color: kOnForestMuted, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (final (icon, title, body) in _sections)
          AppCard(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassIcon(icon, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kInk),
                        ),
                        const SizedBox(height: 4),
                        Text(body, style: const TextStyle(fontSize: 14, height: 1.5, color: kInkSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Kredit foto',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -.4, color: kInk),
        ),
        const SizedBox(height: 4),
        const Text(
          'Foto sampul kegiatan berasal dari Wikimedia Commons dan dipakai sesuai lisensinya. '
          'Foto pepohonan di layar masuk sama dengan situs web VoluGreen.',
          style: TextStyle(fontSize: 13, height: 1.5, color: kInkSecondary),
        ),
        const SizedBox(height: 12),
        AppCard(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, c) in photoCredits.indexed) ...[
                if (i > 0) const Divider(indent: 76),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset('assets/activities/${c.file}', width: 52, height: 40, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: kInk),
                            ),
                            Text(
                              '${c.author} · ${c.license}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: kInkMuted),
                            ),
                            SelectableText(c.source, maxLines: 1, style: const TextStyle(fontSize: 11, color: kGreen)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
