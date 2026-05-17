import 'package:flutter/material.dart';
import '../../core/services/user_service.dart';
import '../navigation/app_shell.dart';
import '../role/role_selection_screen.dart';

class ProviderProfileSetupScreen extends StatefulWidget {
  const ProviderProfileSetupScreen({super.key});

  @override
  State<ProviderProfileSetupScreen> createState() =>
      _ProviderProfileSetupScreenState();
}

class _ProviderProfileSetupScreenState
    extends State<ProviderProfileSetupScreen> {
  bool _loading = false;
  final List<String> _skills = [];
  final TextEditingController _skillController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _portfolioController = TextEditingController();
  final TextEditingController _achievementsController = TextEditingController();

  @override
  void dispose() {
    _skillController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _experienceController.dispose();
    _portfolioController.dispose();
    _achievementsController.dispose();
    super.dispose();
  }

  void _addSkill() {
    final newSkill = _skillController.text.trim();
    if (newSkill.isNotEmpty && !_skills.contains(newSkill)) {
      setState(() {
        _skills.add(newSkill);
        _skillController.clear();
      });
    } else if (_skills.contains(newSkill)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Skill "$newSkill" is already added.')),
      );
    }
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
                      const begin = Offset(-1.0, 0.0);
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
              'Provider Profile',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This helps creators understand your skills and experience.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),

            // Name
            // Name
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Agency / Freelancer Name',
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
                hintText: 'Tell creators about yourself',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Experience
            TextField(
              controller: _experienceController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Years of Experience',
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

            // Skills input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _skillController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Add Skill',
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white10,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _addSkill,
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Skills chips
            Wrap(
              spacing: 8,
              children: _skills
                  .map(
                    (skill) => Chip(
                      label: Text(
                        skill,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.black,
                      side: const BorderSide(color: Colors.white24),
                      deleteIconColor: Colors.white70,
                      onDeleted: () {
                        setState(() {
                          _skills.remove(skill);
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),

            // Portfolio link
            TextField(
              controller: _portfolioController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Portfolio Link (optional)',
                labelStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Achievements
            TextField(
              controller: _achievementsController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Achievements / Testimonials',
                labelStyle: TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(6)),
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

                  // Basic validation
                  if (_skillController.text.isNotEmpty) {
                    _addSkill();
                  }

                  setState(() {
                    _loading = true;
                  });

                  final nav = Navigator.of(context);

                  try {
                    // Update Profile via Service
                    await UserService().updateProfile(
                      name: _nameController.text.trim(),
                      bio: _bioController.text.trim(),
                      experienceYears: int.tryParse(_experienceController.text),
                      skills: _skills,
                      portfolioLink: _portfolioController.text.trim(),
                      achievements: _achievementsController.text.trim(),
                      role: 'provider',
                      // Add other fields as needed
                    );

                    if (mounted) {
                      nav.pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) =>
                              const AppShell(initialRole: 'provider'),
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
