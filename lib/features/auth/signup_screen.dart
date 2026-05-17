import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/auth/auth_service.dart';
import '../../core/providers/role_provider.dart';
import '../profile_setup/creator_profile_setup_screen.dart';
import '../profile_setup/provider_profile_setup_screen.dart';
import '../auth/login_screen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final authService = AuthService();

  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(roleProvider);
    final isCreator = role == 'creator';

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

              const SizedBox(height: 10),

              Text(
                isCreator
                    ? 'Sign up to hire talent'
                    : 'Sign up to find work you love',
                style: const TextStyle(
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

              Row(
                children: [
                  Expanded(child: _field(firstName, 'First name')),
                  const SizedBox(width: 10),
                  Expanded(child: _field(lastName, 'Last name')),
                ],
              ),

              const SizedBox(height: 12),
              _field(email, 'Email'),

              const SizedBox(height: 12),
              _field(password, 'Password', obscure: true),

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
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  if (role == null) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please select a role before signing up.',
                        ),
                      ),
                    );
                    return;
                  }

                  final fName = firstName.text.trim();
                  final lName = lastName.text.trim();
                  final emailText = email.text.trim();
                  final passwordText = password.text.trim();

                  if (fName.isEmpty ||
                      lName.isEmpty ||
                      emailText.isEmpty ||
                      passwordText.isEmpty) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Please fill out all fields.'),
                      ),
                    );
                    return;
                  }

                  if (passwordText.length < 6) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Password must be at least 6 characters.',
                        ),
                      ),
                    );
                    return;
                  }

                  try {
                    await authService.signUp(
                      email: emailText,
                      password: passwordText,
                      role: role,
                    );

                    if (!mounted) return;

                    if (isCreator) {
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
                  'Create my account',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: const Text(
                    'Already have an account? Log In',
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
