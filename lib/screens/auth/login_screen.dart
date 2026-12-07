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
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: authBackground,
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: AuthFormBody(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: authGreen,
                    image: DecorationImage(
                      image: AssetImage('assets/volugreen_auth.jpg'),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Color(0xCC0B3B2E),
                        BlendMode.srcOver,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const CircleAvatar(
                              radius: 16,
                              backgroundColor: authYellow,
                              foregroundColor: authGreen,
                              child: Icon(Icons.eco_outlined, size: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'VoluGreen',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Masuk dan lanjutkan aksimu',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
                style: FilledButton.styleFrom(backgroundColor: authGreen),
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
              const Divider(),
              TextButton.icon(
                icon: const Icon(Icons.travel_explore),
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
