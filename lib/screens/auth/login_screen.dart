import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../core/google_auth.dart';
import '../../widgets/common.dart';
import '../explore/explore_screen.dart';
import '../privacy_screen.dart';
import '../splash_screen.dart' show BrandMark, EyebrowPill;
import 'auth_form.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  Future<void> _google() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await context.read<AuthProvider>().loginWithGoogle();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openGuest() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Jelajahi kegiatan')),
        body: const SafeArea(child: ExploreScreen(guest: true)),
      ),
    ),
  );

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().login(_username.text.trim(), _password.text);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPage,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                const Row(
                  children: [
                    BrandMark(size: 36),
                    SizedBox(width: 10),
                    Text(
                      'VoluGreen',
                      style: TextStyle(color: kInk, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.5),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Align(alignment: Alignment.centerLeft, child: EyebrowPill('Ayo jaga lingkungan')),
                const SizedBox(height: 16),
                const HeadlineText('Aksi kecil,\nbumi lebih ', 'hijau', size: 38),
                const SizedBox(height: 12),
                const Text(
                  'Temukan aksi bersih lingkungan, urban farming, dan penanaman pohon dari komunitas di kotamu',
                  style: TextStyle(color: kInkSecondary, fontSize: 14, height: 1.5),
                ),
                const SizedBox(height: 20),
                const _PhotoStrip(),
                const SizedBox(height: 20),
                AppCard(
                  margin: EdgeInsets.zero,
                  radius: 28,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Masuk ke akunmu',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.6,
                                color: kInk,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Relawan, penyelenggara, dan admin memakai akun yang sama dengan situs web',
                              style: TextStyle(color: kInkSecondary, fontSize: 13, height: 1.4),
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _username,
                              enabled: !_busy,
                              autofillHints: const [AutofillHints.username],
                              autocorrect: false,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: requiredText,
                              decoration: InputDecoration(
                                labelText: 'Email atau username',
                                prefixIcon: const Icon(Icons.alternate_email_rounded, size: 20),
                                errorText: fieldError(_error, 'username'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AuthPasswordField(
                              controller: _password,
                              label: 'Kata sandi',
                              enabled: !_busy,
                              errorText: fieldError(_error, 'password'),
                              onSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: 16),
                            AuthFormError(_error, fields: const {'username', 'password'}),
                            ArrowPillButton(
                              onPressed: _busy ? null : _submit,
                              label: _busy ? 'Sedang masuk…' : 'Masuk',
                            ),
                            if (GoogleAuth.available) ...[
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _google,
                                icon: const _GoogleG(),
                                label: const Text('Lanjutkan dengan Google'),
                              ),
                            ],
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                    ),
                              child: const Text('Belum punya akun? Daftar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _GuestTile(onTap: _busy ? null : _openGuest),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: kInkMuted,
                      textStyle: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
                    child: const Text('Kebijakan privasi'),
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

/// Foto pepohonan dalam kartu membulat, dengan tiga ilustrasi kategori
/// sebagai pratinjau jenis kegiatan.
class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 156,
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/volugreen_auth.jpg', fit: BoxFit.cover, excludeFromSemantics: true),
                const Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: EdgeInsets.all(10),
                    child: CoverPill('Kegiatan di kotamu', icon: Icons.eco_rounded, color: kForest),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              for (final (i, k) in const ['Penanaman Mangrove', 'Pertanian Perkotaan'].indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ActivityCover(kategori: k, id: i, height: double.infinity),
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

/// Pintasan mode tamu dalam ubin kaca.
class _GuestTile extends StatelessWidget {
  const _GuestTile({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    margin: EdgeInsets.zero,
    child: ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: const GlassIcon(Icons.explore_rounded),
      title: const Text('Lihat kegiatan tanpa masuk', style: TextStyle(fontWeight: FontWeight.w700)),
      subtitle: const Text('Jelajahi daftar dan peta kegiatan', style: TextStyle(color: kInkMuted)),
      trailing: const Icon(Icons.chevron_right_rounded, color: kInkMuted),
    ),
  );
}

/// Huruf G Google dari teks, tanpa aset gambar tambahan.
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) => const Text(
    'G',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF4285F4)),
  );
}
