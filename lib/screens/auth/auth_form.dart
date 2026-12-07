import 'package:flutter/material.dart';

import '../../core/api_client.dart';
import '../../widgets/common.dart';

/// Warna lama modul auth, kini menunjuk ke token bersama.
const authGreen = kGreen;
const authYellow = kRaised;
const authBackground = Colors.white;

const organizationTypes = {
  'waste_bank': 'Bank sampah',
  'environmental_community': 'Komunitas lingkungan',
  'community_garden': 'Kebun komunitas',
  'social_organization': 'Organisasi sosial',
  'campus': 'Kampus',
};

String? requiredText(String? value) =>
    value == null || value.trim().isEmpty ? 'Bagian ini wajib diisi' : null;

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (requiredText(phone) != null) return 'Masukkan nomor HP';
  if (phone.length > 20 ||
      !RegExp(r'^\+?[0-9\s-]{9,20}$').hasMatch(phone) ||
      !RegExp(r'[0-9]').hasMatch(phone)) {
    return 'Masukkan nomor HP yang valid';
  }
  return null;
}

String? validateNewPassword(String? value) =>
    (value?.runes.length ?? 0) < 8 ? 'Gunakan minimal 8 karakter' : null;

class AuthFormBody extends StatelessWidget {
  const AuthFormBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    ),
  );
}

class AuthFormError extends StatelessWidget {
  const AuthFormError(this.error, {super.key, required this.fields});

  final ApiException? error;
  final Set<String> fields;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    if (error == null) return const SizedBox.shrink();
    final otherErrors = {
      for (final entry in error.errors.entries)
        if (!fields.contains(entry.key)) ...entry.value,
    };
    if (error.errors.isNotEmpty && otherErrors.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          otherErrors.isEmpty ? error.message : otherErrors.join('\n'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.enabled,
    this.errorText,
    this.isNew = false,
    this.validator,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final String? errorText;
  final bool isNew;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    enabled: widget.enabled,
    obscureText: _hidden,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    textInputAction: widget.onSubmitted == null
        ? TextInputAction.next
        : TextInputAction.done,
    validator:
        widget.validator ??
        (value) =>
            value == null || value.isEmpty ? 'Masukkan kata sandi' : null,
    onFieldSubmitted: widget.onSubmitted,
    decoration: InputDecoration(
      labelText: widget.label,
      errorText: widget.errorText,
      suffixIcon: IconButton(
        tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
        icon: Icon(
          _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
        onPressed: () => setState(() => _hidden = !_hidden),
      ),
    ),
  );
}
