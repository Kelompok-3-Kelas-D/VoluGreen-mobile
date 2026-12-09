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
- Desain Figma (aplikasi mobile): https://www.figma.com/design/5fkRXxSESIFGCkPWho24Tr/VoluGreen-mobile---UI-UX-Design?node-id=0-1
- Video promosi: https://drive.google.com/drive/folders/1fz8E0g_2HJ4vKNnbVM0qBFsEUhugnZAB
- APK terbaru (v1.2.1): https://github.com/Kelompok-3-Kelas-D/VoluGreen-mobile/releases/latest/download/VoluGreen.apk
- APK Bitrise (halaman instal): https://app.bitrise.io/app/758a0ecc-56d4-453e-82a8-142c600535f2/installable-artifacts/e9c0d38682047bf2
- Halaman rilis: https://github.com/Kelompok-3-Kelas-D/VoluGreen-mobile/releases
- Kebijakan privasi: [PRIVACY.md](PRIVACY.md) (juga tersedia di aplikasi: Profil → Kebijakan privasi)

## 🎭 Peran Pengguna

| Peran | Kemampuan di aplikasi | Navigasi |
| --- | --- | --- |
| 🤝 Relawan | Jelajah & peta kegiatan, arsip, daftar/ubah/batalkan pendaftaran, riwayat & refleksi | Bottom navigation (Jelajah · Pendaftaran · Riwayat · Profil) |
| 🙋 Penyelenggara | Ajukan/ubah kegiatan, tinjau pendaftar, tandai kehadiran, catat dampak | Bottom navigation (Ringkasan · Kegiatan · Profil) |
| ⚙️ Admin | Verifikasi organisasi, moderasi kegiatan, kelola kategori, tangani laporan | Bottom navigation (Ringkasan · Organisasi · Moderasi · Laporan · Profil) |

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

## 🗺️ Modul 2 — Eksplorasi & Pemetaan

| File (`lib/screens/explore/`) | Isi |
| --- | --- |
| `explore_screen.dart` | Jelajah kegiatan: cari (`q`), filter kategori, kota, periode, dan rentang tanggal (`GET activities/`), tampilan daftar atau peta OpenStreetMap, urutan "Terdekat" memakai GPS perangkat |
| `activity_detail_screen.dart` | Detail kegiatan (`GET activities/<id>/`): sampul, jadwal, kuota, peta lokasi, simpan/hapus arsip (`PUT`/`DELETE bookmarks/<id>/`), tombol daftar dan laporkan |
| `bookmarks_screen.dart` | Arsip kegiatan yang disimpan relawan (`GET bookmarks/`) |

Tamu bisa membuka daftar, peta, dan detail tanpa masuk. Aksi daftar dan arsip meminta pengguna masuk dulu.

## 🤝 Modul 3 — Alur Relawan

| File (`lib/screens/volunteer/`) | Isi |
| --- | --- |
| `volunteer_shell.dart` | Navigasi bawah relawan: Jelajah, Pendaftaran, Riwayat, Profil |
| `register_form_screen.dart` | Form daftar kegiatan (`POST volunteer/activities/<id>/register/`) dan ubah data pendaftaran (`PATCH volunteer/registrations/<uuid>/`) |
| `registrations_screen.dart` | Daftar pendaftaran: ringkasan jumlah per status, cari, filter status (`?status=`), detail, ubah, dan batalkan (`…/cancel/`) |
| `history_screen.dart` | Riwayat partisipasi dan metrik dampak (total kegiatan, total jam) dari `GET volunteer/history/`, serta refleksi per kegiatan (`…/reflection/`) |
| `volunteer_ui.dart` | Komponen tampilan khusus relawan di atas token desain bersama |

## 🙋 Modul 4 — Dashboard Penyelenggara

| File (`lib/screens/organizer/`) | Isi |
| --- | --- |
| `organizer_models.dart` | Model `OrganizerSummary`, `ImpactReport`, `ActivityInput`, status kegiatan dan pendaftar, serta aturan validasi (`ActivityRules`, `ImpactRules`, `ApplicationRules`) yang sama dengan server |
| `organizer_service.dart` | `OrganizerService`: satu metode per endpoint `organizer/…` plus `categories/` untuk form |
| `organizer_shell.dart` | Navigasi bawah: Ringkasan, Kegiatan, Profil, dengan badge jumlah yang perlu ditindak |
| `organizer_summary_page.dart` | Dashboard: angka utama, diagram status kegiatan, pintasan ke kegiatan (`GET organizer/summary/`) |
| `organizer_activities_screen.dart` | Daftar kegiatan milik penyelenggara: filter status, cari, ubah/hapus draft, buka pendaftar dan dampak |
| `activity_form_screen.dart` | Form ajukan/ubah kegiatan (`POST`/`PUT organizer/activities/`) dengan pilihan kategori, tanggal, kuota, dan validasi lokal |
| `applications_screen.dart` | Tinjau pendaftar (`…/applications/`): terima/tolak sebelum acara, tandai hadir/tidak hadir setelahnya (`PATCH organizer/applications/<uuid>/`) |
| `impact_screen.dart` | Catat dan ubah dampak kegiatan (sampah, pohon, area) lewat `GET`/`PUT …/impact/` |
| `organizer_widgets.dart` | Diagram status bertumpuk dan dialog tolak pendaftar dengan catatan |

## ⚙️ Modul 5 — Admin Panel & Integrasi Data

| File (`lib/screens/admin/`) | Isi |
| --- | --- |
| `admin_models.dart` | Model `AdminSummary`, `Organization`, `ModerationItem`, `UserReport` + aturan validasi yang sama dengan server |
| `admin_service.dart` | `AdminService`: satu metode per endpoint `admin/…` (10 endpoint) |
| `admin_shell.dart` | Navigasi bawah dengan badge jumlah antrean |
| `admin_summary_page.dart` | Dashboard: kartu ringkasan, diagram status, daftar "perlu tindakan" |
| `organizations_page.dart` | Verifikasi organisasi: filter status (`?status=`), cari, detail, setujui/tolak |
| `activity_moderation_page.dart` | Moderasi kegiatan dua sumber (`organizer`/`moderation`) + catatan moderator |
| `categories_page.dart` | CRUD kategori, aktif/nonaktif, validasi lokal + galat server |
| `reports_page.dart` | Laporan pengguna: filter status, ubah status (`PATCH`) |
| `report_form_screen.dart` | Form laporan (`POST admin/reports/`) untuk semua pengguna, dari Profil dan detail kegiatan |

Tes: `test/admin/` (model, service dengan backend tiruan, widget). Tes live ke server lokal:
`flutter test test/admin/admin_live_api_test.dart --dart-define=API_BASE=http://127.0.0.1:8000 --dart-define=ADMIN_TOKEN=<token staff>`

## ✨ Pengalaman aplikasi

- **Layar pembuka dan layar masuk**: hijau hutan dengan foto pepohonan yang sama dengan situs web, judul "Aksi kecil hari ini, bumi lebih hijau esok." beraksen kuning, form di kartu putih, dan kartu "Mulai aksimu" untuk menjelajah tanpa masuk.
- **Daftar lalu masuk**: setelah akun dibuat, aplikasi kembali ke layar masuk dengan email dan kata sandi sudah terisi, jadi pengguna cukup menekan Masuk.
- **Tab bar kaca**: tab bar hijau hutan transparan yang mengambang di bawah layar. Setiap tab menampilkan ikon dan namanya, dan tab aktif berwarna kuning.
- **Foto kegiatan**: setiap kegiatan memakai foto asli sesuai kategorinya (bersih pantai dan sungai, mangrove, pengelolaan sampah, pertanian perkotaan, konservasi, edukasi) di kartu Jelajah, detail kegiatan, dan sebagai latar kartu kegiatan penyelenggara. Foto berasal dari Wikimedia Commons (domain publik, CC BY, CC BY-SA); nama pembuat dan lisensinya tercantum di halaman **Kebijakan privasi** bagian **Kredit foto** dan di `lib/widgets/photo_credits.dart`.
- **Fitur perangkat (hardware)**:
  - GPS: tombol **Terdekat** di Jelajah meminta izin lokasi, mengurutkan kegiatan dari yang paling dekat, menampilkan jaraknya, dan menandai posisimu di peta. Jarak dihitung di perangkat dan lokasi tidak dikirim ke server.
  - Getaran (haptic): umpan balik saat berpindah tab, saat lokasi ditemukan, dan saat aksi berhasil disimpan.
- **Masuk dengan Google** (Android): memakai endpoint `POST auth/google/` di Django. Email yang sudah terdaftar masuk ke akunnya; email baru dibuat sebagai relawan.

## 🔒 Privasi dan keamanan

- Aplikasi tidak memakai iklan, analitik, atau pelacak pihak ketiga. Rincian lengkap ada di [PRIVACY.md](PRIVACY.md) dan di halaman **Kebijakan privasi** di aplikasi.
- Semua koneksi wajib HTTPS (`usesCleartextTraffic="false"`), dan cadangan otomatis Android dimatikan (`allowBackup="false"`) agar token sesi tidak tersalin ke cloud.
- Token sesi dihapus dari perangkat saat keluar, dan akun Google juga dilepas.
- Izin lokasi hanya diminta saat tombol **Terdekat** ditekan.
- Kunci penandatangan APK tidak disimpan di repositori. CI membacanya dari secret.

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

## 📦 Rilis APK

APK dibangun otomatis, jadi laptop tidak perlu memasang Android SDK.

**GitHub Release** (`.github/workflows/release.yml`)
- Setiap push ke `main` menjalankan analisis, tes, dan build APK. Hasilnya bisa diunduh dari tab **Actions**.
- Setiap tag `v*` (misalnya `git tag v1.0.1 && git push origin v1.0.1`) juga memasang `VoluGreen.apk` di halaman **Releases**.

**Bitrise** (`bitrise.yml`)
1. Masuk ke https://app.bitrise.io dengan akun GitHub, lalu pilih **Add new app**.
2. Pilih repositori `Kelompok-3-Kelas-D/VoluGreen-mobile` dan branch `main`. Bitrise otomatis memakai `bitrise.yml` dari repositori.
3. Jalankan workflow `release-apk` dengan **Start build**. Setelah selesai, `VoluGreen.apk` ada di tab **Artifacts**. Aktifkan **Public install page** lalu salin tautannya ke bagian Tautan di atas.

**Kunci rilis (opsional, disarankan)**
Agar APK dari GitHub dan Bitrise memakai tanda tangan yang sama (wajib untuk masuk dengan Google), simpan keystore rilis sebagai:
- GitHub, di **Settings → Secrets and variables → Actions**: `ANDROID_KEYSTORE_BASE64` (isi file `.jks` dalam base64), `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`.
- Bitrise, di **App settings → Code signing → Android keystore**: unggah file `.jks` beserta password dan alias.

Tanpa kunci rilis, APK ditandatangani kunci debug. APK tetap bisa dipasang, tetapi tanda tangannya berubah tiap build.

## 🔑 Mengaktifkan masuk dengan Google

1. Di https://console.cloud.google.com, buat project lalu buka **APIs & Services → Credentials**.
2. Buat **OAuth client ID** tipe **Web application**. Salin client ID-nya.
3. Buat **OAuth client ID** tipe **Android** dengan package `com.kelompok3d.volugreen` dan SHA-1 dari keystore rilis.
4. Server Django: set env `GOOGLE_CLIENT_IDS=<client ID web>` di PWS.
5. Build aplikasi: GitHub **Settings → Variables → Actions** `GOOGLE_SERVER_CLIENT_ID=<client ID web>`, atau env yang sama di Bitrise, atau `flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<client ID web>`.

Tombol **Lanjutkan dengan Google** hanya tampil bila build membawa client ID.
