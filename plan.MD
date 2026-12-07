# VoluGreen Mobile — Implementation Plan: Modul 3 (Alur Relawan / Volunteer Flow)

## 1. Mission & Project Context

**VoluGreen Mobile** connects citizens with environmental communities and organizations for sustainable-living volunteer activities (cleanups, urban farming, tree planting). It is the Flutter mobile client for the Django REST Framework backend deployed at:
- **Live Web Reference & API Host:** https://rayhan-fairuz51-volugreen.pws.cs.ui.ac.id/
- **Backend Web Repository:** https://github.com/Kelompok-3-Kelas-D/VoluGreen

This plan specifies the complete UI/UX redesign and functional refinement for **Modul 3: Alur Relawan (Volunteer Flow)** — owned by **Micguel** — inside `lib/screens/volunteer/`.

### Language Convention
- **Code comments & docstrings (`///` and `//`):** Write in clear, idiomatic **English** on classes, widgets, methods, and non-trivial helpers.
- **User-facing UI strings (labels, buttons, empty states, snackbars, placeholders):** Keep in **Bahasa Indonesia** so the module integrates seamlessly with the rest of VoluGreen Mobile and the Indonesian validation/status messages returned by the Django API.

---

## 2. Strict Scope & Non-Negotiable File Boundaries

To guarantee **zero Git merge conflicts** with teammates working on Modules 1, 2, 4, and 5, you must obey these strict file boundaries:

### Allowed Files (Inside `lib/screens/volunteer/` ONLY)
1. `lib/screens/volunteer/volunteer_ui.dart` *(Create — internal module design system: color tokens, status theme mapping, reusable botanical headers, badges, steppers, detail boxes, and signature buttons)*
2. `lib/screens/volunteer/volunteer_shell.dart` *(Modify — Volunteer bottom-navigation shell & branded top bar)*
3. `lib/screens/volunteer/registrations_screen.dart` *(Modify — Volunteer registration list, status filter, search, detail sheet, and cancellation modal)*
4. `lib/screens/volunteer/register_form_screen.dart` *(Modify — Activity registration & registration-update form screen)*
5. `lib/screens/volunteer/history_screen.dart` *(Modify — Completed participation history, impact metrics banner, and reflection modal)*

### Strictly Forbidden Files (DO NOT TOUCH)
- `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `README.md`
- `lib/main.dart`
- `lib/core/api_client.dart`, `lib/core/auth_provider.dart`, `lib/core/models.dart`
- `lib/widgets/common.dart`
- `lib/screens/auth/*`, `lib/screens/profile_screen.dart`
- `lib/screens/explore/*`
- `lib/screens/organizer/*`
- `lib/screens/admin/*`
- `test/widget_test.dart`

### Immutable Cross-Module Contracts (Must Not Break)
1. **`lib/main.dart` -> `VolunteerShell`:**
   - `lib/main.dart` imports `'screens/volunteer/volunteer_shell.dart'` and instantiates `const VolunteerShell()`.
   - Keep `class VolunteerShell extends StatefulWidget` with `const VolunteerShell({super.key});`.
2. **`lib/screens/explore/activity_detail_screen.dart` -> `RegisterFormScreen`:**
   - `ActivityDetailScreen` imports `'../volunteer/register_form_screen.dart'` and calls:
     ```dart
     final done = await Navigator.push<bool>(
       context,
       MaterialPageRoute(builder: (_) => RegisterFormScreen(activity: a)),
     );
     if (done == true) _reload();
     ```
   - Keep `class RegisterFormScreen extends StatefulWidget` with exact constructor:
     ```dart
     const RegisterFormScreen({super.key, this.activity, this.existing})
         : assert(activity != null || existing != null);
     final Activity? activity;
     final Registration? existing;
     ```
   - On successful create or update, **always** return `true` via `Navigator.pop(context, true)`.
3. **`VolunteerShell` -> `ExploreScreen` & `ProfileScreen`:**
   - Tab `0` (`const ExploreScreen()`) returns a `Column` (no `Scaffold` of its own).
   - Tab `3` (`const ProfileScreen()`) returns a `ListView` (no `Scaffold` of its own).
   - Therefore `VolunteerShell` **must** continue providing the outer `Scaffold`, `AppBar`, `IndexedStack` (preserving scroll/filter state across all 4 tabs), and `bottomNavigationBar`.
4. **`RegistrationsScreen` & `HistoryScreen` -> `ActivityDetailScreen`:**
   - Navigating to activity details uses `ActivityDetailScreen(id: reg.kegiatanId)` from `'../explore/activity_detail_screen.dart'`.

---

## 3. Color Theory & Visual Design System ("Botanical Canopy & Sunlight Editorial")

The visual language is directly derived from the live VoluGreen Web stylesheet (`static/css/style.css` and `volunteer/static/volunteer/css/volunteer.css`) and harmonized with the existing Flutter seed color (`kGreen = Color(0xFF2E7D4F)`).

### 3.1 Chromatic Architecture (60–30–10 Rule)

1. **60% Atmospheric Botanical Neutrals (Canvas & Surfaces — Calm & Breathability)**
   - Pure gray backgrounds feel clinical and generic. Using alabaster-sage neutrals with a subtle 2–4% emerald undertone creates *tonal unity* between background, cards, and borders while reducing visual fatigue:
   - `canvasBg`: `Color(0xFFF2F5F3)` *(Web `--bg`)* — Scaffold/list background for volunteer screens
   - `surface`: `Color(0xFFFFFFFF)` *(Web `--white`)* — Primary card and modal background
   - `mintSoft`: `Color(0xFFF0F6F2)` *(Web `--mint`)* — Nested detail boxes, subtle icon wells, unselected pill tracks
   - `mintBorder`: `Color(0xFFE2EDE6)` *(Web `--mint-2`)* — Inner metadata container borders & active nav indicator tint
   - `line`: `Color(0xFFD7E2DB)` *(Web `--line`)* — Crisp 1px card & input borders

2. **30% Deep Canopy Greens & Forest Ink (Structure, Authority & Majesty)**
   - Low-luminance forest greens establish editorial depth and authority on hero banners, summary headers, and primary typography while maintaining WCAG AAA contrast (> 10:1 against white and warm gold):
   - `canopyDeep`: `Color(0xFF0B3B2E)` *(Web `--green-deep`)* — Gradient start for hero banners
   - `forest`: `Color(0xFF114B3B)` *(Web `--green`)* — Primary brand dark green, active segmented pills, completed badge fill
   - `emeraldMid`: `Color(0xFF1D5E4A)` *(Web `--green-2`)* — Gradient mid/end & interactive hover/border accent
   - `leafAccent`: `Color(0xFF2E7D4F)` *(Existing `kGreen`)* — Bridges seamlessly with `MaterialApp` seed color
   - `ink`: `Color(0xFF10261F)` *(Web `--ink`)* — Primary headings & titles (richer and softer than harsh `#000000`)
   - `inkBody`: `Color(0xFF2C4038)` *(Web `--ink-2`)* — Body descriptions & detail values
   - `muted`: `Color(0xFF56675F)` *(Web `--muted`)* — Timestamps, locations, field subtitles
   - `faint`: `Color(0xFF8A9A92)` *(Web `--faint`)* — Input placeholders & inactive stepper connectors

3. **10% Sunlight Botanical Gold & Terracotta (Energy, Action & Impact Celebration)**
   - On the perceptual color wheel, warm sunlight gold (`~47°`) creates an immediate, uplifting focal point against cool-deep forest green (`~163°`). Reserve this 10% budget strictly for primary CTAs, eyebrow capsules, impact highlights, and achievement accents:
   - `sunlightGold`: `Color(0xFFF6D24A)` *(Web `--yellow`)* — Signature primary CTA button fill, hero eyebrow text, completed badge foreground
   - `goldSoft`: `Color(0xFFFBE9A0)` *(Web `--yellow-soft`)* — Active stepper halo, avatar ring accent
   - `goldWash`: `Color(0xFFFCF4D6)` *(Web `--yellow-wash`)* — Policy tip boxes & organizer impact callout background
   - `goldLine`: `Color(0xFFF1E2A6)` *(Web `--yellow-line`)* — Border for `goldWash` containers
   - `danger`: `Color(0xFFB4432F)` *(Web `--danger`)* — Refined terracotta red for cancellation/validation errors
   - `dangerWash`: `Color(0xFFFBE7E2)` *(Web `--danger-wash`)* — Soft background for cancellation warnings & error banners

### 3.2 Semantic Registration Status Palette
Map all 6 backend statuses (`PENDING`, `ACCEPTED`, `COMPLETED`, `ABSENT`, `CANCELLED`, `REJECTED`) consistently:

| Status Code | Default Label | Background | Border | Foreground / Icon Color | Icon |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `PENDING` | Menunggu | `0xFFFCF4D6` | `0xFFF1E2A6` | `0xFF8A5A00` | `Icons.schedule_rounded` |
| `ACCEPTED` | Diterima | `0xFFE2EDE6` | `0xFFB8D4C3` | `0xFF114B3B` | `Icons.verified_rounded` |
| `COMPLETED` | Selesai | `0xFF114B3B` | `0xFF0B3B2E` | `0xFFF6D24A` | `Icons.workspace_premium_rounded` |
| `CANCELLED` | Dibatalkan | `0xFFEEF2F0` | `0xFFCFD9D3` | `0xFF56675F` | `Icons.cancel_outlined` |
| `REJECTED` | Ditolak | `0xFFFBE7E2` | `0xFFEABFB5` | `0xFFB4432F` | `Icons.highlight_off_rounded` |
| `ABSENT` | Tidak Hadir | `0xFFFDF0EC` | `0xFFECC8BE` | `0xFF9E3B28` | `Icons.person_off_outlined` |

*(Always display `reg.statusLabel` from the server when available, falling back to the default Indonesian label if empty.)*

### 3.3 Typography, Geometry & Signature VoluGreen Components
- **No external font packages** (`pubspec.yaml` is locked). Achieve editorial polish with explicit `TextStyle` hierarchy:
  - Hero Display / Metric Value: `24–28px`, `FontWeight.w800`, `letterSpacing: -0.6`, `FontFeature.tabularFigures()` for counters.
  - Card Title: `17–18px`, `FontWeight.w700`, `letterSpacing: -0.3`, `height: 1.25`, `color: VgColors.ink`.
  - Section Eyebrow: `11.5px`, `FontWeight.w800`, `letterSpacing: 1.0` (uppercase), `color: VgColors.sunlightGold` (on dark) or `VgColors.emeraldMid` (on light).
  - Metadata Label (`dt`): `11.5px`, `FontWeight.w700`, `letterSpacing: 0.4` (uppercase), `color: VgColors.muted`.
  - Body / Detail Value (`dd`): `14px`, `FontWeight.w500`–`w600`, `height: 1.45`, `color: VgColors.inkBody`.
- **Corner Radii & Elevation:**
  - Hero & Modal Sheets: `24px` (`BorderRadius.circular(24)`)
  - Primary Cards: `20px` (`BorderRadius.circular(20)`), `1px` `VgColors.line` border, soft ambient shadow `BoxShadow(color: Color(0x1010261F), blurRadius: 20, offset: Offset(0, 6))`
  - Inner Detail Boxes & Form Inputs: `14px` (`BorderRadius.circular(14)`)
  - Buttons & Chips: Full pill (`StadiumBorder` / `BorderRadius.circular(999)`)
- **Signature VoluGreen CTA Button (`.cta` from Web):**
  - Full-pill `Material` / `InkWell` button with `VgColors.sunlightGold` background (`#F6D24A`), bold `VgColors.ink` (`#10261F`) text, and a trailing `36x36` circular `VgColors.forest` (`#114B3B`) badge housing a `VgColors.sunlightGold` icon (`Icons.arrow_outward_rounded` or `Icons.check_rounded`). When `busy == true`, replace the trailing circle content with a crisp `18x18` `CircularProgressIndicator(strokeWidth: 2.2)`.
- **Decorative Canopy Hero Texture (Zero Asset Dependencies):**
  - Layer a `LinearGradient(colors: [Color(0xFF0B3B2E), Color(0xFF114B3B), Color(0xFF1D5E4A)], begin: Alignment.topLeft, end: Alignment.bottomRight)` inside a `ClipRRect`, with 2 subtle translucent decorative `Positioned` circles (`Colors.white.withValues(alpha: 0.05)` and `VgColors.sunlightGold.withValues(alpha: 0.08)`) in the top-right/bottom-right corners to evoke organic depth without needing image assets.

---

## 4. Backend API & Data Model Contracts

All requests go through `context.read<ApiClient>()` (`lib/core/api_client.dart`), which automatically prefixes `/api/v1/`, sets `Content-Type: application/json`, attaches `Authorization: Token <token>`, and throws `ApiException(message, status, errors)` on non-2xx responses.

> **IMPORTANT:** Always keep the **trailing slash `/`** on every endpoint path (Django `APPEND_SLASH` breaks `POST`/`PATCH` requests without trailing slashes).

### 4.1 Endpoints Owned by Modul 3

| Operation | Method & Path (passed to `ApiClient`) | Query / JSON Request Body | Response Shape & Parsing |
| :--- | :--- | :--- | :--- |
| **1. List Registrations** | `GET 'volunteer/registrations/'` | `query: {'status': statusFilter}` (`''` for all, or `'PENDING'`, `'ACCEPTED'`, `'COMPLETED'`, `'ABSENT'`, `'CANCELLED'`, `'REJECTED'`) | `List<dynamic>` -> map each element via `Registration.fromJson(e as Map<String, dynamic>)` |
| **2. Registration Detail** | `GET 'volunteer/registrations/${reg.id}/'` | None | `Map<String, dynamic>` -> if `res['data'] is Map<String, dynamic>` unwrap `res['data']`, else pass `res` directly to `Registration.fromJson(...)` |
| **3. Create Registration** | `POST 'volunteer/activities/${activity.id}/register/'` | `{'motivasi': ..., 'kontak_darurat': ..., 'pengalaman_relevan': ..., 'kebutuhan_khusus': ...}` | `201` / `200` JSON -> show success snackbar & `Navigator.pop(context, true)` |
| **4. Update Registration** | `PATCH 'volunteer/registrations/${existing.id}/'` | `{'motivasi': ..., 'kontak_darurat': ..., 'pengalaman_relevan': ..., 'kebutuhan_khusus': ...}` | `200` JSON -> show success snackbar & `Navigator.pop(context, true)` |
| **5. Cancel Registration** | `POST 'volunteer/registrations/${reg.id}/cancel/'` | `{'alasan_pembatalan': reason.trim()}` | `200` JSON -> close sheet with `true`, show success snackbar, reload list |
| **6. Read History & Impact** | `GET 'volunteer/history/'` | None | `Map<String, dynamic>` with `'total_kegiatan_diikuti'` (`int`), `'total_jam_kontribusi'` (`int`), and `'riwayat'` (`List` of `Registration` JSON maps) |
| **7. Save / Edit Reflection** | `POST 'volunteer/registrations/${reg.id}/reflection/'` | `{'refleksi_relawan': text.trim()}` | `200` JSON -> close sheet with `true`, show success snackbar, reload history |

### 4.2 Backend Validation Rules (from Django `volunteer/forms.py`)
Mirror these rules as helpful inline UI hints/counters AND display server `ApiException` field errors (`fieldError(err, key)` + `err.errors['__all__']` + `err.message`):
- **`motivasi`** *(required)*: Trimmed length **>= 10 characters**.
- **`kontak_darurat`** *(required)*: Trimmed length **>= 8 characters**, valid phone characters `+`, digits, spaces, `()`, `.`, `-`, containing **8 to 16 digits** (e.g., `+62 812 3456 7890`).
- **`pengalaman_relevan`** *(optional)*: Trimmed string.
- **`kebutuhan_khusus`** *(optional)*: Trimmed string.
- **`alasan_pembatalan`** *(required for cancel)*: Trimmed length **>= 5 characters**.
- **`refleksi_relawan`** *(required for reflection)*: Trimmed length **>= 5 characters**.

### 4.3 Existing Model Fields Available (`lib/core/models.dart`)
- **`Registration`**:
  `id` (`String`), `kegiatanId` (`int`), `kegiatanNama` (`String`), `tanggalMulai` (`DateTime`), `lokasi` (`String`), `status` (`String`), `statusLabel` (`String`), `motivasi` (`String`), `kontakDarurat` (`String`), `pengalaman` (`String`), `kebutuhanKhusus` (`String`), `pesanPenyelenggara` (`String`), `bisaDiubah` (`bool`), `bisaDibatalkan` (`bool`), `alasanPembatalan` (`String`), `jamKontribusi` (`int`), `catatanDampak` (`String`), `refleksi` (`String`), `masukRiwayat` (`bool`), `namaRelawan` (`String?`).
- **`Activity`**:
  `id` (`int`), `nama` (`String`), `kategori` (`String`), `tanggalMulai` (`DateTime`), `namaLokasi` (`String`), `kota` (`String`), `kuota` (`int`), `sisaKuota` (`int`), `status` (`String`), `sudahLewat` (`bool`), `penyelenggara` (`String`), `deskripsi` (`String`), `alamat` (`String`), `jumlahPendaftar` (`int`).
- **`AppUser`** (via `context.watch<AuthProvider>().user`):
  `id`, `username`, `name`, `role`, `phone`, `city`, `isVolunteer`.
- **Date formatter**: `formatDate(DateTime d)` from `lib/core/models.dart`.

---

## 5. File-by-File Architectural Blueprint

### Step 1: Create `lib/screens/volunteer/volunteer_ui.dart`
Create a clean, well-documented internal design-system helper file for Modul 3 containing:
1. **`VgColors`**: Static `const Color` constants defined in Section 3.1.
2. **`VgStatusStyle` & `vgStatusStyle(String status)`**: Returns `(Color bg, Color border, Color fg, IconData icon, String fallbackLabel)` for any status code (case-insensitive).
3. **`VgStatusBadge`**: Compact pill badge displaying the status icon + label using `VgStatusStyle`.
4. **`VgPrimaryCtaButton`**: Signature VoluGreen pill button (`#F6D24A` fill, `#10261F` bold label, trailing `#114B3B` circle with `#F6D24A` icon or loading spinner). Support `onPressed`, `label`, `icon`, `busy`, and `fullWidth`.
5. **`VgHeroBanner`**: Reusable dark-canopy gradient banner card (`#0B3B2E` -> `#114B3B` -> `#1D5E4A`) with subtle decorative translucent circles, eyebrow pill, bold title, subtitle, and optional `bottom` child widget (used for summary metrics or quota stats).
6. **`VgSurfaceCard`**: Standard `20px`-radius white card with `1px` `VgColors.line` border and subtle botanical shadow.
7. **`VgDetailBox`**: Nested metadata container (`14px` radius) with variants:
   - `mint` (`VgColors.mintSoft` + `VgColors.mintBorder`) for application details & reflections
   - `gold` (`VgColors.goldWash` + `VgColors.goldLine`) for impact notes & policy tips
   - `danger` (`VgColors.dangerWash` + translucent `VgColors.danger` border) for cancellation/rejection alerts
8. **`VgStatusStepper`**: Compact 3-node horizontal journey bar for a registration:
   - Step 1: `Terkirim` -> Step 2: `Dikonfirmasi` (`Ditolak` / `Dibatalkan` when terminal) -> Step 3: `Selesai` (`Tidak Hadir` if `ABSENT`).
   - Uses forest green check dots for completed steps, warm sunlight gold with soft halo (`VgColors.goldSoft`) for current active step, and terracotta/slate indicator for rejected/cancelled states.
9. **`VgEmptyState`**: Refined dashed/bordered mint empty-state card (inspired by `.vg-empty` in `volunteer.css`) with circular white icon badge, bold heading, descriptive subtitle, and optional CTA button.
10. **`vgInputDecoration(...)`**: Consistent `InputDecoration` builder using `14px` rounded `OutlineInputBorder`, `VgColors.line` enabled border, `2px` `VgColors.forest` focused border, `VgColors.danger` error border, `VgColors.white` filled surface, prefix icon tinting, and `errorText`.

---

### Step 2: Refine `lib/screens/volunteer/volunteer_shell.dart`
Upgrade `VolunteerShell` while strictly preserving `IndexedStack` and the 4 tabs (`ExploreScreen`, `RegistrationsScreen`, `HistoryScreen`, `ProfileScreen`):
- **`Scaffold`**:
  - Set `backgroundColor: VgColors.canvasBg`.
- **Branded `AppBar`**:
  - Clean white/alabaster surface (`backgroundColor: VgColors.surface`, `surfaceTintColor: Colors.transparent`, `elevation: 0`), subtle bottom `1px` `BorderSide(color: VgColors.line)`.
  - Leading/title row: Small `32x32` circular `VgColors.forest` emblem with `Icons.eco_rounded` in `VgColors.sunlightGold` (matching `.logo-mark` on VoluGreen Web!), followed by the active tab title in bold `VgColors.ink` and a subtle `"Relawan"` role pill on Volunteer-specific tabs.
- **`IndexedStack` Children**:
  - Pass an optional callback `onExploreTap: () => setState(() => _index = 0)` to `RegistrationsScreen` and `HistoryScreen` so empty states can jump straight to the `Jelajah` tab with one tap!
  ```dart
  IndexedStack(
    index: _index,
    children: [
      const ExploreScreen(),
      RegistrationsScreen(active: _index == 1, onExploreTap: () => setState(() => _index = 0)),
      HistoryScreen(active: _index == 2, onExploreTap: () => setState(() => _index = 0)),
      const ProfileScreen(),
    ],
  )
  ```
- **Themed Bottom `NavigationBar`**:
  - Wrap `NavigationBar` in `NavigationBarTheme` with `backgroundColor: VgColors.surface`, `surfaceTintColor: Colors.transparent`, `indicatorColor: VgColors.mintBorder`, selected icon in `VgColors.forest`, unselected icon in `VgColors.muted`, bold selected label in `VgColors.forest`, and a top `1px` `VgColors.line` divider container.

---

### Step 3: Elevate `lib/screens/volunteer/registrations_screen.dart`
Transform *Pendaftaran Saya* into a majestic, informative Volunteer Dashboard:

1. **Constructor & Tab Reload Contract**:
   - Keep `const RegistrationsScreen({super.key, this.active = true, this.onExploreTap});`
   - Reload automatically in `didUpdateWidget` when `widget.active && !old.active`.
2. **State & Data Fetching**:
   - Fetch `GET 'volunteer/registrations/'` with `query: {'status': _status}`.
   - Maintain `_status` (`''`, `'PENDING'`, `'ACCEPTED'`, `'COMPLETED'`, `'ABSENT'`, `'CANCELLED'`, `'REJECTED'`) and client-side search query `_searchQuery` (`TextEditingController`, properly disposed).
   - Cache summary counts (`_summaryPending`, `_summaryAccepted`, `_summaryCompleted`, `_summaryTotal`) whenever `_status.isEmpty` resolves so the top Hero Banner always shows accurate personal status counts even while switching status filter pills!
3. **Layout Structure (Pull-to-Refresh `RefreshIndicator` + `ListView`)**:
   - **Header 1 — Personal Volunteer Hero Banner (`VgHeroBanner`)**:
     - Eyebrow: `"ALUR RELAWAN"`
     - Greeting: `"Halo, ${user?.name.isNotEmpty == true ? user!.name : 'Relawan'}!"`
     - Subtitle: `"Pantau status konfirmasi, jadwal kegiatan, dan kesiapan aksimu."`
     - Embedded 3-column translucent glass mini-stats strip: **Menunggu**, **Diterima**, **Selesai** (with tabular numerals).
   - **Header 2 — Search & Status Filter Toolbar**:
     - Search `TextField` (`"Cari nama kegiatan atau lokasi..."`, clear button when non-empty, filters loaded items instantly by `kegiatanNama`, `lokasi`, `motivasi`, or `pesanPenyelenggara`).
     - Horizontal scrollable status filter pills (`Semua`, `Menunggu`, `Diterima`, `Selesai`, `Tidak Hadir`, `Dibatalkan`, `Ditolak`) styled after VoluGreen Web's `.seg` / `.toggle-chip` (`VgColors.forest` fill + white text when selected; white fill + `VgColors.line` border when unselected). Changing `_status` triggers a fresh API load.
   - **Body States**:
     - Loading: Centered `CircularProgressIndicator(color: VgColors.forest)` with subtle `"Memuat daftar pendaftaranmu..."` caption.
     - Error: `ErrorState(message: ..., onRetry: _reload)` from `common.dart`.
     - Empty State (`VgEmptyState`):
       - Different helpful copy when filtered/searched vs truly zero registrations.
       - When unfiltered & empty: include `"Jelajahi Kegiatan"` button calling `widget.onExploreTap` (if provided) and/or `"Reset Filter"` when a filter/search is active.
   - **Registration Cards (`_RegistrationCard`)**:
     - Top row: Activity title (`reg.kegiatanNama`, bold `17.5px`) + `VgStatusBadge(reg.status, reg.statusLabel)`.
     - Metadata row with icons: `Icons.calendar_today_rounded` (`formatDate(reg.tanggalMulai)`) and `Icons.place_outlined` (`reg.lokasi`).
     - **`VgStatusStepper(status: reg.status)`** showing visual progress (`Terkirim` -> `Dikonfirmasi` -> `Selesai`).
     - **Nested `VgDetailBox` (mint)**: Concise 2-line preview of `reg.motivasi` + `Kontak Darurat: ${reg.kontakDarurat}` (and `${reg.jamKontribusi} jam kontribusi` if `reg.jamKontribusi > 0`).
     - **Conditional Callouts**:
       - If `reg.pesanPenyelenggara.isNotEmpty`: Highlighted organizer note box (`Icons.campaign_rounded`, `"Pesan Penyelenggara"`).
       - If `reg.alasanPembatalan.isNotEmpty`: Subtle danger/muted note box (`Icons.info_outline_rounded`, `"Alasan Pembatalan"`).
     - **Bottom Action Row** (cleanly separated by a `1px` `VgColors.line` divider):
       - Tapping the card OR `"Detail"` opens **`_RegistrationDetailSheet`** (which calls `GET 'volunteer/registrations/${reg.id}/'`).
       - `"Kegiatan"` navigates to `ActivityDetailScreen(id: reg.kegiatanId)` and reloads on return.
       - If `reg.bisaDiubah`: `"Ubah"` pill button (`VgColors.mintSoft` / `VgColors.forest`) navigates to `RegisterFormScreen(existing: reg)` and reloads if `changed == true`.
       - If `reg.bisaDibatalkan`: `"Batalkan"` outlined danger button (`VgColors.danger`) opens **`_CancelRegistrationSheet`**.
4. **Registration Detail Modal (`_RegistrationDetailSheet`)**:
   - Exercises **`GET 'volunteer/registrations/${reg.id}/'`**!
   - Immediately displays the passed `Registration initial` data so there is zero blank flash, while firing `GET 'volunteer/registrations/${reg.id}/'` in `initState` to refresh with the latest server record (showing a subtle linear/small refresh indicator while fetching).
   - Displays full activity info, `VgStatusBadge`, `VgStatusStepper`, full `motivasi`, `kontakDarurat`, `pengalaman` (or `"Belum dicantumkan"`), `kebutuhanKhusus` (or `"Tidak ada"`), `pesanPenyelenggara`, `alasanPembatalan`, `jamKontribusi`, `catatanDampak`, `refleksi`, and action buttons (`Lihat Kegiatan`, `Ubah` if `bisaDiubah`, `Batalkan` if `bisaDibatalkan`).
5. **Cancel Registration Modal (`_CancelRegistrationSheet`)**:
   - Stateful modal bottom sheet (`isScrollControlled: true`, padded with `MediaQuery.viewInsetsOf(context).bottom`).
   - Terracotta eyebrow `"KONFIRMASI PEMBATALAN"`, title `"Batalkan Pendaftaran"`, activity name subtitle, and a soft warning banner explaining that cancelling frees your slot for other volunteers.
   - Multi-line `TextField` for `alasan_pembatalan` with live character counter (`"${len}/5 karakter minimum"`).
   - Validates `>= 5` trimmed characters locally before network call, and catches `ApiException` inline inside the sheet (`fieldError(_err, 'alasan_pembatalan')` and `_err?.message`) **without closing the modal or losing the user's typed reason**.
   - On `POST 'volunteer/registrations/${reg.id}/cancel/'` success: pops `true`, shows snackbar `'Pendaftaran berhasil dibatalkan.'`, and reloads the registration list.

---

### Step 4: Elevate `lib/screens/volunteer/register_form_screen.dart`
Transform *Daftar Kegiatan* / *Ubah Pendaftaran* into an inspiring, confidence-building application experience modeled directly after `daftar_kegiatan.html` on VoluGreen Web:

1. **Preserve Exact External Contract**:
   - Keep `const RegisterFormScreen({super.key, this.activity, this.existing}) : assert(activity != null || existing != null);`.
   - Dispose all 4 `TextEditingController`s (`_motivasi`, `_kontak`, `_pengalaman`, `_kebutuhan`) in `dispose()`.
2. **Top Section — Majestic Activity / Registration Preview Card (`VgHeroBanner`)**:
   - **When creating (`widget.activity != null`)**:
     - Eyebrow: `"RINGKASAN KEGIATAN"` + sunlight gold category pill (`activity.kategori`).
     - Title: `activity.nama`.
     - Metadata rows: Organizer (`"Penyelenggara: ${activity.penyelenggara}"`), Schedule (`formatDate(activity.tanggalMulai)`), Location (`[activity.namaLokasi, activity.kota].where((s) => s.isNotEmpty).join(', ')`).
     - Embedded 3-column mini-stats bar (matching `.mini-stats` in `daftar_kegiatan.html`!):
       - **Total Kuota**: `${activity.kuota}`
       - **Terisi**: `${(activity.kuota - activity.sisaKuota).clamp(0, activity.kuota)}`
       - **Sisa Kuota**: `${activity.sisaKuota}`
   - **When editing (`widget.existing != null`)**:
     - Eyebrow: `"PERBARUI PENDAFTARAN"` + current status badge (`existing.statusLabel`).
     - Title: `existing.kegiatanNama`.
     - Metadata rows: Schedule (`formatDate(existing.tanggalMulai)`) & Location (`existing.lokasi`).
3. **Policy Tip Banner (`VgDetailBox.gold`, matching `.tip` in `daftar_kegiatan.html`)**:
   - Shield/leaf icon in a circular `VgColors.sunlightGold` badge + concise copy:
     *"Kebijakan Satu Pendaftaran: Setiap relawan hanya dapat mendaftar satu kali pada kegiatan yang sama. Informasi masih dapat diperbarui sebelum jadwal kegiatan dimulai."*
4. **Structured Form Card (`VgSurfaceCard`)**:
   - **Global / `__all__` Error Banner**: If `_err != null` and (`_err!.errors.isEmpty` or `_err!.errors.containsKey('__all__')`), render a prominent `VgDetailBox.danger` banner at the top of the form so duplicate-registration or closed-quota server errors are immediately visible.
   - **Field 1 — `motivasi` (Required)**:
     - Label: `"Motivasi mengikuti kegiatan *"` + live badge (`"${trimmedLen}/10 min"`, turning emerald green when `>= 10`).
     - `maxLines: 4`, hint: `"Ceritakan alasanmu ingin bergabung dan kontribusi yang ingin kamu berikan (minimal 10 karakter)..."`.
     - Displays `fieldError(_err, 'motivasi')`.
   - **Field 2 — `kontak_darurat` (Required)**:
     - Label: `"Kontak darurat (Nomor HP / WhatsApp) *"`.
     - `keyboardType: TextInputType.phone`, prefix icon `Icons.phone_in_talk_outlined`, hint: `"Contoh: +62 812 3456 7890"`.
     - Displays `fieldError(_err, 'kontak_darurat')`.
   - **Field 3 — `pengalaman_relevan` (Optional)**:
     - Label: `"Pengalaman relevan (Opsional)"`.
     - `maxLines: 3`, prefix/header icon, hint: `"Pernah mengikuti kegiatan relawan lingkungan sebelumnya? Ceritakan singkat bila ada..."`.
     - Displays `fieldError(_err, 'pengalaman_relevan')`.
   - **Field 4 — `kebutuhan_khusus` (Optional)**:
     - Label: `"Kebutuhan khusus / kondisi medis (Opsional)"`.
     - Prefix icon `Icons.favorite_border_rounded`, hint: `"Contoh: Alergi debu, vegetarian, tidak ada"`.
     - Displays `fieldError(_err, 'kebutuhan_khusus')`.
   - **Commitment Checkbox (matching `#f-komitmen` in `daftar_kegiatan.html`)**:
     - Pre-checked (`bool _committed = true`) interactive commitment tile:
       *"Saya berkomitmen hadir tepat waktu sesuai jadwal kegiatan dan mematuhi panduan keselamatan dari penyelenggara."*
     - Submit button requires `_committed == true` (and `mounted` / `!_busy`).
   - **Submit Button (`VgPrimaryCtaButton`)**:
     - Label: `isEditing ? 'Simpan Perubahan' : 'Kirim Pendaftaran Relawan'`.
     - Trims inputs consistently when sending to `PATCH 'volunteer/registrations/${existing.id}/'` or `POST 'volunteer/activities/${activity.id}/register/'`:
       ```dart
       final body = {
         'motivasi': _motivasi.text.trim(),
         'kontak_darurat': _kontak.text.trim(),
         'pengalaman_relevan': _pengalaman.text.trim(),
         'kebutuhan_khusus': _kebutuhan.text.trim(),
       };
       ```
     - On success: `showSnack(...)` and `Navigator.pop(context, true)`.

---

### Step 5: Elevate `lib/screens/volunteer/history_screen.dart`
Transform *Riwayat & Dampak* into an inspiring environmental impact showcase & reflection journal:

1. **Constructor & Atomic Data Loading**:
   - Keep `const HistoryScreen({super.key, this.active = true, this.onExploreTap});`.
   - Reload automatically in `didUpdateWidget` when `widget.active && !old.active`.
   - Instead of mutating `_total` and `_hours` via `setState` inside an `AsyncListView` loader, define a clean private immutable data record/class `_HistoryPayload({required int totalActivities, required int totalHours, required List<Registration> items})` loaded by a single `Future<_HistoryPayload>` with `FutureBuilder` + `RefreshIndicator`! This eliminates double-builds and guarantees metrics and cards always render in sync.
   - Parse `GET 'volunteer/history/'`:
     - `totalActivities`: `(res['total_kegiatan_diikuti'] as num?)?.toInt() ?? 0`
     - `totalHours`: `(res['total_jam_kontribusi'] as num?)?.toInt() ?? 0`
     - `items`: `[for (final r in (res['riwayat'] as List? ?? const [])) Registration.fromJson(r as Map<String, dynamic>)]`
2. **Impact Hero & Milestone Banner (`VgHeroBanner`)**:
   - Eyebrow: `"JEJAK DAMPAK RELAWAN"`
   - Dynamic Milestone Badge (pure UI celebration computed from `totalActivities` / `totalHours`):
     - `0` kegiatan: *"Langkah Awal Hijau"* (`Icons.spa_outlined`)
     - `1–2` kegiatan: *"Tunas Hijau"* (`Icons.eco_rounded`)
     - `3–5` kegiatan: *"Penjaga Bumi"* (`Icons.park_rounded`)
     - `6+` kegiatan: *"Pahlawan Lestari"* (`Icons.workspace_premium_rounded`)
   - Two prominent side-by-side metric cards inside/below the banner:
     - **Kegiatan Selesai**: `totalActivities` (`Icons.eco_rounded`)
     - **Jam Kontribusi**: `$totalHours jam` (`Icons.bolt_rounded` / `Icons.schedule_rounded`)
   - Warm sunlight summary strip (`VgDetailBox.gold`, matching `#notice-dampak-riwayat` on VoluGreen Web):
     *"Setiap aksi yang kamu selesaikan dicatat bersama jam kontribusi, catatan dampak dari penyelenggara, dan refleksi pribadimu."*
3. **Completed Participation Cards (`_HistoryCard`)**:
   - Header: Activity title (`r.kegiatanNama`) + gold-on-forest `Selesai` badge (`VgStatusBadge('COMPLETED', r.statusLabel.isNotEmpty ? r.statusLabel : 'Selesai')`).
   - Metadata row: `formatDate(r.tanggalMulai)`, `r.lokasi` (if non-empty), and highlighted contribution pill (`Icons.AccessTime` / `Icons.workspace_premium_rounded`, `"${r.jamKontribusi} jam kontribusi"`).
   - **Organizer Impact Callout (`VgDetailBox.gold`)** (when `r.catatanDampak.isNotEmpty`):
     - Eyebrow `"DAMPAK KEGIATAN"` with `Icons.forest_rounded` + `r.catatanDampak`.
   - **Volunteer Personal Reflection Section**:
     - **When `r.refleksi.isNotEmpty`**: Render an editorial quote box (`VgDetailBox.mint` with a `3px` left accent bar in `VgColors.forest`, quote icon, `"REFLEKSI PRIBADIMU"`, and `r.refleksi`), plus a subtle `"Ubah Refleksi"` button so volunteers can refine their reflection anytime!
     - **When `r.refleksi.isEmpty`**: Render an inviting prompt banner with a prominent `"Tulis Refleksi"` button (`Icons.rate_review_outlined`).
   - Secondary action: `"Lihat Kegiatan"` (`ActivityDetailScreen(id: r.kegiatanId)`) & `"Detail"` (`_RegistrationDetailSheet` or inline metadata).
4. **Write / Edit Reflection Modal (`_ReflectionSheet`)**:
   - Stateful modal bottom sheet (`isScrollControlled: true`, keyboard-safe `MediaQuery.viewInsetsOf(context).bottom` padding).
   - Pre-fills `TextEditingController(text: r.refleksi)` (properly disposed in `dispose()`).
   - Eyebrow `"JURNAL PARTISIPASI"`, title `r.refleksi.isEmpty ? 'Tulis Refleksi Relawan' : 'Perbarui Refleksi Relawan'`, subtitle `r.kegiatanNama`.
   - Multi-line `TextField` (`maxLines: 5`) with live character counter (`"${trimmedLen}/5 karakter minimum"`).
   - Validates `>= 5` trimmed characters locally and displays any server `ApiException` (`fieldError(_err, 'refleksi_relawan')`, `_err?.errors['__all__']`, `_err?.message`) inline inside the modal without losing the user's text.
   - Submits `POST 'volunteer/registrations/${r.id}/reflection/'` with `{'refleksi_relawan': text.trim()}`.
   - On success: pops `true`, shows snackbar `'Refleksi partisipasi tersimpan.'`, and reloads `_HistoryPayload`.

---

## 6. Code Quality, Responsive Layout & Flutter Lint Rules

1. **Zero Deprecation Warnings (Flutter 3.44 / Dart 3.13.7)**:
   - Use `color.withValues(alpha: ...)` — **never** `.withOpacity(...)`.
   - Use `WidgetStateProperty` / `WidgetStatePropertyAll` — **never** `MaterialStateProperty`.
   - Use `MediaQuery.viewInsetsOf(context)` — **never** legacy `window`.
2. **Async `BuildContext` Safety**:
   - Always check `if (!mounted) return;` (for `State.context`) or `if (!ctx.mounted) return;` (for parameter `BuildContext`) immediately after every `await` before navigating or showing snackbars.
3. **Overflow & Small-Screen Resilience**:
   - Wrap row titles and metadata strings in `Expanded` or `Flexible`.
   - Always make modals/sheets scrollable (`SingleChildScrollView`) with bottom padding `MediaQuery.viewInsetsOf(context).bottom + 24` so the on-screen keyboard never causes a `RenderFlex overflowed` warning.
4. **Memory Hygiene**:
   - Every `TextEditingController` created in a `State` class **must** be disposed in `dispose()` (note: never create a `TextEditingController` inside a stateless helper function without disposing it).
5. **Concise, Purposeful Code**:
   - Keep code clean, modular, and free of dead code or unused helpers. Add clear English `///` doc comments explaining each widget/method's purpose and API contract.

---

## 7. Execution & Verification Checklist for the Builder Agent

Execute in this exact order:
1. Create `lib/screens/volunteer/volunteer_ui.dart` with shared tokens and Modul 3 UI primitives.
2. Update `lib/screens/volunteer/volunteer_shell.dart`.
3. Update `lib/screens/volunteer/register_form_screen.dart`.
4. Update `lib/screens/volunteer/registrations_screen.dart` (including Detail sheet & Cancel modal).
5. Update `lib/screens/volunteer/history_screen.dart` (including Impact hero & Reflection modal).
6. Run static analysis and tests:
   ```powershell
   flutter analyze
   flutter test
   ```
   - `flutter analyze` **must** exit with `0` (`No issues found!`).
   - `flutter test` **must** pass all tests in `test/widget_test.dart`.
7. Verify Git cleanliness & scope compliance:
   ```powershell
   git status --short
   ```
   - Confirm **only** files inside `lib/screens/volunteer/` (plus untracked `plan.MD` if still present) appear in `git status`. Revert immediately if any file outside `lib/screens/volunteer/` was touched.
