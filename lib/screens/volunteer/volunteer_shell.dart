import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import '../explore/explore_screen.dart';
import '../profile_screen.dart';
import 'history_screen.dart';
import 'registrations_screen.dart';

/// Volunteer navigation shell: a branded top bar plus bottom navigation with 4 modules.
class VolunteerShell extends StatefulWidget {
  const VolunteerShell({super.key});

  @override
  State<VolunteerShell> createState() => _VolunteerShellState();
}

class _VolunteerShellState extends State<VolunteerShell> {
  int _index = 0;

  static const _titles = ['Jelajah kegiatan', 'Pendaftaran saya', 'Riwayat dan dampak', 'Profil'];

  /// Switches to the Explore tab; used by empty states in the other tabs.
  void _goToExplore() => setState(() => _index = 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      // IndexedStack keeps each tab's filters and scroll position when switching.
      body: IndexedStack(index: _index, children: [
        const ExploreScreen(),
        RegistrationsScreen(active: _index == 1, onExploreTap: _goToExplore),
        HistoryScreen(active: _index == 2, onExploreTap: _goToExplore),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: AppNavBar(
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.travel_explore), label: 'Jelajah'),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment),
              label: 'Pendaftaran',
            ),
            NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
