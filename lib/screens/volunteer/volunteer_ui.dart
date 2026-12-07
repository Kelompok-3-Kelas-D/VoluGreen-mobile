import 'package:flutter/material.dart';

/// Design tokens and reusable UI primitives for Modul 3 (Alur Relawan).
///
/// The palette mirrors the VoluGreen web stylesheets (`style.css` and
/// `volunteer.css`) so the mobile volunteer flow feels like the same product.
/// Everything here is scoped to `lib/screens/volunteer/` on purpose, so the
/// shared files owned by other modules stay untouched.

// ---------------------------------------------------------------- tokens

/// Color tokens following a 60–30–10 split: botanical neutrals for canvas and
/// surfaces (60%), deep canopy greens for structure and typography (30%), and
/// sunlight gold / terracotta reserved for actions, highlights, and alerts (10%).
abstract final class VgColors {
  // 60% — atmospheric botanical neutrals.
  static const canvasBg = Color(0xFFF2F5F3);
  static const surface = Color(0xFFFFFFFF);
  static const mintSoft = Color(0xFFF0F6F2);
  static const mintBorder = Color(0xFFE2EDE6);
  static const line = Color(0xFFD7E2DB);

  // 30% — deep canopy greens and forest ink.
  static const canopyDeep = Color(0xFF0B3B2E);
  static const forest = Color(0xFF114B3B);
  static const emeraldMid = Color(0xFF1D5E4A);
  static const leafAccent = Color(0xFF2E7D4F);
  static const ink = Color(0xFF10261F);
  static const inkBody = Color(0xFF2C4038);
  static const muted = Color(0xFF56675F);
  static const faint = Color(0xFF8A9A92);

  // 10% — sunlight gold and terracotta accents.
  static const sunlightGold = Color(0xFFF6D24A);
  static const goldSoft = Color(0xFFFBE9A0);
  static const goldWash = Color(0xFFFCF4D6);
  static const goldLine = Color(0xFFF1E2A6);
  static const goldInk = Color(0xFF8A5A00);
  static const danger = Color(0xFFB4432F);
  static const dangerWash = Color(0xFFFBE7E2);
}

/// Typography scale used across the volunteer screens.
abstract final class VgText {
  static const eyebrow = TextStyle(
      fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 1.0, color: VgColors.emeraldMid);
  static const heading = TextStyle(
      fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.4, height: 1.2, color: VgColors.ink);
  static const sectionTitle =
      TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: VgColors.ink);
  static const cardTitle = TextStyle(
      fontSize: 17.5, fontWeight: FontWeight.w700, letterSpacing: -0.3, height: 1.25, color: VgColors.ink);
  static const metaLabel = TextStyle(
      fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: VgColors.muted);
  static const body =
      TextStyle(fontSize: 14, fontWeight: FontWeight.w500, height: 1.45, color: VgColors.inkBody);
  static const meta =
      TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.35, color: VgColors.muted);
  static const metric = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.1,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

// ---------------------------------------------------------------- tones

/// Surface tones for nested boxes and callouts.
enum VgTone { mint, gold, danger, neutral }

/// Resolves a [VgTone] into (background, border, accent foreground).
(Color, Color, Color) _toneColors(VgTone tone) => switch (tone) {
      VgTone.mint => (VgColors.mintSoft, VgColors.mintBorder, VgColors.forest),
      VgTone.gold => (VgColors.goldWash, VgColors.goldLine, VgColors.goldInk),
      VgTone.danger => (VgColors.dangerWash, const Color(0x40B4432F), VgColors.danger),
      VgTone.neutral => (const Color(0xFFEEF2F0), const Color(0xFFCFD9D3), VgColors.muted),
    };

// ---------------------------------------------------------------- status

/// Visual treatment (colors, icon, fallback label) of a registration status.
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

  /// Indonesian label used when the server does not provide one.
  final String label;
}

/// Returns the [VgStatusStyle] for a backend status code (case-insensitive).
VgStatusStyle vgStatusStyle(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING':
      return const VgStatusStyle(
          background: Color(0xFFFCF4D6),
          border: Color(0xFFF1E2A6),
          foreground: Color(0xFF8A5A00),
          icon: Icons.schedule_rounded,
          label: 'Menunggu');
    case 'ACCEPTED':
      return const VgStatusStyle(
          background: Color(0xFFE2EDE6),
          border: Color(0xFFB8D4C3),
          foreground: Color(0xFF114B3B),
          icon: Icons.verified_rounded,
          label: 'Diterima');
    case 'COMPLETED':
      return const VgStatusStyle(
          background: Color(0xFF114B3B),
          border: Color(0xFF0B3B2E),
          foreground: Color(0xFFF6D24A),
          icon: Icons.workspace_premium_rounded,
          label: 'Selesai');
    case 'CANCELLED':
      return const VgStatusStyle(
          background: Color(0xFFEEF2F0),
          border: Color(0xFFCFD9D3),
          foreground: Color(0xFF56675F),
          icon: Icons.cancel_outlined,
          label: 'Dibatalkan');
    case 'REJECTED':
      return const VgStatusStyle(
          background: Color(0xFFFBE7E2),
          border: Color(0xFFEABFB5),
          foreground: Color(0xFFB4432F),
          icon: Icons.highlight_off_rounded,
          label: 'Ditolak');
    case 'ABSENT':
      return const VgStatusStyle(
          background: Color(0xFFFDF0EC),
          border: Color(0xFFECC8BE),
          foreground: Color(0xFF9E3B28),
          icon: Icons.person_off_outlined,
          label: 'Tidak Hadir');
    default:
      return VgStatusStyle(
          background: VgColors.mintSoft,
          border: VgColors.line,
          foreground: VgColors.muted,
          icon: Icons.help_outline_rounded,
          label: status);
  }
}

/// Compact pill showing a registration status. Prefers the server-provided
/// [label] and falls back to the default Indonesian label.
class VgStatusBadge extends StatelessWidget {
  const VgStatusBadge({super.key, required this.status, this.label = ''});

  final String status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = vgStatusStyle(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: s.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: s.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(s.icon, size: 14, color: s.foreground),
        const SizedBox(width: 5),
        Text(label.trim().isEmpty ? s.label : label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: s.foreground)),
      ]),
    );
  }
}

/// Internal state of one node in [VgStatusStepper].
enum _StepState { done, current, failed, upcoming }

/// Three-node journey bar: Terkirim → Dikonfirmasi → Selesai, with terminal
/// states (Ditolak, Dibatalkan, Tidak Hadir) shown as failed nodes.
class VgStatusStepper extends StatelessWidget {
  const VgStatusStepper({super.key, required this.status});

  final String status;

  /// Maps the status code to the label and state of each node.
  List<(String, _StepState)> _steps() {
    switch (status.toUpperCase()) {
      case 'ACCEPTED':
        return const [
          ('Terkirim', _StepState.done),
          ('Dikonfirmasi', _StepState.done),
          ('Selesai', _StepState.current),
        ];
      case 'COMPLETED':
        return const [
          ('Terkirim', _StepState.done),
          ('Dikonfirmasi', _StepState.done),
          ('Selesai', _StepState.done),
        ];
      case 'ABSENT':
        return const [
          ('Terkirim', _StepState.done),
          ('Dikonfirmasi', _StepState.done),
          ('Tidak Hadir', _StepState.failed),
        ];
      case 'REJECTED':
        return const [
          ('Terkirim', _StepState.done),
          ('Ditolak', _StepState.failed),
          ('Selesai', _StepState.upcoming),
        ];
      case 'CANCELLED':
        return const [
          ('Terkirim', _StepState.done),
          ('Dibatalkan', _StepState.failed),
          ('Selesai', _StepState.upcoming),
        ];
      default: // PENDING and unknown codes.
        return const [
          ('Terkirim', _StepState.done),
          ('Dikonfirmasi', _StepState.current),
          ('Selesai', _StepState.upcoming),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps();
    // A volunteer-initiated cancellation is neutral, not an error.
    final failedColor = status.toUpperCase() == 'CANCELLED' ? VgColors.muted : VgColors.danger;

    Widget connector(_StepState? target) => Container(
          height: 2.5,
          color: switch (target) {
            null => Colors.transparent,
            _StepState.upcoming => VgColors.line,
            _ => VgColors.forest,
          },
        );

    Widget dot(_StepState s) => switch (s) {
          _StepState.done => Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.forest),
              child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            ),
          _StepState.current => Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VgColors.sunlightGold,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [BoxShadow(color: VgColors.goldSoft, spreadRadius: 3)],
              ),
              child: Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.forest),
                ),
              ),
            ),
          _StepState.failed => Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(shape: BoxShape.circle, color: failedColor),
              child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
            ),
          _StepState.upcoming => Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: VgColors.surface,
                border: Border.all(color: VgColors.line, width: 2),
              ),
            ),
        };

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < steps.length; i++)
        Expanded(
          child: Column(children: [
            Row(children: [
              Expanded(child: connector(i == 0 ? null : steps[i].$2)),
              dot(steps[i].$2),
              Expanded(child: connector(i == steps.length - 1 ? null : steps[i + 1].$2)),
            ]),
            const SizedBox(height: 6),
            Text(
              steps[i].$1,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: switch (steps[i].$2) {
                  _StepState.failed => failedColor,
                  _StepState.upcoming => VgColors.faint,
                  _ => VgColors.ink,
                },
              ),
            ),
          ]),
        ),
    ]);
  }
}

// ---------------------------------------------------------------- buttons

/// Signature VoluGreen call-to-action: a sunlight-gold pill with a trailing
/// forest-green circle (mirrors `.cta` on the web). Shows a spinner when [busy].
class VgPrimaryCtaButton extends StatelessWidget {
  const VgPrimaryCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_outward_rounded,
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
    final enabled = onPressed != null && !busy;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: VgColors.ink),
    );
    return Opacity(
      opacity: enabled || busy ? 1 : 0.55,
      child: Material(
        color: VgColors.sunlightGold,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 6, 6),
            child: Row(mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min, children: [
              if (fullWidth) Expanded(child: text) else Flexible(child: text),
              const SizedBox(width: 12),
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.forest),
                child: Center(
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: VgColors.sunlightGold),
                        )
                      : Icon(icon, size: 18, color: VgColors.sunlightGold),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Color variants for [VgPillButton].
enum VgPillTone { neutral, mint, danger, forest }

/// Secondary pill-shaped action button used in card action rows.
class VgPillButton extends StatelessWidget {
  const VgPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = VgPillTone.neutral,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VgPillTone tone;

  @override
  Widget build(BuildContext context) {
    final (fg, bg, border) = switch (tone) {
      VgPillTone.neutral => (VgColors.inkBody, VgColors.surface, VgColors.line),
      VgPillTone.mint => (VgColors.forest, VgColors.mintSoft, VgColors.mintBorder),
      VgPillTone.danger => (VgColors.danger, VgColors.surface, const Color(0x66B4432F)),
      VgPillTone.forest => (Colors.white, VgColors.forest, VgColors.forest),
    };
    final style = TextButton.styleFrom(
      foregroundColor: fg,
      backgroundColor: bg,
      side: BorderSide(color: border),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      minimumSize: const Size(0, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
    );
    final iconData = icon;
    if (iconData == null) {
      return TextButton(onPressed: onPressed, style: style, child: Text(label));
    }
    return TextButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(iconData, size: 17),
      label: Text(label),
    );
  }
}

// ---------------------------------------------------------------- surfaces

/// Dark canopy gradient banner with soft decorative circles, an eyebrow pill,
/// a bold title, and an optional [bottom] area (metrics, metadata, ...).
class VgHeroBanner extends StatelessWidget {
  const VgHeroBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    this.eyebrowIcon = Icons.eco_rounded,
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
    Widget circle(double size, Color color) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        );

    final sub = subtitle;
    final extra = bottom;
    final side = trailing;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [VgColors.canopyDeep, VgColors.forest, VgColors.emeraldMid],
        ),
        boxShadow: const [BoxShadow(color: Color(0x330B3B2E), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Stack(fit: StackFit.passthrough, children: [
        Positioned(top: -60, right: -40, child: circle(170, Colors.white.withValues(alpha: 0.05))),
        Positioned(
            bottom: -70, right: 40, child: circle(130, VgColors.sunlightGold.withValues(alpha: 0.08))),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(eyebrowIcon, size: 13, color: VgColors.sunlightGold),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        eyebrow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VgText.eyebrow.copyWith(color: VgColors.sunlightGold, fontSize: 11),
                      ),
                    ),
                  ]),
                ),
              ),
              if (side != null) ...[const SizedBox(width: 10), Flexible(child: side)],
            ]),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.15,
                color: Colors.white,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 8),
              Text(sub,
                  style: TextStyle(fontSize: 14, height: 1.5, color: Colors.white.withValues(alpha: 0.82))),
            ],
            if (extra != null) ...[const SizedBox(height: 18), extra],
          ]),
        ),
      ]),
    );
  }
}

/// Translucent glass strip of evenly spaced metrics for use inside [VgHeroBanner].
class VgHeroStatStrip extends StatelessWidget {
  const VgHeroStatStrip({super.key, required this.items});

  /// Pairs of (value, label).
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Container(width: 1, height: 32, color: Colors.white.withValues(alpha: 0.16)),
          Expanded(
            child: Column(children: [
              Text(items[i].$1, style: VgText.metric.copyWith(color: Colors.white, fontSize: 22)),
              const SizedBox(height: 2),
              Text(
                items[i].$2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.72),
                ),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

/// Icon + text metadata line for dark backgrounds (inside [VgHeroBanner]).
class VgHeroMeta extends StatelessWidget {
  const VgHeroMeta({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: VgColors.sunlightGold),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text,
              style: TextStyle(fontSize: 13.5, height: 1.4, color: Colors.white.withValues(alpha: 0.9))),
        ),
      ]),
    );
  }
}

/// Small sunlight-gold pill (e.g. activity category on a hero banner).
class VgGoldPill extends StatelessWidget {
  const VgGoldPill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: VgColors.sunlightGold, borderRadius: BorderRadius.circular(999)),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: VgColors.ink),
      ),
    );
  }
}

/// Standard white card: 20px radius, 1px line border, soft botanical shadow.
class VgSurfaceCard extends StatelessWidget {
  const VgSurfaceCard({
    super.key,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: VgColors.surface,
        borderRadius: radius,
        border: Border.all(color: VgColors.line),
        boxShadow: const [BoxShadow(color: Color(0x1010261F), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Nested container (14px radius) for details, notes, and alerts. An optional
/// [accentColor] draws a 3px bar on the left edge (used for quotes).
class VgDetailBox extends StatelessWidget {
  const VgDetailBox({
    super.key,
    this.tone = VgTone.mint,
    this.padding = const EdgeInsets.all(14),
    this.accentColor,
    required this.child,
  });

  final VgTone tone;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (bg, border, _) = _toneColors(tone);
    final content = Padding(padding: padding, child: child);
    final accent = accentColor;
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: accent == null
          ? content
          : IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(width: 3, color: accent),
                Expanded(child: content),
              ]),
            ),
    );
  }
}

/// Toned box with an icon, an uppercase [title], and a [message].
class VgCallout extends StatelessWidget {
  const VgCallout({
    super.key,
    required this.tone,
    required this.icon,
    required this.title,
    required this.message,
  });

  final VgTone tone;
  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final (_, _, fg) = _toneColors(tone);
    return VgDetailBox(
      tone: tone,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: fg),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: VgText.metaLabel.copyWith(color: fg)),
            const SizedBox(height: 3),
            Text(message, style: VgText.body),
          ]),
        ),
      ]),
    );
  }
}

/// Uppercase label above a value (web `dt` / `dd` pair).
class VgKeyValue extends StatelessWidget {
  const VgKeyValue({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: VgText.metaLabel),
      const SizedBox(height: 3),
      Text(value, style: VgText.body.copyWith(fontWeight: FontWeight.w600)),
    ]);
  }
}

/// Muted icon + text metadata item for light backgrounds.
class VgMetaItem extends StatelessWidget {
  const VgMetaItem({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: VgColors.muted),
      const SizedBox(width: 5),
      Flexible(child: Text(text, style: VgText.meta)),
    ]);
  }
}

/// Mint empty-state card with an icon badge, title, message, and optional action.
class VgEmptyState extends StatelessWidget {
  const VgEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cta = action;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: VgColors.mintSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: VgColors.mintBorder, width: 1.5),
      ),
      child: Column(children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.surface),
          child: Icon(icon, size: 26, color: VgColors.forest),
        ),
        const SizedBox(height: 14),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: VgColors.ink)),
        const SizedBox(height: 6),
        Text(message, textAlign: TextAlign.center, style: VgText.meta.copyWith(fontSize: 13.5, height: 1.5)),
        if (cta != null) ...[const SizedBox(height: 16), cta],
      ]),
    );
  }
}

/// Centered spinner with a caption, used while a list loads for the first time.
class VgLoadingBlock extends StatelessWidget {
  const VgLoadingBlock({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(children: [
        const CircularProgressIndicator(color: VgColors.forest),
        const SizedBox(height: 14),
        Text(message, textAlign: TextAlign.center, style: VgText.meta),
      ]),
    );
  }
}

/// Thin progress bar shown while refreshing data that is already on screen.
class VgRefreshBar extends StatelessWidget {
  const VgRefreshBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: const LinearProgressIndicator(
        minHeight: 2,
        color: VgColors.forest,
        backgroundColor: VgColors.mintBorder,
      ),
    );
  }
}

// ---------------------------------------------------------------- app bar

/// Circular forest emblem with a gold leaf (mirrors `.logo-mark` on the web).
class VgLogoMark extends StatelessWidget {
  const VgLogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.forest),
      child: const Icon(Icons.eco_rounded, size: 18, color: VgColors.sunlightGold),
    );
  }
}

/// Subtle role indicator pill (e.g. "Relawan").
class VgRolePill extends StatelessWidget {
  const VgRolePill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: VgColors.mintSoft,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: VgColors.mintBorder),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: VgColors.forest)),
    );
  }
}

/// Clean white app bar with a hairline bottom border, shared by volunteer pages.
AppBar vgAppBar({required Widget title, List<Widget>? actions}) => AppBar(
      title: title,
      actions: actions,
      backgroundColor: VgColors.surface,
      foregroundColor: VgColors.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: VgColors.ink),
      shape: const Border(bottom: BorderSide(color: VgColors.line)),
    );

// ---------------------------------------------------------------- forms

/// Consistent text-field decoration: 14px rounded outline, forest focus ring,
/// terracotta error state, white fill, and focus-aware prefix icon tint.
InputDecoration vgInputDecoration({
  String? hint,
  IconData? icon,
  String? errorText,
  Widget? suffixIcon,
}) {
  OutlineInputBorder outline(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 14, color: VgColors.faint),
    hintMaxLines: 3,
    errorText: errorText,
    errorMaxLines: 3,
    filled: true,
    fillColor: VgColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    prefixIcon: icon == null ? null : Icon(icon, size: 20),
    prefixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.error)) return VgColors.danger;
      if (states.contains(WidgetState.focused)) return VgColors.forest;
      return VgColors.muted;
    }),
    suffixIcon: suffixIcon,
    border: outline(VgColors.line),
    enabledBorder: outline(VgColors.line),
    focusedBorder: outline(VgColors.forest, 2),
    errorBorder: outline(VgColors.danger),
    focusedErrorBorder: outline(VgColors.danger, 2),
  );
}

/// Bold field label shown above an input, with an optional required marker
/// and a [trailing] widget (e.g. a [VgMinLengthBadge]).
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
      child: Row(children: [
        Expanded(
          child: Text.rich(
            TextSpan(text: text, children: [
              if (isRequired) const TextSpan(text: ' *', style: TextStyle(color: VgColors.danger)),
            ]),
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: VgColors.ink),
          ),
        ),
        if (side != null) ...[const SizedBox(width: 8), side],
      ]),
    );
  }
}

/// Live character counter that turns green once [length] reaches [minimum].
class VgMinLengthBadge extends StatelessWidget {
  const VgMinLengthBadge({super.key, required this.length, required this.minimum});

  final int length;
  final int minimum;

  @override
  Widget build(BuildContext context) {
    final ok = length >= minimum;
    final color = ok ? VgColors.forest : VgColors.goldInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ok ? VgColors.mintBorder : VgColors.goldWash,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(ok ? Icons.check_circle_rounded : Icons.edit_note_rounded, size: 13, color: color),
        const SizedBox(width: 4),
        Text('$length/$minimum karakter',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- sheets

/// Opens a rounded, keyboard-aware modal bottom sheet in the volunteer style.
Future<T?> showVgSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: VgColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: builder,
  );
}

/// Scrollable sheet body with a drag handle; pads for the keyboard and the
/// system navigation area so content never overflows.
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: VgColors.line, borderRadius: BorderRadius.circular(999)),
            ),
          ),
          const SizedBox(height: 18),
          ...children,
        ],
      ),
    );
  }
}

/// Header for bottom sheets: colored eyebrow with icon, title, and subtitle.
class VgSheetHeader extends StatelessWidget {
  const VgSheetHeader({
    super.key,
    required this.eyebrow,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.color = VgColors.emeraldMid,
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
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 6),
        Expanded(child: Text(eyebrow, style: VgText.eyebrow.copyWith(color: color))),
        ?trailing,
      ]),
      const SizedBox(height: 8),
      Text(title, style: VgText.heading),
      if (sub != null) ...[const SizedBox(height: 4), Text(sub, style: VgText.meta)],
    ]);
  }
}
