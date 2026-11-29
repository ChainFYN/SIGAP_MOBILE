import 'package:flutter/material.dart';
import 'package:sigap_app/features/auth/login/login_page.dart';
import 'package:sigap_app/features/warga/home/home_page.dart';
import 'package:sigap_app/screens/pupr_dashboard_page.dart';
import 'package:sigap_app/services/auth_service.dart';

void main() {
  runApp(const SigapApp());
}

class SigapApp extends StatefulWidget {
  const SigapApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<SigapApp> createState() => _SigapAppState();
}

class _SigapAppState extends State<SigapApp> {
  @override
  void initState() {
    super.initState();
    AuthService.onUnauthorized = _handleUnauthorized;
  }

  @override
  void dispose() {
    if (AuthService.onUnauthorized == _handleUnauthorized) {
      AuthService.onUnauthorized = null;
    }
    super.dispose();
  }

  void _handleUnauthorized() {
    final nav = SigapApp.navigatorKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
    final ctx = SigapApp.navigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(
          content: Text('Sesi login berakhir, silakan masuk kembali.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: SigapApp.navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'SIGAP',
      theme: ThemeData(
        fontFamily: 'Arial',
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E88E5),
          primary: const Color(0xFF1E88E5),
        ),
        useMaterial3: true,
      ),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final Future<Map<String, dynamic>?> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = AuthService.getSavedSessionProfile();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Color(0xFFF5F7FA),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = snapshot.data;
        if (profile == null) {
          return const LoginPage();
        }
        return AuthService.isMandorRole(profile)
            ? const PuprDashboardPage()
            : const HomePage();
      },
    );
  }
}
