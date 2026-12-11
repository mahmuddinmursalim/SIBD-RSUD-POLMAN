import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'core/auth_service.dart';
import 'core/theme.dart';
import 'pages/app_shell.dart';
import 'pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  runApp(const SibdApp());
}

class SibdApp extends StatelessWidget {
  const SibdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIBD RSUD-POLMAN',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      scrollBehavior: const _AppScrollBehavior(),
      home: const AuthGate(),
    );
  }
}

/// Memungkinkan scroll dengan drag mouse di versi web/desktop.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final auth = AuthService.instance;
        if (!auth.isReady) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          child: auth.isAuthenticated
              ? const AppShell(key: ValueKey('app-shell'))
              : const LoginPage(key: ValueKey('login-page')),
        );
      },
    );
  }
}
