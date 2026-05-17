import 'package:flutter/material.dart';
import '../../core/services/user_service.dart';
import '../navigation/app_shell.dart';
import '../role/role_selection_screen.dart';

class CreatorProfileSetupScreen extends StatefulWidget {
  const CreatorProfileSetupScreen({super.key});

  @override
  State<CreatorProfileSetupScreen> createState() =>
      _CreatorProfileSetupScreenState();
}

class _CreatorProfileSetupScreenState extends State<CreatorProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
        title: const Text('Complete Your Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            try {
              await UserService().signOut();
            } catch (e) {
              debugPrint('Error signing out: $e');
            }
            if (!context.mounted) return;
            Navigator.of(context).pushAndRemoveUntil(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const RoleSelectionScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      const begin = Offset(-1.0, 0.0); // Enter from left
                      const end = Offset.zero;
                      const curve = Curves.ease;
                      var tween = Tween(
                        begin: begin,
                        end: end,
                      ).chain(CurveTween(curve: curve));
                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
              ),
              (route) => false,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Creator Profile',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This helps agencies understand your content and needs.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),

            // Creator / Brand name
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Creator / Brand Name',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Bio
            TextField(
              controller: _bioController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Short Bio',
                labelStyle: const TextStyle(color: Colors.white54),
                hintText: 'Tell agencies about your content',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () async {
                  if (_loading) return;

                  final name = _nameController.text.trim();
                  final bio = _bioController.text.trim();
                  final messenger = ScaffoldMessenger.of(context);

                  if (name.isEmpty || bio.isEmpty) {
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Please enter your name and summary.'),
                      ),
                    );
                    return;
                  }

                  setState(() {
                    _loading = true;
                  });

                  final nav = Navigator.of(context);

                  try {
                    await UserService().updateProfile(
                      name: _nameController.text.trim(),
                      bio: _bioController.text.trim(),
                      role: 'creator',
                    );

                    if (mounted) {
                      nav.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) =>
                              const AppShell(initialRole: 'creator'),
                        ),
                        (route) => false,
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      setState(() {
                        _loading = false;
                      });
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
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save & Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
