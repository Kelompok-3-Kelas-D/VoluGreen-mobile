import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../core/google_auth.dart';
import '../../widgets/common.dart';
import '../explore/explore_screen.dart';
import '../privacy_screen.dart';
import '../splash_screen.dart' show BrandMark;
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

  /// Membuka layar daftar. Setelah akun dibuat, kredensialnya diisikan ke
  /// form ini sehingga pengguna cukup menekan Masuk.
  Future<void> _openRegister() async {
    final created = await Navigator.push<(String, String)>(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (created == null || !mounted) return;
    setState(() {
      _username.text = created.$1;
      _password.text = created.$2;
      _error = null;
    });
    showSnack(context, 'Akun berhasil dibuat. Tekan Masuk untuk melanjutkan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kForest,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ForestBackdrop(strength: .8),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    const Row(
                      children: [
                        BrandMark(size: 40),
                        SizedBox(width: 12),
                        Text(
                          'VoluGreen',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.6,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Align(alignment: Alignment.centerLeft, child: SproutPill('Ayo jaga lingkungan')),
                    const SizedBox(height: 12),
                    const Text.rich(
                      TextSpan(
                        text: 'Aksi kecil hari ini, ',
                        children: [
                          TextSpan(
                            text: 'bumi lebih hijau',
                            style: TextStyle(color: kSun),
                          ),
                          TextSpan(text: ' esok.'),
                        ],
                      ),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        height: 1.08,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _ActivityPhotos(),
                    const SizedBox(height: 16),
                    _SolidCard(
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
                              _SunButton(onPressed: _busy ? null : _submit, label: _busy ? 'Sedang masuk…' : 'Masuk'),
                              if (GoogleAuth.available) ...[
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _busy ? null : _google,
                                  icon: const _GoogleG(),
                                  label: const Text('Lanjutkan dengan Google'),
                                ),
                              ],

                              const SizedBox(height: 4),
                              TextButton(
                                onPressed: _busy ? null : _openRegister,
                                child: const Text('Belum punya akun? Daftar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _GuestCard(onTap: _busy ? null : _openGuest),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: kOnForestMuted,
                          textStyle: const TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () =>
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())),
                        child: const Text('Kebijakan privasi dan kredit foto'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol utama kuning matahari dengan panah, seperti tombol CTA situs web.
class _SunButton extends StatelessWidget {
  const _SunButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: kSun,
      foregroundColor: kSunInk,
      disabledBackgroundColor: kSun.withValues(alpha: .5),
      minimumSize: const Size(0, 54),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [Text(label), const SizedBox(width: 8), const Icon(Icons.north_east_rounded, size: 18)],
    ),
  );
}

/// Kartu hijau hutan seperti "Mulai aksimu" di situs web: pintasan mode tamu.
class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: const _SolidCard(
        dark: true,
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MULAI AKSIMU',
              style: TextStyle(color: kSun, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.4),
            ),
            SizedBox(height: 8),
            Text(
              'Lihat kegiatan tanpa masuk',
              style: TextStyle(fontSize: 18, height: 1.2, fontWeight: FontWeight.w800, letterSpacing: -.4),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Jelajahi kegiatan',
                  style: TextStyle(color: kSun, fontWeight: FontWeight.w800),
                ),
                SizedBox(width: 6),
                Icon(Icons.north_east_rounded, size: 16, color: kSun),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Kartu padat tanpa efek buram: putih untuk form, hijau hutan untuk pintasan.
class _SolidCard extends StatelessWidget {
  const _SolidCard({required this.child, this.dark = false, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final bool dark;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: dark ? kWebForest : Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: dark ? const Color(0x33FFFFFF) : Colors.white),
      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 32, offset: Offset(0, 14))],
    ),
    child: dark
        ? OnForest(
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: child,
            ),
          )
        : child,
  );
}

/// Tiga foto kegiatan nyata berukuran ringkas: gambaran singkat jenis aksi
/// yang bisa diikuti.
class _ActivityPhotos extends StatelessWidget {
  const _ActivityPhotos();

  static const _items = [
    ('Penanaman Mangrove', 'Mangrove'),
    ('Aksi Bersih Pantai dan Sungai', 'Bersih pantai'),
    ('Pertanian Perkotaan', 'Kebun kota'),
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 92,
    child: Row(
      children: [
        for (final (i, item) in _items.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ActivityCover(
                kategori: item.$1,
                id: 0,
                height: 92,
                scrim: true,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      item.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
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
