# 🌱 VoluGreen Mobile

**VoluGreen Mobile** adalah platform yang menghubungkan masyarakat dengan komunitas/organisasi untuk kegiatan volunteer *sustainable living*. Aplikasi ini adalah klien dari web service Django REST Framework milik proyek web yang telah dibuat sebelumnya.

## 👥 Anggota Kelompok 3 Kelas D

| Nama | NPM |
| --- | --- |
| Aqila Zoya Yuwono | 2506620293 |
| Felisha Angeline | 2506656740 |
| Micguel Katili | 2506588065 |
| Muhammad Syamil | 2506547746 |
| Rayhan Fairuz Aqram | 2506586186 |

## 💡 Deskripsi Aplikasi

Relawan dapat mencari dan mendaftar kegiatan seperti aksi bersih lingkungan, urban farming, dan penanaman pohon. Penyelenggara mengelola lowongan dan kehadiran relawan serta mencatat dampak kegiatan. Admin memverifikasi penyelenggara dan memoderasi konten.

## 🔗 Tautan

- Repositori web (Django + REST API): https://github.com/Kelompok-3-Kelas-D/VoluGreen
- Situs web / server API (PWS): https://rayhan-fairuz51-volugreen.pws.cs.ui.ac.id/
- Desain Figma: https://www.figma.com/design/ffTeu2AFsZg3GF3bK5UDJX/VoluGreen---UI-UX-Design
- APK: _menyusul_

## 🎭 Peran Pengguna

| Peran | Kemampuan di aplikasi | Navigasi |
| --- | --- | --- |
| 🤝 Relawan | Jelajah & peta kegiatan, arsip, daftar/ubah/batalkan pendaftaran, riwayat & refleksi | Bottom navigation (Jelajah · Pendaftaran · Riwayat · Profil) |
| 🙋 Penyelenggara | Ajukan/ubah kegiatan, tinjau pendaftar, tandai kehadiran, catat dampak | Bottom navigation (Ringkasan · Kegiatan · Profil) |
| ⚙️ Admin | Verifikasi organisasi, moderasi kegiatan, kelola kategori, tangani laporan | Navigation drawer |

Tamu (belum masuk) dapat melihat daftar, peta, dan detail kegiatan.

## 🧩 Modul & Pembagian Tugas

| Modul | Penanggung jawab | Folder | Endpoint (`/api/v1/…`) |
| --- | --- | --- | --- |
| 1. Autentikasi & Profil | Syamil | `lib/screens/auth`, `lib/screens/profile_screen.dart`, `lib/core/auth_provider.dart` | `auth/register/` `auth/login/` `auth/logout/` `auth/me/` (GET, PATCH) `auth/password/` |
| 2. Eksplorasi & Pemetaan | Felisha | `lib/screens/explore` | `categories/` `activities/` `activities/<id>/` `bookmarks/` `bookmarks/<id>/` (PUT, DELETE) |
| 3. Alur Relawan | Micguel | `lib/screens/volunteer` | `volunteer/registrations/` `volunteer/activities/<id>/register/` `volunteer/registrations/<uuid>/` (GET, PATCH) `…/cancel/` `…/reflection/` `volunteer/history/` |
| 4. Dashboard Penyelenggara | Zoya | `lib/screens/organizer` | `organizer/summary/` `organizer/activities/` (GET, POST) `organizer/activities/<id>/` (GET, PUT, DELETE) `…/applications/` `…/impact/` (GET, PUT) `organizer/applications/<uuid>/` (PATCH) |
| 5. Admin Panel & Integrasi Data | Rayhan | `lib/screens/admin` | `admin/summary/` `admin/categories/` `admin/categories/<id>/` `admin/organizations/` `admin/organizations/<id>/decision/` `admin/activities/` `admin/activities/<organizer\|moderation>/<id>/decision/` `admin/reports/` (GET, POST) `admin/reports/<id>/` (PATCH) |

Kode bersama: `lib/core` (klien HTTP, model, state sesi) dan `lib/widgets` (daftar async, chip status, dialog).

## 🌱 Modul 1 — Autentikasi & Profil

- Relawan dan penyelenggara bisa mendaftar dari aplikasi. Relawan mengisi kota domisili, sementara penyelenggara memilih jenis organisasi dan menunggu verifikasi admin.
- Pengguna masuk dengan email atau username. Aplikasi membuka beranda sesuai peran akun, termasuk panel admin untuk akun staf yang sudah ada.
- Profil menampilkan data akun dan status verifikasi organisasi. Relawan dan penyelenggara bisa mengubah profil, dan semua peran bisa mengganti kata sandi atau keluar.
- Aplikasi memulihkan sesi saat dibuka dan menyimpan token pengganti setelah kata sandi diperbarui. Tamu bisa membuka Jelajah dari layar masuk.

## ⚙️ Modul 5 — Admin Panel & Integrasi Data

| File (`lib/screens/admin/`) | Isi |
| --- | --- |
| `admin_models.dart` | Model `AdminSummary`, `Organization`, `ModerationItem`, `UserReport` + aturan validasi yang sama dengan server |
| `admin_service.dart` | `AdminService`: satu metode per endpoint `admin/…` (10 endpoint) |
| `admin_shell.dart` | Navigation drawer dengan badge jumlah antrean |
| `admin_summary_page.dart` | Dashboard: kartu ringkasan, diagram status, daftar "perlu tindakan" |
| `organizations_page.dart` | Verifikasi organisasi: filter status (`?status=`), cari, detail, setujui/tolak |
| `activity_moderation_page.dart` | Moderasi kegiatan dua sumber (`organizer`/`moderation`) + catatan moderator |
| `categories_page.dart` | CRUD kategori, aktif/nonaktif, validasi lokal + galat server |
| `reports_page.dart` | Laporan pengguna: filter status, ubah status (`PATCH`) |
| `report_form_screen.dart` | Form laporan (`POST admin/reports/`) untuk semua pengguna, dari Profil dan detail kegiatan |

Tes: `test/admin/` (model, service dengan backend tiruan, widget). Tes live ke server lokal:
`flutter test test/admin/admin_live_api_test.dart --dart-define=API_BASE=http://127.0.0.1:8000 --dart-define=ADMIN_TOKEN=<token staff>`

## 🔌 Integrasi dengan Django

- Autentikasi **token**: `POST auth/login/` mengembalikan `token`, dikirim sebagai header `Authorization: Token <token>` (disimpan di `shared_preferences`; 401 otomatis mengeluarkan pengguna).
- Validasi ditangani server dan dikembalikan sebagai `{"detail": "...", "errors": {"field": ["..."]}}`; form menampilkan pesan per kolom.
- Peta memakai OpenStreetMap lewat `flutter_map`.

## ▶️ Menjalankan

1. Jalankan `flutter pub get`.
2. Buka emulator atau hubungkan perangkat, lalu jalankan `flutter run`. Aplikasi memakai server PWS secara default.
3. Untuk memakai server lain, berikan alamat backend yang menyediakan `/api/v1/` melalui `flutter run --dart-define=API_BASE=<alamat-server>`.
4. Jalankan `flutter analyze` dan `flutter test` untuk memeriksa aplikasi.

Untuk uji lokal di browser, jalankan `flutter run -d chrome`. Server pengembangan Flutter meneruskan permintaan `/api/v1/` ke PWS melalui konfigurasi `web_dev_config.yaml`.
