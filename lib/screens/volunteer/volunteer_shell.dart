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

  static const _titles = ['Jelajah', 'Pendaftaran', 'Dampakku', 'Profil'];

  /// Switches to the Explore tab; used by empty states in the other tabs.
  void _goToExplore() => setState(() => _index = 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: largeTitleBar(_titles[_index]),
      // IndexedStack keeps each tab's filters and scroll position when switching.
      body: IndexedStack(index: _index, children: [
        const ExploreScreen(),
        RegistrationsScreen(active: _index == 1, onExploreTap: _goToExplore),
        HistoryScreen(active: _index == 2, onExploreTap: _goToExplore),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: GlassTabBar(
        index: _index,
        onSelect: (i) => setState(() => _index = i),
        tabs: const [
          GlassTab(icon: Icons.explore_outlined, selectedIcon: Icons.explore, label: 'Jelajah'),
          GlassTab(icon: Icons.assignment_outlined, selectedIcon: Icons.assignment, label: 'Pendaftaran'),
          GlassTab(icon: Icons.eco_outlined, selectedIcon: Icons.eco, label: 'Dampak'),
          GlassTab(icon: Icons.person_outline, selectedIcon: Icons.person, label: 'Profil'),
        ],
      ),
    );
  }
}
