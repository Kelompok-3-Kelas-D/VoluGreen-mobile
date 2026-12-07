import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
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
  const apiOverride = String.fromEnvironment('API_BASE');
  const pwsBase = 'https://rayhan-fairuz51-volugreen.pws.cs.ui.ac.id';
  final defaultApiBase = kIsWeb && kDebugMode ? Uri.base.origin : pwsBase;
  final api = ApiClient(
    baseUrl: apiOverride.isEmpty ? defaultApiBase : apiOverride,
  );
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

class VoluGreenApp extends StatefulWidget {
  const VoluGreenApp({super.key});

  @override
  State<VoluGreenApp> createState() => _VoluGreenAppState();
}

class _VoluGreenAppState extends State<VoluGreenApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _wasLoggedIn = false;

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select<AuthProvider, bool>(
      (auth) => auth.loggedIn,
    );
    if (_wasLoggedIn && !loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !context.read<AuthProvider>().loggedIn) {
          _navigatorKey.currentState?.popUntil((route) => route.isFirst);
        }
      });
    }
    _wasLoggedIn = loggedIn;

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'VoluGreen',
      debugShowCheckedModeBanner: false,
      theme: _theme(),
      home: const _Gate(),
    );
  }
}

/// Tema terang: latar putih, kartu putih bergaris tipis, hijau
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
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'PlusJakartaSans');
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    canvasColor: Colors.white,
    hintColor: kInkMuted,
    dividerColor: kHairline,
    dividerTheme: const DividerThemeData(color: kHairline, thickness: 1, space: 1),
    // Card bawaan disamakan dengan AppCard agar layar lama ikut seragam.
    cardTheme: const CardThemeData(
      color: kCard,
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: kSurfaceLine),
      ),
    ),
    textTheme: base.textTheme
        .apply(bodyColor: kInk, displayColor: kInk)
        .copyWith(
          // Judul tegas dan rapat seperti aplikasi musik/sosial; teks kecil tetap longgar.
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -1,
            color: kInk,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -.6,
            color: kInk,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -.4,
            color: kInk,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: -.3, color: kInk),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -.1,
            color: kInk,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'PlusJakartaSans',
        color: kInk,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -.4,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: kControlFill,
      border: OutlineInputBorder(borderRadius: inputRadius, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: inputRadius, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: kGreen, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: inputRadius,
        borderSide: BorderSide(color: kBrick),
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
        backgroundColor: Colors.white,
        side: const BorderSide(color: kControlLine),
      ),
    ),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: control)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: control,
        backgroundColor: Colors.white,
        selectedBackgroundColor: const Color(0xFFE3EFE6),
        selectedForegroundColor: const Color(0xFF173D27),
        side: const BorderSide(color: kControlLine),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
      side: BorderSide(color: kControlLine),
      backgroundColor: Colors.white,
      selectedColor: Color(0xFFE3EFE6),
      labelStyle: TextStyle(color: kInkSecondary, fontSize: 13),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: kInk, textColor: Colors.white),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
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
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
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
    final error = auth.restoreError;
    if (error != null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ErrorState(message: error, onRetry: auth.restore),
                TextButton(
                  onPressed: auth.discardRestoredSession,
                  child: const Text('Kembali ke layar masuk'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final user = auth.user;
    if (user == null) return const LoginScreen();
    if (user.isAdmin) return const AdminShell();
    if (user.isOrganizer) return const OrganizerShell();
    return const VolunteerShell();
  }
}
