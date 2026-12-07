import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../widgets/common.dart';
import '../explore/explore_screen.dart';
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
    return Scaffold(
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: AuthFormBody(
            children: [
              const _ParkHeader(),
              const SizedBox(height: 24),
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
              TextButton(
                onPressed: _busy
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      ),
                child: const Text('Belum punya akun? Daftar'),
              ),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.travel_explore, size: 18),
                onPressed: _busy
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              title: const Text('Jelajahi kegiatan'),
                            ),
                            body: const SafeArea(
                              child: ExploreScreen(guest: true),
                            ),
                          ),
                        ),
                      ),
                label: const Text('Lihat kegiatan tanpa masuk'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Foto taman di kepala layar masuk. Merek dan judul diletakkan di area
/// langit yang tenang, dengan selubung putih tipis agar teks tetap terbaca.
class _ParkHeader extends StatelessWidget {
  const _ParkHeader();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: SizedBox(
      height: 240,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/volugreen_auth.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.6)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, .55],
                colors: [Color(0xCCFFFFFF), Color(0x00FFFFFF)],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco, size: 24, color: kGreen),
                    SizedBox(width: 8),
                    Text(
                      'VoluGreen',
                      style: TextStyle(color: kInk, fontSize: 24, fontWeight: FontWeight.w600, letterSpacing: -0.6),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  'Temukan dan ikuti kegiatan relawan untuk lingkungan',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kInkSecondary, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
