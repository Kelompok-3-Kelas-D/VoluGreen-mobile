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
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (_) => AuthProvider(api)..restore()),
      ],
      child: const VoluGreenApp(),
    ),
  );
}

class VoluGreenApp extends StatelessWidget {
  const VoluGreenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoluGreen',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      // Satu grup blur untuk semua kaca agar ringan; lanskap di bawah layar awal.
      builder: (context, child) => BackdropGroup(
        child: Stack(fit: StackFit.expand, children: [const GlassBackdrop(), ?child]),
      ),
      home: const _Gate(),
    );
  }
}

/// Tema kaca: lanskap pagi di belakang, permukaan putih buram di depan, hijau
/// merek hanya untuk aksi utama, seleksi, dan status selesai.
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
  const control = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12)));
  const buttonPadding = EdgeInsets.symmetric(horizontal: 20);
  const inputRadius = BorderRadius.all(Radius.circular(12));
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: kGlassFillStrong,
    hintColor: kInkMuted,
    dividerColor: kHairline,
    dividerTheme: const DividerThemeData(color: kHairline, thickness: 1, space: 1),
    textTheme: base.textTheme.apply(bodyColor: kInk, displayColor: kInk),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: GlassPageTransitionsBuilder(),
        TargetPlatform.iOS: GlassPageTransitionsBuilder(),
        TargetPlatform.windows: GlassPageTransitionsBuilder(),
        TargetPlatform.macOS: GlassPageTransitionsBuilder(),
        TargetPlatform.linux: GlassPageTransitionsBuilder(),
        TargetPlatform.fuchsia: GlassPageTransitionsBuilder(),
      },
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: kInk, fontSize: 22, fontWeight: FontWeight.w500),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xB3FFFFFF),
      border: OutlineInputBorder(borderRadius: inputRadius),
      enabledBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: kGlassEdge),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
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
        minimumSize: const Size(0, 44),
        foregroundColor: kInk,
        backgroundColor: const Color(0x8CFFFFFF),
        side: const BorderSide(color: kGlassEdge),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: control)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: control,
        backgroundColor: const Color(0x8CFFFFFF),
        selectedBackgroundColor: Colors.white,
        side: const BorderSide(color: kGlassEdge),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      side: BorderSide(color: kGlassEdge),
      backgroundColor: Color(0x8CFFFFFF),
      selectedColor: Colors.white,
      labelStyle: TextStyle(color: kInkSecondary, fontSize: 13),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: kInk, textColor: Colors.white),
    navigationDrawerTheme: const NavigationDrawerThemeData(
      backgroundColor: Color(0xCCFFFFFF),
      indicatorColor: Color(0x1A2E7D4F),
      indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Color(0x1F2E7D4F),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kGreen,
      foregroundColor: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Color(0xF2FFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
        side: BorderSide(color: kGlassEdge),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xF2FFFFFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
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
