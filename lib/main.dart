import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/auth_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/organizer/organizer_shell.dart';
import 'screens/volunteer/volunteer_shell.dart';
import 'widgets/common.dart';

void main() {
  final api = ApiClient();
  runApp(MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: api),
      ChangeNotifierProvider(create: (_) => AuthProvider(api)..restore()),
    ],
    child: const VoluGreenApp(),
  ));
}

class VoluGreenApp extends StatelessWidget {
  const VoluGreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoluGreen',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: const _Gate(),
    );
  }
}

/// Tema terang: permukaan netral dari ramp lumut, hijau merek hanya untuk aksi
/// utama, seleksi, dan status selesai.
ThemeData _theme() {
  final scheme = ColorScheme.fromSeed(seedColor: kGreen).copyWith(
    primary: kGreen,
    onPrimary: Colors.white,
    secondaryContainer: const Color(0xFFDCEBE1),
    onSecondaryContainer: const Color(0xFF173D27),
    error: kBrick,
    surface: kCard,
    onSurface: kInk,
    onSurfaceVariant: kInkSecondary,
    surfaceContainerLowest: kCard,
    surfaceContainerLow: kCard,
    surfaceContainer: kPage,
    surfaceContainerHigh: kRaised,
    surfaceContainerHighest: kRaised,
    outline: kInkMuted,
    outlineVariant: kHairline,
    surfaceTint: Colors.transparent,
  );
  const control = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10)));
  const buttonPadding = EdgeInsets.symmetric(horizontal: 16);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: kPage,
    hintColor: kInkMuted,
    dividerColor: kHairline,
    dividerTheme: const DividerThemeData(color: kHairline, thickness: 1, space: 1),
    textTheme: base.textTheme.apply(bodyColor: kInk, displayColor: kInk),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPage,
      foregroundColor: kInk,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: kInk, fontSize: 20, fontWeight: FontWeight.w500),
    ),
    cardTheme: const CardThemeData(
      elevation: 0,
      color: kCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: kHairline),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Color(0x2918201B)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: kGreen, width: 1.5),
      ),
      hintStyle: TextStyle(color: kInkMuted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: control, padding: buttonPadding, minimumSize: const Size(0, 44)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: control,
        padding: buttonPadding,
        foregroundColor: kInk,
        side: const BorderSide(color: Color(0x2918201B)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: control)),
    segmentedButtonTheme: SegmentedButtonThemeData(style: SegmentedButton.styleFrom(shape: control)),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      side: BorderSide(color: kHairline),
      backgroundColor: kCard,
      labelStyle: TextStyle(color: kInkSecondary, fontSize: 13),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: kInk, textColor: Colors.white),
    navigationDrawerTheme: const NavigationDrawerThemeData(
      backgroundColor: kCard,
      indicatorColor: kRaised,
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: kCard,
      indicatorColor: Color(0xFFDCEBE1),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: kCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
    ),
  );
}

/// Memilih layar awal berdasarkan sesi dan peran pengguna.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = auth.user;
    if (user == null) return const LoginScreen();
    if (user.isAdmin) return const AdminShell();
    if (user.isOrganizer) return const OrganizerShell();
    return const VolunteerShell();
  }
}
