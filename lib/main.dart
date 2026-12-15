import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'admin_dashboard_page.dart';
import 'customer_home_page.dart';
import 'firebase_options.dart';
import 'sign_in_page.dart';
import 'store.dart';
import 'theme.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TailorApp());
}

class TailorApp extends StatelessWidget {
  const TailorApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
    valueListenable: themeNotifier,
    builder: (context, mode, _) => MaterialApp(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark: false),
      darkTheme: buildTheme(dark: true),
      themeMode: mode,
      home: const AuthGate(),
    ),
  );
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Signed out -> SignInPage. Signed in -> admin or customer by `role`.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, auth) {
      if (auth.connectionState == ConnectionState.waiting) {
        return const _Splash();
      }
      final user = auth.data;
      if (user == null) return const SignInPage();

      return StreamBuilder<Map<String, dynamic>?>(
        stream: Store.profile(user.uid),
        builder: (context, p) {
          if (p.connectionState == ConnectionState.waiting) {
            return const _Splash();
          }
          final data = p.data;
          if (data?['role'] == 'admin') {
            return AdminDashboardPage(profile: data);
          }
          return CustomerHomePage(profile: data);
        },
      );
    },
  );
}
