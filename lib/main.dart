import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/auth_provider.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/organizer/organizer_shell.dart';
import 'screens/splash_screen.dart';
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
      theme: buildAppTheme(),
      home: const _Gate(),
    );
  }
}

/// Tema terang bergaya iOS: latar abu-hijau berkelompok, kartu putih,
/// tombol kapsul hijau hutan, dan judul tebal Plus Jakarta Sans.
ThemeData buildAppTheme() {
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
  const control = StadiumBorder();
  const buttonPadding = EdgeInsets.symmetric(horizontal: 24);
  const buttonText = TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 15, fontWeight: FontWeight.w700);
  const inputRadius = BorderRadius.all(Radius.circular(16));
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'PlusJakartaSans');
  return base.copyWith(
    scaffoldBackgroundColor: kPage,
    canvasColor: kPage,
    hintColor: kInkMuted,
    dividerColor: kHairline,
    dividerTheme: const DividerThemeData(color: kHairline, thickness: 1, space: 1),
    // Card bawaan disamakan dengan AppCard agar layar lama ikut seragam.
    cardTheme: const CardThemeData(
      color: kCard,
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(22)),
        side: BorderSide(color: kSurfaceLine, width: .5),
      ),
    ),
    textTheme: base.textTheme
        .apply(bodyColor: kInk, displayColor: kInk)
        .copyWith(
          // Judul tegas dan rapat seperti aplikasi musik/sosial; teks kecil tetap longgar.
          displaySmall: base.textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.4,
            color: kInk,
          ),
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -.8,
            color: kInk,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -.6,
            color: kInk,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.5, color: kInk),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -.1,
            color: kInk,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kPage,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'PlusJakartaSans',
        color: kInk,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -.5,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: inputRadius, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: inputRadius, borderSide: BorderSide(color: kControlLine)),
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
      style: FilledButton.styleFrom(
        shape: control,
        padding: buttonPadding,
        minimumSize: const Size(0, 52),
        backgroundColor: kForest,
        foregroundColor: Colors.white,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: control,
        padding: buttonPadding,
        minimumSize: const Size(0, 52),
        textStyle: buttonText,
        foregroundColor: kInk,
        backgroundColor: Colors.white,
        side: const BorderSide(color: kControlLine),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: control,
        foregroundColor: kGreen,
        textStyle: buttonText.copyWith(fontSize: 14),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: control,
        backgroundColor: Colors.white,
        selectedBackgroundColor: kForest,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: kControlLine),
      ),
    ),
    // Chip seperti filter di referensi: putih tanpa garis, terpilih jadi
    // kapsul hijau hutan berteks putih.
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide.none,
      backgroundColor: Colors.white,
      selectedColor: kForest,
      checkmarkColor: Colors.white,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      iconTheme: const IconThemeData(color: kInkSecondary, size: 18),
      labelStyle: TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.white : kInkSecondary,
        ),
      ),
    ),
    badgeTheme: const BadgeThemeData(backgroundColor: kInk, textColor: Colors.white),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 0,
      indicatorColor: Color(0x1F2E7D4F),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kForest,
      foregroundColor: Colors.white,
      elevation: 4,
      extendedTextStyle: TextStyle(fontFamily: 'PlusJakartaSans', fontWeight: FontWeight.w700),
      shape: StadiumBorder(),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kForest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
  );
}

/// Memilih layar awal berdasarkan sesi dan peran pengguna. Layar pembuka
/// tampil setiap aplikasi dibuka sampai animasinya selesai dan sesi pulih.
class _Gate extends StatefulWidget {
  const _Gate();

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool _introDone = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final showSplash = !_introDone || !auth.ready;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: kEase,
      child: showSplash
          ? SplashScreen(key: const ValueKey('splash'), onFinished: () => setState(() => _introDone = true))
          : KeyedSubtree(key: const ValueKey('app'), child: _home(auth)),
    );
  }

  Widget _home(AuthProvider auth) {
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
