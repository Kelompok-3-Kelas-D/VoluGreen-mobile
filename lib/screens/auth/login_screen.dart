import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../core/google_auth.dart';
import '../../widgets/common.dart';
import '../explore/explore_screen.dart';
import '../privacy_screen.dart';
import '../splash_screen.dart';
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
      await context.read<AuthProvider>().login(
        _username.text.trim(),
        _password.text,
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: kPage,
      body: Stack(
        children: [
          SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: media.size.height),
              child: Column(
                children: [
                  Stack(
                    children: [
                      const Positioned.fill(child: ForestBackdrop(strength: .8)),
                      _CoverHeader(topInset: media.padding.top),
                    ],
                  ),
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _FormSheet(
                        bottomInset: media.padding.bottom,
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
                                FilledButton(
                                  onPressed: _busy ? null : _submit,
                                  child: Text(_busy ? 'Sedang masuk…' : 'Masuk'),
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
                                const SizedBox(height: 8),
                                _GuestTile(onTap: _busy ? null : _openGuest),
                                const SizedBox(height: 16),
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
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                                    ),
                                    child: const Text('Kebijakan privasi'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sampul seperti situs web: merek, slogan dengan aksen kuning, di atas foto pepohonan.
class _CoverHeader extends StatelessWidget {
  const _CoverHeader({required this.topInset});
  final double topInset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(24, topInset + 24, 24, 64),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            BrandMark(size: 40),
            SizedBox(width: 12),
            Text(
              'VoluGreen',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -.6),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: kGlassOnForest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x26FFFFFF)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.spa_outlined, size: 14, color: kSun),
              SizedBox(width: 6),
              Text(
                'Ayo jaga lingkungan',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text.rich(
          TextSpan(
            text: 'Aksi kecil hari ini,\n',
            children: [
              TextSpan(text: 'bumi lebih hijau', style: TextStyle(color: kSun)),
              TextSpan(text: ' esok'),
            ],
          ),
          style: TextStyle(
            color: Colors.white,
            fontSize: 34,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.4,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Temukan aksi bersih lingkungan, urban farming, dan penanaman pohon dari komunitas di kotamu',
          style: TextStyle(color: kOnForestMuted, fontSize: 14, height: 1.45),
        ),
      ],
    ),
  );
}

/// Lembar putih berisi form, menutup bagian bawah sampul.
class _FormSheet extends StatelessWidget {
  const _FormSheet({required this.child, required this.bottomInset});
  final Widget child;
  final double bottomInset;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(24, 28, 24, 24 + bottomInset),
    decoration: const BoxDecoration(
      color: kPage,
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    child: child,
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
