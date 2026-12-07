import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_provider.dart';
import '../../widgets/common.dart';
import 'auth_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _description = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String _role = 'volunteer';
  String? _organizationType;
  bool _busy = false;
  ApiException? _error;

  bool get _isOrganizer => _role == 'organizer';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _city.dispose();
    _description.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().register({
        'role': _role,
        'name': _name.text.trim(),
        'username': _email.text.trim(),
        'phone_number': _phone.text.trim(),
        'city': _city.text.trim(),
        'password1': _password.text,
        'password2': _confirmation.text,
        'terms': true,
        if (_isOrganizer) ...{
          'organization_type': _organizationType,
          'organization_description': _description.text.trim(),
        },
      });
      if (mounted) Navigator.pop(context, (_email.text.trim(), _password.text));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String field, {
    String? hint,
    String? autofillHint,
    TextInputType? keyboardType,
    FormFieldValidator<String>? validator,
    int lines = 1,
    int? maxLength,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: lines,
      maxLength: maxLength,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      autofillHints: autofillHint == null ? null : [autofillHint],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: fieldError(_error, field),
        counterText: '',
      ),
    ),
  );

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Masukkan email';
    final separator = email.lastIndexOf('@');
    if (separator <= 0 || separator == email.length - 1) {
      return 'Masukkan alamat email yang valid';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        backgroundColor: authBackground,
        appBar: AppBar(title: const Text('Buat akun')),
        body: AutofillGroup(
          child: Form(
            key: _form,
            child: AuthFormBody(
              children: [
                SegmentedButton<String>(
                  expandedInsets: EdgeInsets.zero,
                  segments: const [
                    ButtonSegment(value: 'volunteer', label: Text('Relawan')),
                    ButtonSegment(
                      value: 'organizer',
                      label: Text('Penyelenggara'),
                    ),
                  ],
                  selected: {_role},
                  onSelectionChanged: _busy
                      ? null
                      : (selection) => setState(() {
                          _role = selection.single;
                          _error = null;
                          _form.currentState?.clearError();
                        }),
                ),
                if (_isOrganizer) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Admin akan memverifikasi organisasi setelah akun dibuat',
                  ),
                ],
                const SizedBox(height: 20),
                _field(
                  _name,
                  _isOrganizer ? 'Nama organisasi' : 'Nama lengkap',
                  'name',
                  validator: requiredText,
                  autofillHint: _isOrganizer
                      ? AutofillHints.organizationName
                      : AutofillHints.name,
                  maxLength: 150,
                ),
                _field(
                  _email,
                  'Email',
                  'username',
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  autofillHint: AutofillHints.email,
                  maxLength: 150,
                ),
                _field(
                  _phone,
                  'Nomor HP',
                  'phone_number',
                  hint: '+62 812 3456 7890',
                  keyboardType: TextInputType.phone,
                  autofillHint: AutofillHints.telephoneNumber,
                  validator: validatePhone,
                  maxLength: 20,
                ),
                _field(
                  _city,
                  _isOrganizer ? 'Kota (opsional)' : 'Kota domisili',
                  'city',
                  autofillHint: AutofillHints.addressCity,
                  validator: _isOrganizer ? null : requiredText,
                  maxLength: 100,
                ),
                if (_isOrganizer) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _organizationType,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Jenis organisasi',
                      errorText: fieldError(_error, 'organization_type'),
                    ),
                    items: [
                      for (final entry in organizationTypes.entries)
                        DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) => setState(() => _organizationType = value),
                    validator: (value) =>
                        value == null ? 'Pilih jenis organisasi' : null,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    _description,
                    'Tentang organisasi (opsional)',
                    'organization_description',
                    lines: 3,
                    maxLength: 2000,
                  ),
                ],
                AuthPasswordField(
                  controller: _password,
                  label: 'Kata sandi (minimal 8 karakter)',
                  enabled: !_busy,
                  isNew: true,
                  validator: validateNewPassword,
                  errorText: fieldError(_error, 'password1'),
                ),
                const SizedBox(height: 12),
                AuthPasswordField(
                  controller: _confirmation,
                  label: 'Ulangi kata sandi',
                  enabled: !_busy,
                  isNew: true,
                  validator: (value) => value != _password.text
                      ? 'Konfirmasi kata sandi belum cocok'
                      : requiredText(value),
                  errorText: fieldError(_error, 'password2'),
                  onSubmitted: (_) => _submit(),
                ),
                FormField<bool>(
                  initialValue: false,
                  validator: (value) => value == true
                      ? null
                      : 'Setujui Syarat & Ketentuan untuk mendaftar',
                  builder: (field) {
                    final error =
                        field.errorText ?? fieldError(_error, 'terms');
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: field.value,
                      onChanged: _busy ? null : field.didChange,
                      title: const Text('Saya menyetujui Syarat & Ketentuan'),
                      subtitle: error == null
                          ? null
                          : Text(
                              error,
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                AuthFormError(
                  _error,
                  fields: {
                    'name',
                    'username',
                    'phone_number',
                    'city',
                    'password1',
                    'password2',
                    'terms',
                    if (_isOrganizer) ...{
                      'organization_type',
                      'organization_description',
                    },
                  },
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: authGreen),
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Membuat akun…' : 'Daftar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
