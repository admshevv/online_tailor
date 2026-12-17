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

/// Signed out -> SignInPage.
/// Signed in but no user doc / bad role -> sign out & SignInPage.
/// Signed in with role admin -> AdminDashboardPage.
/// Signed in with role customer -> CustomerHomePage.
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

          // No users/{uid} document -> orphan session -> force sign out
          if (data == null) {
            Future.microtask(() => Store.signOut());
            return const SignInPage();
          }

          final role = (data['role'] ?? '').toString();
          if (role == 'admin') {
            return AdminDashboardPage(profile: data);
          }
          if (role == 'customer') {
            return CustomerHomePage(profile: data);
          }

          // Unknown or missing role -> sign out
          Future.microtask(() => Store.signOut());
          return const SignInPage();
        },
      );
    },
  );
}
