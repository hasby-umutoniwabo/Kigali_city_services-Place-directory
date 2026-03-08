import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart' as ap;
import '../utils/theme.dart';
import 'auth/login_screen.dart';
import 'auth/verify_email_screen.dart';
import 'home_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final status = context.watch<ap.AuthProvider>().status;

    switch (status) {
      case ap.AuthStatus.unknown:
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: kGold),
          ),
        );
      case ap.AuthStatus.authenticated:
        return const HomeShell();
      case ap.AuthStatus.emailUnverified:
        return const VerifyEmailScreen();
      case ap.AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}