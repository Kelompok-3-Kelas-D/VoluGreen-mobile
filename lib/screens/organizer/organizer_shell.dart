import 'package:flutter/material.dart';

import '../profile_screen.dart';
import 'activity_form_screen.dart';
import 'organizer_activities_screen.dart';
import 'organizer_models.dart';
import 'organizer_service.dart';
import 'organizer_summary_page.dart';

/// Kerangka navigasi penyelenggara: Ringkasan, Kegiatan, Profil.
/// Tab Kegiatan memakai badge jumlah hal yang perlu ditindak (`GET organizer/summary/`).
class OrganizerShell extends StatefulWidget {
  const OrganizerShell({super.key});

  @override
  State<OrganizerShell> createState() => _OrganizerShellState();
}

class _OrganizerShellState extends State<OrganizerShell> {
  late final _service = OrganizerService.of(context);
  final _activitiesKey = GlobalKey<OrganizerActivitiesScreenState>();
  int _index = OrganizerPage.summary;
  OrganizerSummary? _summary;

  static const _titles = ['Dashboard penyelenggara', 'Kegiatan saya', 'Profil'];

  @override
  void initState() {
    super.initState();
    _refreshSummary();
  }

  /// Badge bersifat pelengkap: galat jaringan di sini diabaikan karena
  /// setiap halaman sudah menampilkan galatnya sendiri.
  Future<void> _refreshSummary() async {
    try {
      final s = await _service.summary();
      if (mounted) setState(() => _summary = s);
    } catch (_) {}
  }

  void _open(int page) {
    setState(() => _index = page);
    _refreshSummary();
  }

  Future<void> _submitActivity() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ActivityFormScreen()),
    );
    await _activitiesKey.currentState?.reload();
    _refreshSummary();
  }

  @override
  Widget build(BuildContext context) {
    final todo = _summary?.totalTindakan ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: [
          OrganizerSummaryPage(
            active: _index == OrganizerPage.summary,
            onOpen: _open,
            onChanged: _refreshSummary,
          ),
          OrganizerActivitiesScreen(
            key: _activitiesKey,
            active: _index == OrganizerPage.activities,
            onChanged: _refreshSummary,
          ),
          const ProfileScreen(),
        ],
      ),
      floatingActionButton: _index == OrganizerPage.activities
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Ajukan kegiatan'),
              onPressed: _submitActivity,
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _open,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Ringkasan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: todo > 0,
              label: Text('$todo'),
              child: const Icon(Icons.event_note_outlined),
            ),
            label: 'Kegiatan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
