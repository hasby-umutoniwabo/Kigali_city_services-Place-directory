import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart' as ap;
import '../../utils/theme.dart';
import 'login_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      await context.read<ap.AuthProvider>().refreshUser();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _signOutAndGoToLogin() async {
    _timer?.cancel();
    final auth = context.read<ap.AuthProvider>();
    await auth.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<ap.AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: kGold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.mark_email_unread_outlined,
                    color: kGold, size: 40),
              ),
              const SizedBox(height: 24),
              const Text('Check Your Email',
                  style: TextStyle(
                      color: kTextLight,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(
                'We sent a verification link to\n${auth.firebaseUser?.email ?? ""}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kTextMuted, height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '1. Click the link in your email\n2. Come back here and tap the button below',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextMuted, fontSize: 13),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _signOutAndGoToLogin,
                  child: const Text("I've Verified — Sign In"),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () async {
                  await auth.resendVerification();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Verification email resent')),
                    );
                  }
                },
                child: const Text('Resend Email',
                    style: TextStyle(color: kGold)),
              ),
              TextButton(
                onPressed: _signOutAndGoToLogin,
                child: const Text('Sign Out',
                    style: TextStyle(color: kTextMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}