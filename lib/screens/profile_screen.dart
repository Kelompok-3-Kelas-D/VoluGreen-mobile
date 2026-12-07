import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/api_client.dart';
import '../core/auth_provider.dart';
import '../core/models.dart';
import '../widgets/common.dart';
import 'admin/report_form_screen.dart';
import 'auth/auth_form.dart';
import 'explore/bookmarks_screen.dart';
import 'privacy_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      if (await confirm(context, 'Keluar dari akun ini?') && mounted) {
        await context.read<AuthProvider>().logout();
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  void _open(Widget screen) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    if (user == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final name = user.name.trim().isEmpty ? user.username : user.name;
    final role = switch (user.role) {
      'admin' => 'Admin',
      'organizer' => 'Penyelenggara',
      _ => 'Relawan',
    };
    final organizationStatus = user.organizationStatus;
    final organizationType = organizationTypes[user.organizationType];

    return RefreshIndicator(
      onRefresh: () => guarded(context, auth.refreshProfile),
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ForestHero(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: kSun,
                  foregroundColor: kSunInk,
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: theme.textTheme.headlineSmall?.copyWith(color: kSunInk, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email.isEmpty ? user.username : user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kOnForestMuted, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: kGlassOnForest,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              role,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: kSun),
                            ),
                          ),
                          if (user.isOrganizer && organizationStatus != null)
                            StatusChip(organizationStatus, switch (organizationStatus) {
                              'pending' => 'Menunggu verifikasi',
                              'verified' => 'Terverifikasi',
                              'rejected' => 'Ditolak',
                              _ => organizationStatus,
                            }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!user.isAdmin)
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const GlassIcon(Icons.phone_outlined, color: Color(0xFF2F9E6E), size: 32),
                    title: const Text('Nomor HP'),
                    subtitle: Text(
                      user.phone.isEmpty ? 'Belum diisi' : user.phone,
                    ),
                  ),
                  ListTile(
                    leading: const GlassIcon(Icons.place_outlined, color: Color(0xFFE0793C), size: 32),
                    title: const Text('Kota'),
                    subtitle: Text(
                      user.city.isEmpty ? 'Belum diisi' : user.city,
                    ),
                  ),
                  if (user.isOrganizer && organizationType != null)
                    ListTile(
                      leading: const GlassIcon(Icons.groups_outlined, color: Color(0xFF3C7BD9), size: 32),
                      title: const Text('Jenis organisasi'),
                      subtitle: Text(organizationType),
                    ),
                  if (user.isOrganizer &&
                      user.organizationDescription.isNotEmpty)
                    ListTile(
                      leading: const GlassIcon(Icons.description_outlined, color: Color(0xFF7A6AD8), size: 32),
                      title: const Text('Tentang organisasi'),
                      subtitle: Text(user.organizationDescription),
                    ),
                  ListTile(
                    leading: const GlassIcon(Icons.edit_outlined, color: Color(0xFF17694A), size: 32),
                    title: const Text('Ubah profil'),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: !_loggingOut,
                    onTap: () => _open(EditProfileScreen(user: user)),
                  ),
                ],
              ),
            ),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const GlassIcon(Icons.lock_outline, color: Color(0xFF5B6B63), size: 32),
                  title: const Text('Ganti kata sandi'),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_loggingOut,
                  onTap: () => _open(const ChangePasswordScreen()),
                ),
                if (user.isVolunteer)
                  ListTile(
                    leading: const GlassIcon(Icons.bookmark_outline, color: Color(0xFFD9A21E), size: 32),
                    title: const Text('Arsip kegiatan'),
                    trailing: const Icon(Icons.chevron_right),
                    enabled: !_loggingOut,
                    onTap: () => _open(const BookmarksScreen()),
                  ),
                ListTile(
                  leading: const GlassIcon(Icons.flag_outlined, color: Color(0xFFD9483B), size: 32),
                  title: const Text('Laporkan masalah'),
                  trailing: const Icon(Icons.chevron_right),
                  enabled: !_loggingOut,
                  onTap: () => _open(const ReportFormScreen()),
                ),
                ListTile(
                  leading: const GlassIcon(Icons.shield_outlined, color: Color(0xFF0F3D2C), size: 32),
                  title: const Text('Kebijakan privasi'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(const PrivacyScreen()),
                ),
                ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  iconColor: theme.colorScheme.error,
                  textColor: theme.colorScheme.error,
                  title: Text(_loggingOut ? 'Sedang keluar…' : 'Keluar'),
                  onTap: _loggingOut ? null : _logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.user});
  final AppUser user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _city = TextEditingController(text: widget.user.city);
  late final _description = TextEditingController(
    text: widget.user.organizationDescription,
  );
  late String? _organizationType =
      organizationTypes.containsKey(widget.user.organizationType)
      ? widget.user.organizationType
      : null;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().updateProfile({
        'name': _name.text.trim(),
        'phone_number': _phone.text.trim(),
        'city': _city.text.trim(),
        if (widget.user.isOrganizer) ...{
          'organization_type': _organizationType,
          'organization_description': _description.text.trim(),
        },
      });
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      showSnack(context, 'Perubahan profil tersimpan');
      Navigator.pop(context);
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
    FormFieldValidator<String>? validator,
    TextInputType? keyboardType,
    required int maxLength,
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      validator: validator,
      maxLength: maxLength,
      maxLines: lines,
      keyboardType: keyboardType,
      textInputAction: lines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      decoration: InputDecoration(
        labelText: label,
        errorText: fieldError(_error, field),
        counterText: '',
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final organizer = widget.user.isOrganizer;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: const Text('Ubah profil')),
        body: Form(
          key: _form,
          child: AuthFormBody(
            children: [
              _field(
                _name,
                organizer ? 'Nama organisasi' : 'Nama lengkap',
                'name',
                maxLength: 150,
                validator: requiredText,
              ),
              _field(
                _phone,
                'Nomor HP',
                'phone_number',
                maxLength: 20,
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              _field(_city, 'Kota (opsional)', 'city', maxLength: 100),
              if (organizer) ...[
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
                  maxLength: 2000,
                  lines: 3,
                ),
                const Text(
                  'Perubahan data organisasi perlu diverifikasi ulang oleh admin',
                ),
                const SizedBox(height: 12),
              ],
              AuthFormError(
                _error,
                fields: {
                  'name',
                  'phone_number',
                  'city',
                  if (organizer) ...{
                    'organization_type',
                    'organization_description',
                  },
                },
              ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Menyimpan…' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().changePassword(
        _old.text,
        _new.text,
        _confirmation.text,
      );
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      showSnack(context, 'Kata sandi diperbarui');
      Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Ganti kata sandi')),
      body: AutofillGroup(
        child: Form(
          key: _form,
          child: AuthFormBody(
            children: [
              AuthPasswordField(
                controller: _old,
                label: 'Kata sandi lama',
                enabled: !_busy,
                errorText: fieldError(_error, 'old_password'),
              ),
              const SizedBox(height: 12),
              AuthPasswordField(
                controller: _new,
                label: 'Kata sandi baru',
                enabled: !_busy,
                isNew: true,
                validator: validateNewPassword,
                errorText: fieldError(_error, 'new_password1'),
              ),
              const SizedBox(height: 12),
              AuthPasswordField(
                controller: _confirmation,
                label: 'Ulangi kata sandi baru',
                enabled: !_busy,
                isNew: true,
                validator: (value) => value != _new.text
                    ? 'Konfirmasi kata sandi belum cocok'
                    : requiredText(value),
                errorText: fieldError(_error, 'new_password2'),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              AuthFormError(
                _error,
                fields: const {
                  'old_password',
                  'new_password1',
                  'new_password2',
                },
              ),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Menyimpan…' : 'Simpan'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
