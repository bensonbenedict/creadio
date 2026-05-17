import 'package:flutter/material.dart';
import '../../core/services/project_service.dart';
import '../../core/services/milestone_service.dart';

class PostProjectScreen extends StatefulWidget {
  final ProjectService projectService;
  const PostProjectScreen(this.projectService, {super.key});

  @override
  State<PostProjectScreen> createState() => _PostProjectScreenState();
}

class _PostProjectScreenState extends State<PostProjectScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final budgetController = TextEditingController();

  String? _selectedPlatform;
  String? _selectedType;

  final List<String> _platforms = [
    'YouTube',
    'Instagram',
    'TikTok',
    'Podcast',
    'Other',
  ];
  final List<String> _types = ['One-time', 'Ongoing'];

  final milestone1Controller = TextEditingController();
  final milestone1AmountController = TextEditingController();

  final milestone2Controller = TextEditingController();
  final milestone2AmountController = TextEditingController();

  final milestone3Controller = TextEditingController();
  final milestone3AmountController = TextEditingController();

  final MilestoneService milestoneService = MilestoneService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Post Project',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _field(titleController, 'Project Title'),
            const SizedBox(height: 12),
            _field(descController, 'Project Description', maxLines: 3),
            const SizedBox(height: 12),
            _field(budgetController, 'Total Budget', isNumber: true),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedPlatform,
                    dropdownColor: Colors.grey[900],
                    style: const TextStyle(color: Colors.white),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.white70,
                    ),
                    hint: const Text(
                      'Platform',
                      style: TextStyle(color: Colors.white70),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _platforms
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(
                              p,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedPlatform = val),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    dropdownColor: Colors.grey[900],
                    style: const TextStyle(color: Colors.white),
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: Colors.white70,
                    ),
                    hint: const Text(
                      'Type',
                      style: TextStyle(color: Colors.white70),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: _types
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(
                              t,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedType = val),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Project Milestones (Optional)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _field(milestone1Controller, 'Milestone 1 Title'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    milestone1AmountController,
                    '\$',
                    isNumber: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _field(milestone2Controller, 'Milestone 2 Title'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    milestone2AmountController,
                    '\$',
                    isNumber: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _field(milestone3Controller, 'Milestone 3 Title'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _field(
                    milestone3AmountController,
                    '\$',
                    isNumber: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  try {
                    if (titleController.text.trim().isEmpty ||
                        descController.text.trim().isEmpty ||
                        _selectedPlatform == null ||
                        _selectedType == null) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please fill out all project details.'),
                        ),
                      );
                      return;
                    }

                    final budgetString = budgetController.text.trim();
                    if (budgetString.isEmpty) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a total budget.'),
                        ),
                      );
                      return;
                    }

                    final budget = int.tryParse(budgetString);
                    if (budget == null || budget <= 0) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid budget amount.'),
                        ),
                      );
                      return;
                    }

                    int totalMilestonesAmount = 0;
                    List<Map<String, dynamic>> milestones = [];
                    bool hasMilestoneError = false;
                    String milestoneErrorMsg = '';

                    void processMilestone(
                      TextEditingController titleCtrl,
                      TextEditingController amountCtrl,
                    ) {
                      final title = titleCtrl.text.trim();
                      final amountStr = amountCtrl.text.trim();

                      if (title.isNotEmpty) {
                        final parsed = int.tryParse(amountStr);
                        if (parsed == null || parsed <= 0) {
                          hasMilestoneError = true;
                          milestoneErrorMsg =
                              'Please enter a valid numeric amount > 0 for milestone "$title".';
                        } else {
                          totalMilestonesAmount += parsed;
                          milestones.add({'title': title, 'amount': parsed});
                        }
                      } else if (amountStr.isNotEmpty) {
                        hasMilestoneError = true;
                        milestoneErrorMsg =
                            'Please provide a title for all entered milestone amounts.';
                      }
                    }

                    processMilestone(
                      milestone1Controller,
                      milestone1AmountController,
                    );
                    processMilestone(
                      milestone2Controller,
                      milestone2AmountController,
                    );
                    processMilestone(
                      milestone3Controller,
                      milestone3AmountController,
                    );

                    if (hasMilestoneError) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(milestoneErrorMsg)),
                      );
                      return;
                    }

                    if (milestones.isNotEmpty &&
                        totalMilestonesAmount != budget) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Error: Sum of milestone amounts must exactly equal the total budget.',
                          ),
                        ),
                      );
                      return;
                    }

                    // 🔥 1. CREATE PROJECT & GET ID
                    final projectId = await widget.projectService.createProject(
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      budget: budget,
                      platform: _selectedPlatform,
                      projectType: _selectedType,
                    );

                    // 🔥 2. CREATE MILESTONES LINKED TO PROJECT
                    // If no milestones, default to single task (full budget)
                    if (milestones.isEmpty) {
                      milestones.add({
                        'title': 'Project Completion',
                        'amount': budget,
                      });
                    }

                    await milestoneService.createMilestones(
                      projectId,
                      milestones,
                    );

                    if (!mounted) return;

                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Project posted successfully'),
                      ),
                    );
                    nav.pop();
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
                  'Post Project',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String hint, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: c,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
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
}
