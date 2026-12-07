import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/models.dart';
import '../../widgets/common.dart';
import 'volunteer_ui.dart';

/// Volunteer registration form: creates a new registration for [activity] or
/// updates the information of an [existing] one.
///
/// Pops with `true` on success so callers (e.g. `ActivityDetailScreen` and
/// `RegistrationsScreen`) know they should reload.
class RegisterFormScreen extends StatefulWidget {
  const RegisterFormScreen({super.key, this.activity, this.existing})
      : assert(activity != null || existing != null);
  final Activity? activity;
  final Registration? existing;

  @override
  State<RegisterFormScreen> createState() => _RegisterFormScreenState();
}

class _RegisterFormScreenState extends State<RegisterFormScreen> {
  late final _motivasi = TextEditingController(text: widget.existing?.motivasi);
  late final _kontak = TextEditingController(text: widget.existing?.kontakDarurat);
  late final _pengalaman = TextEditingController(text: widget.existing?.pengalaman);
  late final _kebutuhan = TextEditingController(text: widget.existing?.kebutuhanKhusus);
  bool _busy = false;
  bool _committed = true;
  ApiException? _err;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    // Rebuild on typing so the live motivation counter stays accurate.
    _motivasi.addListener(_onMotivasiChanged);
  }

  void _onMotivasiChanged() => setState(() {});

  @override
  void dispose() {
    _motivasi.removeListener(_onMotivasiChanged);
    _motivasi.dispose();
    _kontak.dispose();
    _pengalaman.dispose();
    _kebutuhan.dispose();
    super.dispose();
  }

  /// Sends the form: `PATCH volunteer/registrations/<id>/` when editing,
  /// otherwise `POST volunteer/activities/<id>/register/`. Server validation
  /// errors are kept in [_err] and shown per field.
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _err = null;
    });
    final api = context.read<ApiClient>();
    final body = {
      'motivasi': _motivasi.text.trim(),
      'kontak_darurat': _kontak.text.trim(),
      'pengalaman_relevan': _pengalaman.text.trim(),
      'kebutuhan_khusus': _kebutuhan.text.trim(),
    };
    try {
      if (_isEditing) {
        await api.patch('volunteer/registrations/${widget.existing!.id}/', body);
      } else {
        await api.post('volunteer/activities/${widget.activity!.id}/register/', body);
      }
      if (!mounted) return;
      showSnack(context, _isEditing ? 'Pendaftaran diperbarui.' : 'Pendaftaran terkirim, menunggu konfirmasi penyelenggara.');
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _err = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Message for the global error banner: non-field errors (`__all__`) or a
  /// generic message when the server returned no field errors.
  String? get _globalError {
    final e = _err;
    if (e == null) return null;
    final all = e.errors['__all__'];
    if (all != null && all.isNotEmpty) return all.first;
    if (e.errors.isEmpty) return e.message;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final globalError = _globalError;
    return Scaffold(
      backgroundColor: VgColors.canvasBg,
      appBar: vgAppBar(title: Text(_isEditing ? 'Ubah pendaftaran' : 'Daftar kegiatan')),
      body: SafeArea(
        top: false,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
          _buildHero(),
          const SizedBox(height: 14),
          _PolicyTip(),
          const SizedBox(height: 14),
          VgSurfaceCard(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_isEditing ? 'PERBARUI INFORMASI' : 'FORMULIR RELAWAN', style: VgText.eyebrow),
              const SizedBox(height: 4),
              Text(_isEditing ? 'Ubah data pendaftaranmu' : 'Ceritakan dirimu kepada penyelenggara',
                  style: VgText.heading),
              const SizedBox(height: 18),
              if (globalError != null) ...[
                VgCallout(
                  tone: VgTone.danger,
                  icon: Icons.error_outline_rounded,
                  title: 'PENDAFTARAN BELUM BERHASIL',
                  message: globalError,
                ),
                const SizedBox(height: 16),
              ],
              VgFieldLabel(
                'Motivasi mengikuti kegiatan',
                isRequired: true,
                trailing: VgMinLengthBadge(length: _motivasi.text.trim().length, minimum: 10),
              ),
              TextField(
                controller: _motivasi,
                maxLines: 4,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: vgInputDecoration(
                  hint:
                      'Ceritakan alasanmu ingin bergabung dan kontribusi yang ingin kamu berikan (minimal 10 karakter)...',
                  errorText: fieldError(_err, 'motivasi'),
                ),
              ),
              const SizedBox(height: 16),
              const VgFieldLabel('Kontak darurat (Nomor HP / WhatsApp)', isRequired: true),
              TextField(
                controller: _kontak,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: vgInputDecoration(
                  hint: 'Contoh: +62 812 3456 7890',
                  icon: Icons.phone_in_talk_outlined,
                  errorText: fieldError(_err, 'kontak_darurat'),
                ),
              ),
              const SizedBox(height: 16),
              const VgFieldLabel('Pengalaman relevan (Opsional)'),
              TextField(
                controller: _pengalaman,
                maxLines: 3,
                minLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: vgInputDecoration(
                  hint: 'Pernah mengikuti kegiatan relawan lingkungan sebelumnya? Ceritakan singkat bila ada...',
                  errorText: fieldError(_err, 'pengalaman_relevan'),
                ),
              ),
              const SizedBox(height: 16),
              const VgFieldLabel('Kebutuhan khusus / kondisi medis (Opsional)'),
              TextField(
                controller: _kebutuhan,
                textCapitalization: TextCapitalization.sentences,
                decoration: vgInputDecoration(
                  hint: 'Contoh: Alergi debu, vegetarian, tidak ada',
                  icon: Icons.favorite_border_rounded,
                  errorText: fieldError(_err, 'kebutuhan_khusus'),
                ),
              ),
              const SizedBox(height: 18),
              _CommitmentTile(
                value: _committed,
                onChanged: (v) => setState(() => _committed = v),
              ),
              const SizedBox(height: 20),
              VgPrimaryCtaButton(
                label: _isEditing ? 'Simpan Perubahan' : 'Kirim Pendaftaran Relawan',
                icon: _isEditing ? Icons.check_rounded : Icons.arrow_outward_rounded,
                busy: _busy,
                onPressed: _committed && !_busy ? _submit : null,
              ),
              if (!_committed) ...[
                const SizedBox(height: 8),
                const Text('Centang pernyataan komitmen untuk melanjutkan.',
                    textAlign: TextAlign.center, style: VgText.meta),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  /// Hero banner summarizing the activity (create) or the registration (edit).
  Widget _buildHero() {
    final a = widget.activity;
    if (a != null) {
      final filled = (a.kuota - a.sisaKuota).clamp(0, a.kuota);
      final place = [a.namaLokasi, a.kota].where((s) => s.isNotEmpty).join(', ');
      return VgHeroBanner(
        eyebrow: 'RINGKASAN KEGIATAN',
        title: a.nama,
        trailing: a.kategori.isEmpty ? null : VgGoldPill(a.kategori),
        bottom: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (a.penyelenggara.isNotEmpty)
            VgHeroMeta(icon: Icons.apartment_rounded, text: 'Penyelenggara: ${a.penyelenggara}'),
          VgHeroMeta(icon: Icons.calendar_today_rounded, text: formatDate(a.tanggalMulai)),
          if (place.isNotEmpty) VgHeroMeta(icon: Icons.place_outlined, text: place),
          const SizedBox(height: 10),
          VgHeroStatStrip(items: [
            ('${a.kuota}', 'Total kuota'),
            ('$filled', 'Terisi'),
            ('${a.sisaKuota}', 'Sisa kuota'),
          ]),
        ]),
      );
    }
    final r = widget.existing!;
    return VgHeroBanner(
      eyebrow: 'PERBARUI PENDAFTARAN',
      eyebrowIcon: Icons.edit_note_rounded,
      title: r.kegiatanNama,
      trailing: VgStatusBadge(status: r.status, label: r.statusLabel),
      bottom: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        VgHeroMeta(icon: Icons.calendar_today_rounded, text: formatDate(r.tanggalMulai)),
        if (r.lokasi.isNotEmpty) VgHeroMeta(icon: Icons.place_outlined, text: r.lokasi),
      ]),
    );
  }
}

/// Gold tip box explaining the one-registration-per-activity policy.
class _PolicyTip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return VgDetailBox(
      tone: VgTone.gold,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: VgColors.sunlightGold),
          child: const Icon(Icons.shield_outlined, size: 18, color: VgColors.ink),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: 'Kebijakan Satu Pendaftaran: ', style: TextStyle(fontWeight: FontWeight.w800)),
              TextSpan(
                  text: 'Setiap relawan hanya dapat mendaftar satu kali pada kegiatan yang sama. '
                      'Informasi masih dapat diperbarui sebelum jadwal kegiatan dimulai.'),
            ]),
            style: TextStyle(fontSize: 13.5, height: 1.5, color: VgColors.inkBody),
          ),
        ),
      ]),
    );
  }
}

/// Tappable commitment checkbox that gates the submit button.
class _CommitmentTile extends StatelessWidget {
  const _CommitmentTile({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: value ? VgColors.mintSoft : VgColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: value ? VgColors.mintBorder : VgColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: VgColors.forest,
              side: const BorderSide(color: VgColors.faint, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Saya berkomitmen hadir tepat waktu sesuai jadwal kegiatan dan mematuhi '
                  'panduan keselamatan dari penyelenggara.',
                  style: TextStyle(fontSize: 13.5, height: 1.45, color: VgColors.inkBody),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
