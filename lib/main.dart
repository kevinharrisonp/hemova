import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'admin/admin_shell.dart';
import 'admin/admin_state.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  final appState = AppState();
  final adminState = AdminState();
  adminState.setAppState(appState);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState..init()),
        ChangeNotifierProvider.value(value: adminState..init()),
      ],
      child: const HemovaApp(),
    ),
  );
}

class HemovaApp extends StatelessWidget {
  const HemovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final admin = context.watch<AdminState>();
    return MaterialApp(
      title: 'HEMOVA',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: !s.ready || !admin.ready
          ? const _Splash()
          : s.isAdmin
              ? const AdminShell()
              : (s.user == null ? const LoginScreen() : const MainShell()),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/logo.png', width: 96),
            const SizedBox(height: 16),
            const CircularProgressIndicator(color: HC.primary),
          ]),
        ),
      );
}
