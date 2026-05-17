import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/auth/auth_service.dart';
import '../navigation/app_shell.dart';
import '../profile_setup/creator_profile_setup_screen.dart';
import '../profile_setup/provider_profile_setup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final AuthService authService = AuthService();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),

              const SizedBox(height: 20),

              const Text(
                'Login to CreoKonnect',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 25),

              _socialButton('Continue with Apple', () async {
                try {
                  await authService.signInWithApple();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                    ),
                  );
                }
              }),
              const SizedBox(height: 12),
              _googleButton(() async {
                try {
                  await authService.signInWithGoogle();
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                    ),
                  );
                }
              }),

              const SizedBox(height: 20),
              const Center(
                child: Text('or', style: TextStyle(color: Colors.white70)),
              ),
              const SizedBox(height: 20),

              _field(emailController, 'Email'),
              const SizedBox(height: 12),
              _field(passwordController, 'Password', obscure: true),

              const SizedBox(height: 25),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () async {
                  final email = emailController.text.trim();
                  final password = passwordController.text.trim();

                  if (email.isEmpty || password.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter both email and password.'),
                      ),
                    );
                    return;
                  }

                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  try {
                    // 🔐 Step 1 — Authenticate user
                    await authService.signIn(email, password);

                    final user = authService.currentUser;
                    if (user == null) {
                      throw Exception('User session not found');
                    }

                    // 🧠 Step 2 — Fetch role safely
                    final response = await Supabase.instance.client
                        .from('users')
                        .select('role')
                        .eq('id', user.id)
                        .maybeSingle(); // ⭐ SAFE VERSION

                    if (response == null) {
                      throw Exception(
                        'Profile not found. Please contact support.',
                      );
                    }

                    final role = response['role'];

                    // 🚀 Step 3 — Check Profile & Navigate
                    final profileResponse = await Supabase.instance.client
                        .from('profiles')
                        .select()
                        .eq('id', user.id)
                        .maybeSingle();

                    if (!mounted) return;

                    if (profileResponse == null) {
                      // Profile missing -> Go to Setup
                      if (role == 'creator') {
                        nav.pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const CreatorProfileSetupScreen(),
                          ),
                        );
                      } else {
                        nav.pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const ProviderProfileSetupScreen(),
                          ),
                        );
                      }
                    } else {
                      // Profile exists -> Go to AppShell
                      nav.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => AppShell(initialRole: role),
                        ),
                        (route) => false,
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            e.toString().replaceAll('Exception: ', ''),
                          ),
                        ),
                      );
                    }
                  }
                },

                child: const Text(
                  'Continue',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Don't have an account? Sign Up",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {bool obscure = false}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _socialButton(String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Container(
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white30),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    ),
  );

  Widget _googleButton(VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Center(
        child: Text(
          'Continue with Google',
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    ),
  );
}
