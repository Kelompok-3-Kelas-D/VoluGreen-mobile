import 'package:flutter/material.dart';

import '../explore/explore_screen.dart';
import '../profile_screen.dart';
import 'history_screen.dart';
import 'registrations_screen.dart';
import 'volunteer_ui.dart';

/// Volunteer navigation shell: a branded top bar plus bottom navigation with 4 modules.
class VolunteerShell extends StatefulWidget {
  const VolunteerShell({super.key});

  @override
  State<VolunteerShell> createState() => _VolunteerShellState();
}

class _VolunteerShellState extends State<VolunteerShell> {
  int _index = 0;

  static const _titles = ['Jelajah kegiatan', 'Pendaftaran saya', 'Riwayat & dampak', 'Profil'];

  /// Switches to the Explore tab; used by empty states in the other tabs.
  void _goToExplore() => setState(() => _index = 0);

  @override
  Widget build(BuildContext context) {
    final volunteerTab = _index == 1 || _index == 2;
    return Scaffold(
      backgroundColor: VgColors.canvasBg,
      appBar: vgAppBar(
        title: Row(children: [
          const VgLogoMark(),
          const SizedBox(width: 10),
          Flexible(child: Text(_titles[_index], overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          if (volunteerTab)
            const Padding(padding: EdgeInsets.only(right: 16), child: VgRolePill('Relawan')),
        ],
      ),
      // IndexedStack keeps each tab's filters and scroll position when switching.
      body: IndexedStack(index: _index, children: [
        const ExploreScreen(),
        RegistrationsScreen(active: _index == 1, onExploreTap: _goToExplore),
        HistoryScreen(active: _index == 2, onExploreTap: _goToExplore),
        const ProfileScreen(),
      ]),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: VgColors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: VgColors.mintBorder,
          iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
                color: states.contains(WidgetState.selected) ? VgColors.forest : VgColors.muted,
              )),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? VgColors.forest : VgColors.muted,
            );
          }),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: VgColors.line))),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.travel_explore), label: 'Jelajah'),
              NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Pendaftaran'),
              NavigationDestination(
                  icon: Icon(Icons.emoji_events_outlined),
                  selectedIcon: Icon(Icons.emoji_events),
                  label: 'Riwayat'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
