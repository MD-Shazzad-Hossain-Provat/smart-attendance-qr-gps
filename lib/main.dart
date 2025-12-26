// lib/main.dart
import 'package:flutter/material.dart';

// Import your screens here. Ensure these files exist under lib/screens/
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/student_home.dart';
import 'screens/teacher_home.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/attendance_detail.dart';
import 'screens/attendance_overview.dart';
import 'screens/scan_screen.dart';
import 'screens/generate_qr_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartAttendanceApp());
}

/// App-level theme controller so SettingsScreen can toggle theme easily.
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.system);

class SmartAttendanceApp extends StatelessWidget {
  const SmartAttendanceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Smart Attendance',
          themeMode: mode,
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.indigo,
            scaffoldBackgroundColor: Colors.grey[50],
            appBarTheme: const AppBarTheme(elevation: 0.6, centerTitle: true),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.indigo,
            scaffoldBackgroundColor: Colors.black,
            appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
          ),

          // Use a small bootstrapper to choose initial route
          home: const _Bootstrapper(),

          // Named routes (use string keys so screens don't need static routeName)
          routes: {
            '/login': (context) => const LoginScreen(),
            '/home': (context) => const HomeScreen(),
            '/student_home': (context) => const StudentHomeScreen(),
            // use actual class name TeacherHome (not TeacherHomeScreen)
            '/teacher_home': (context) => const TeacherHome(),
            '/profile': (context) => const ProfileScreen(),
            '/settings': (context) => const SettingsScreen(),
            '/attendance_overview': (context) => const AttendanceOverviewScreen(),
            '/scan': (context) => const ScanScreen(),
            // both aliases so code that used '/generate' or '/generate_qr' both work
            '/generate_qr': (context) => const GenerateQRScreen(),
            '/generate': (context) => const GenerateQRScreen(),
            // Note: attendance_detail handled below via onGenerateRoute to accept arguments optionally
          },

          // Use onGenerateRoute for screens where you might pass arguments
          onGenerateRoute: (settings) {
            if (settings.name == '/attendance_detail') {
              return MaterialPageRoute(
                builder: (c) => const AttendanceDetailScreen(),
                settings: settings,
              );
            }

            // fallback
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Page not found')),
              ),
              settings: settings,
            );
          },

          locale: const Locale('en'),
        );
      },
    );
  }
}

/// Small bootstrapping widget — replace with your auth/token logic.
class _Bootstrapper extends StatefulWidget {
  const _Bootstrapper({Key? key}) : super(key: key);

  @override
  State<_Bootstrapper> createState() => _BootstrapperState();
}

class _BootstrapperState extends State<_Bootstrapper> {
  bool _loading = true;
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    // Simulate startup work (replace with SharedPreferences/auth check)
    await Future.delayed(const Duration(milliseconds: 600));
    // TODO: set _isLoggedIn from your auth token / storage
    if (!mounted) return;
    setState(() => _loading = false);

    await Future.delayed(const Duration(milliseconds: 150));
    if (!mounted) return;
    if (_isLoggedIn) {
      Navigator.of(context).pushReplacementNamed('/student_home');
    } else {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _loading
            ? Column(mainAxisSize: MainAxisSize.min, children: const [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Starting Smart Attendance...'),
        ])
            : const SizedBox.shrink(),
      ),
    );
  }
}
