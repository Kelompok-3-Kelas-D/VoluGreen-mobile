import 'package:flutter/material.dart';

import '../../widgets/common.dart';

/// Komponen UI Modul 3 (Alur Relawan), dibangun di atas token bersama di
/// `widgets/common.dart` agar layar relawan sama dengan modul lain: latar
/// putih, kartu bergaris tipis, satu aksen hijau, dan titik status.

// ---------------------------------------------------------------- tokens

/// Nama warna lama dipertahankan agar layar relawan tidak perlu diubah satu
/// per satu; nilainya kini menunjuk ke ramp netral dan aksen bersama.
abstract final class VgColors {
  static const canvasBg = Colors.white;
  static const surface = kCard;
  static const mintSoft = kControlFill;
  static const mintBorder = Color(0xFFE3EFE6);
  static const line = kControlLine;

  static const canopyDeep = Color(0xFF173D27);
  static const forest = kGreen;
  static const emeraldMid = kGreen;
  static const leafAccent = kGreen;
  static const ink = kInk;
  static const inkBody = kInkSecondary;
  static const muted = kInkMuted;
  static const faint = kNeutralStatus;

  /// Amber hanya untuk status menunggu dan catatan dampak.
  static const sunlightGold = kAmber;
  static const goldSoft = Color(0xFFF3E6CF);
  static const goldWash = Color(0xFFFBF5EA);
  static const goldLine = Color(0xFFF0E1C4);
  static const goldInk = Color(0xFF8A5A14);
  static const danger = kBrick;
  static const dangerWash = Color(0xFFFBEFEC);
}

/// Skala huruf layar relawan. Bobot 400 sampai 600, tanpa huruf kapital berjarak.
abstract final class VgText {
  static const eyebrow = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.3, color: kInkMuted);
  static const heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.25,
    color: kInk,
  );
  static const sectionTitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kInk);
  static const cardTitle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3, color: kInk);
  static const metaLabel = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, height: 1.3, color: kInkMuted);
  static const body = TextStyle(fontSize: 14, height: 1.45, color: kInkSecondary);
  static const meta = TextStyle(fontSize: 13, height: 1.35, color: kInkMuted);
  static const metric = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.4,
    height: 1.1,
    color: kInk,
    fontFeatures: kTabular,
  );
}

// ---------------------------------------------------------------- tones

/// Nada untuk kotak bertingkat dan catatan.
enum VgTone { mint, gold, danger, neutral }

/// (latar, garis, warna judul) untuk setiap [VgTone].
(Color, Color, Color) _toneColors(VgTone tone) => switch (tone) {
  VgTone.mint => (kControlFill, Colors.transparent, kInkSecondary),
  VgTone.gold => (VgColors.goldWash, Colors.transparent, VgColors.goldInk),
  VgTone.danger => (VgColors.dangerWash, Colors.transparent, kBrick),
  VgTone.neutral => (kControlFill, Colors.transparent, kInkMuted),
};

// ---------------------------------------------------------------- status

/// Tampilan satu status pendaftaran (warna, ikon, label bawaan).
class VgStatusStyle {
  const VgStatusStyle({
    required this.background,
    required this.border,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;

  /// Label Indonesia saat server tidak mengirim label.
  final String label;
}

VgStatusStyle vgStatusStyle(String status) {
  final (icon, label) = switch (status.toUpperCase()) {
    'PENDING' => (Icons.schedule_outlined, 'Menunggu'),
    'ACCEPTED' => (Icons.check_circle_outline, 'Diterima'),
    'COMPLETED' => (Icons.task_alt, 'Selesai'),
    'CANCELLED' => (Icons.cancel_outlined, 'Dibatalkan'),
    'REJECTED' => (Icons.highlight_off, 'Ditolak'),
    'ABSENT' => (Icons.person_off_outlined, 'Tidak hadir'),
    _ => (Icons.help_outline, status),
  };
  return VgStatusStyle(
    background: kControlFill,
    border: kSurfaceLine,
    foreground: statusColor(status),
    icon: icon,
    label: label,
  );
}

/// Status pendaftaran: titik status dan label tenang, sama dengan [StatusChip].
/// Memakai [label] dari server bila ada.
class VgStatusBadge extends StatelessWidget {
  const VgStatusBadge({super.key, required this.status, this.label = ''});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) =>
      StatusChip(status.toLowerCase(), label.trim().isEmpty ? vgStatusStyle(status).label : label);
}

enum _StepState { done, current, failed, upcoming }

/// Alur tiga titik: Terkirim, Dikonfirmasi, Selesai. Titik yang sedang
/// berjalan berupa cincin amber, sama seperti status menunggu di seluruh aplikasi.
class VgStatusStepper extends StatelessWidget {
  const VgStatusStepper({super.key, required this.status});

  final String status;

  List<(String, _StepState)> _steps() => switch (status.toUpperCase()) {
    'ACCEPTED' => const [
      ('Terkirim', _StepState.done),
      ('Dikonfirmasi', _StepState.done),
      ('Selesai', _StepState.current),
    ],
    'COMPLETED' => const [
      ('Terkirim', _StepState.done),
      ('Dikonfirmasi', _StepState.done),
      ('Selesai', _StepState.done),
    ],
    'ABSENT' => const [
      ('Terkirim', _StepState.done),
      ('Dikonfirmasi', _StepState.done),
      ('Tidak hadir', _StepState.failed),
    ],
    'REJECTED' => const [
      ('Terkirim', _StepState.done),
      ('Ditolak', _StepState.failed),
      ('Selesai', _StepState.upcoming),
    ],
    'CANCELLED' => const [
      ('Terkirim', _StepState.done),
      ('Dibatalkan', _StepState.failed),
      ('Selesai', _StepState.upcoming),
    ],
    _ => const [
      ('Terkirim', _StepState.done),
      ('Dikonfirmasi', _StepState.current),
      ('Selesai', _StepState.upcoming),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final steps = _steps();
    // Pembatalan oleh relawan sendiri bersifat netral, bukan galat.
    final failedColor = status.toUpperCase() == 'CANCELLED' ? kInkMuted : kBrick;

    Widget connector(_StepState? target) => Container(
      height: 2,
      color: switch (target) {
        null => Colors.transparent,
        _StepState.upcoming => kControlLine,
        _ => kGreen,
      },
    );

    Widget dot(_StepState s) => Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (s) {
          _StepState.done => kGreen,
          _StepState.failed => failedColor,
          _ => Colors.white,
        },
        border: switch (s) {
          _StepState.current => Border.all(color: kAmber, width: 2),
          _StepState.upcoming => Border.all(color: kControlLine, width: 2),
          _ => null,
        },
      ),
      child: switch (s) {
        _StepState.done => const Icon(Icons.check, size: 12, color: Colors.white),
        _StepState.failed => const Icon(Icons.close, size: 12, color: Colors.white),
        _ => null,
      },
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: connector(i == 0 ? null : steps[i].$2)),
                    dot(steps[i].$2),
                    Expanded(child: connector(i == steps.length - 1 ? null : steps[i + 1].$2)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  steps[i].$1,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: switch (steps[i].$2) {
                      _StepState.failed => failedColor,
                      _StepState.upcoming => kInkMuted,
                      _ => kInk,
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- buttons

/// Aksi utama layar relawan: tombol hijau penuh dengan ikon di kanan.
/// Menampilkan indikator putar saat [busy].
class VgPrimaryCtaButton extends StatelessWidget {
  const VgPrimaryCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward,
    this.busy = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  final bool busy;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed == null || busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          const SizedBox(width: 8),
          if (busy)
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kInkMuted))
          else
            Icon(icon, size: 18),
        ],
      ),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Varian warna [VgPillButton].
enum VgPillTone { neutral, mint, danger, forest }

/// Aksi sekunder di baris kartu, berbentuk kontrol radius 12 seperti tombol lain.
class VgPillButton extends StatelessWidget {
  const VgPillButton({super.key, required this.label, required this.onPressed, this.icon, this.tone = VgPillTone.neutral});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VgPillTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, border) = switch (tone) {
      VgPillTone.neutral => (kInk, Colors.white, kControlLine),
      VgPillTone.mint => (VgColors.canopyDeep, VgColors.mintBorder, VgColors.mintBorder),
      VgPillTone.danger => (kBrick, Colors.white, const Color(0x40B5452F)),
      VgPillTone.forest => (Colors.white, kGreen, kGreen),
    };
    final style = TextButton.styleFrom(
      foregroundColor: fg,
      backgroundColor: bg,
      side: BorderSide(color: border),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    );
    final iconData = icon;
    if (iconData == null) {
      return TextButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return TextButton.icon(onPressed: onPressed, style: style, icon: Icon(iconData, size: 16), label: Text(label));
  }
}

// ---------------------------------------------------------------- surfaces

/// Kartu kepala halaman: label konteks kecil, judul, keterangan, dan area
/// [bottom] untuk angka atau metadata. Putih dengan garis tipis, tanpa gradien.
class VgHeroBanner extends StatelessWidget {
  const VgHeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    this.eyebrowIcon = Icons.eco_outlined,
    this.subtitle,
    this.trailing,
    this.bottom,
  });

  final String eyebrow;
  final String title;
  final IconData eyebrowIcon;
  final String? subtitle;
  final Widget? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    final extra = bottom;
    final side = trailing;
    return ForestHero(
      padding: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(eyebrowIcon, size: 16, color: kSun),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VgText.eyebrow.copyWith(color: kSun, fontWeight: FontWeight.w600),
                  ),
                ),
                if (side != null) ...[const SizedBox(width: 12), Flexible(child: side)],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.9,
                height: 1.15,
                color: kOnForest,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 8),
              Text(sub, style: VgText.body.copyWith(color: kOnForestMuted)),
            ],
            if (extra != null) ...[const SizedBox(height: 16), extra],
          ],
        ),
      ),
    );
  }
}

/// Deretan angka di dalam [VgHeroBanner].
class VgHeroStatStrip extends StatelessWidget {
  const VgHeroStatStrip({super.key, required this.items});

  /// Pasangan (nilai, label).
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final dark = OnForest.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: dark ? kGlassOnForest : kControlFill,
        borderRadius: BorderRadius.circular(16),
        border: dark ? Border.all(color: const Color(0x26FFFFFF)) : null,
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Container(width: 1, height: 32, color: dark ? const Color(0x26FFFFFF) : kSurfaceLine),
            Expanded(
              child: Column(
                children: [
                  Text(
                    items[i].$1,
                    style: VgText.metric.copyWith(fontSize: 22, color: dark ? kSun : null),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[i].$2,
                    textAlign: TextAlign.center,
                    style: VgText.metaLabel.copyWith(color: dark ? kOnForestMuted : null),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Baris ikon dan teks di dalam [VgHeroBanner].
class VgHeroMeta extends StatelessWidget {
  const VgHeroMeta({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 16, color: OnForest.of(context) ? kSun : kInkMuted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: VgText.body.copyWith(color: OnForest.of(context) ? kOnForest : null)),
          ),
        ],
      ),
    );
  }
}

/// Label kategori kegiatan, tenang dan kecil.
class VgGoldPill extends StatelessWidget {
  const VgGoldPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: OnForest.of(context) ? kSun : kControlFill,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: OnForest.of(context) ? kSunInk : kInkSecondary,
        ),
      ),
    );
  }
}

/// Kartu standar, sama dengan [AppCard], bisa diketuk.
class VgSurfaceCard extends StatelessWidget {
  const VgSurfaceCard({super.key, this.padding = const EdgeInsets.all(16), this.onTap, required this.child});

  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Kotak bertingkat (radius 12) untuk rincian dan catatan. [accentColor]
/// menggambar garis tipis di kiri, dipakai untuk kutipan.
class VgDetailBox extends StatelessWidget {
  const VgDetailBox({
    super.key,
    this.tone = VgTone.mint,
    this.padding = const EdgeInsets.all(16),
    this.accentColor,
    required this.child,
  });

  final VgTone tone;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (bg, _, _) = _toneColors(tone);
    final content = Padding(padding: padding, child: child);
    final accent = accentColor;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: accent == null
          ? content
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 2, color: accent),
                  Expanded(child: content),
                ],
              ),
            ),
    );
  }
}

/// Kotak bernada dengan ikon, judul, dan pesan.
class VgCallout extends StatelessWidget {
  const VgCallout({super.key, required this.tone, required this.icon, required this.title, required this.message});

  final VgTone tone;
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final (_, _, fg) = _toneColors(tone);
    return VgDetailBox(
      tone: tone,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: VgText.metaLabel.copyWith(color: fg, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(message, style: VgText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Label kecil di atas nilai.
class VgKeyValue extends StatelessWidget {
  const VgKeyValue({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: VgText.metaLabel),
        const SizedBox(height: 4),
        Text(value, style: VgText.body.copyWith(color: kInk, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

/// Ikon dan teks metadata di latar terang.
class VgMetaItem extends StatelessWidget {
  const VgMetaItem({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: kInkMuted),
        const SizedBox(width: 8),
        Flexible(child: Text(text, style: VgText.meta)),
      ],
    );
  }
}

/// Keadaan kosong: ikon, judul, pesan, dan aksi opsional.
class VgEmptyState extends StatelessWidget {
  const VgEmptyState({super.key, required this.icon, required this.title, required this.message, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cta = action;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 32, color: kInkMuted),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kInk),
          ),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center, style: VgText.body),
          if (cta != null) ...[const SizedBox(height: 16), cta],
        ],
      ),
    );
  }
}

/// Indikator putar dengan keterangan saat daftar pertama kali dimuat.
class VgLoadingBlock extends StatelessWidget {
  const VgLoadingBlock({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: VgText.meta),
        ],
      ),
    );
  }
}

/// Garis kemajuan tipis saat menyegarkan data yang sudah tampil.
class VgRefreshBar extends StatelessWidget {
  const VgRefreshBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: const LinearProgressIndicator(minHeight: 2, color: kGreen, backgroundColor: kRaised),
    );
  }
}

// ---------------------------------------------------------------- app bar

/// Tanda daun VoluGreen, sama dengan di layar masuk.
class VgLogoMark extends StatelessWidget {
  const VgLogoMark({super.key});

  @override
  Widget build(BuildContext context) => const Icon(Icons.eco, size: 24, color: kGreen);
}

/// Penanda peran, berupa teks tenang.
class VgRolePill extends StatelessWidget {
  const VgRolePill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: kInkMuted));
}

/// App bar relawan, gayanya mengikuti tema aplikasi.
AppBar vgAppBar({required Widget title, List<Widget>? actions}) => AppBar(title: title, actions: actions);

// ---------------------------------------------------------------- forms

/// Dekorasi field mengikuti tema; menambah ikon awalan yang ikut berwarna
/// saat fokus atau galat.
InputDecoration vgInputDecoration({String? hint, IconData? icon, String? errorText, Widget? suffixIcon}) {
  return InputDecoration(
    hintText: hint,
    hintMaxLines: 3,
    errorText: errorText,
    errorMaxLines: 3,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    prefixIcon: icon == null ? null : Icon(icon, size: 18),
    prefixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.error)) return kBrick;
      if (states.contains(WidgetState.focused)) return kGreen;
      return kInkMuted;
    }),
    suffixIcon: suffixIcon,
  );
}

/// Label di atas field, dengan penanda wajib dan [trailing] opsional.
class VgFieldLabel extends StatelessWidget {
  const VgFieldLabel(this.text, {super.key, this.isRequired = false, this.trailing});

  final String text;
  final bool isRequired;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final side = trailing;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: text,
                children: [if (isRequired) const TextSpan(text: ' *', style: TextStyle(color: kBrick))],
              ),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kInk),
            ),
          ),
          if (side != null) ...[const SizedBox(width: 8), side],
        ],
      ),
    );
  }
}

/// Hitungan karakter; berubah hijau setelah [length] mencapai [minimum].
class VgMinLengthBadge extends StatelessWidget {
  const VgMinLengthBadge({super.key, required this.length, required this.minimum});

  final int length;
  final int minimum;

  @override
  Widget build(BuildContext context) {
    final ok = length >= minimum;
    return Text(
      '$length/$minimum karakter',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: ok ? kGreen : kInkMuted,
        fontFeatures: kTabular,
      ),
    );
  }
}

// ---------------------------------------------------------------- sheets

/// Bottom sheet yang menyesuaikan keyboard; bentuk dan warna dari tema.
Future<T?> showVgSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(context: context, isScrollControlled: true, useSafeArea: true, builder: builder);
}

/// Isi sheet yang bisa digulir, dengan pegangan seret, memberi ruang untuk
/// keyboard dan navigasi sistem.
class VgSheetFrame extends StatelessWidget {
  const VgSheetFrame({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom + MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(color: kControlLine, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

/// Kepala sheet: label konteks dengan ikon, judul, dan keterangan.
class VgSheetHeader extends StatelessWidget {
  const VgSheetHeader({
    super.key,
    required this.eyebrow,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.color = kInkMuted,
  });

  final String eyebrow;
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final sub = subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(eyebrow, style: VgText.eyebrow.copyWith(color: color))),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        Text(title, style: VgText.heading),
        if (sub != null) ...[const SizedBox(height: 4), Text(sub, style: VgText.meta)],
      ],
    );
  }
}
