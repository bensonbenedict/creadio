import 'package:flutter/material.dart';
import '../../core/services/project_service.dart';
import '../../core/services/milestone_service.dart';

class EditProjectScreen extends StatefulWidget {
  final Map<String, dynamic> project;
  final ProjectService projectService;

  const EditProjectScreen({
    super.key,
    required this.project,
    required this.projectService,
  });

  @override
  State<EditProjectScreen> createState() => _EditProjectScreenState();
}

class _EditProjectScreenState extends State<EditProjectScreen> {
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

  // Milestones
  bool _loading = true;
  List<Map<String, dynamic>> _milestones = [];
  final List<TextEditingController> _milestoneTitles = [];
  final List<TextEditingController> _milestoneAmounts = [];
  final MilestoneService _milestoneService = MilestoneService();

  @override
  void initState() {
    super.initState();
    _fillProjectData();
    _fetchMilestones();
  }

  void _fillProjectData() {
    titleController.text = widget.project['title'] ?? '';
    descController.text = widget.project['description'] ?? '';
    budgetController.text = (widget.project['budget'] ?? 0).toString();
    _selectedPlatform = widget.project['platform'];
    _selectedType = widget.project['project_type'];

    if (_selectedPlatform != null && !_platforms.contains(_selectedPlatform)) {
      _selectedPlatform = 'Other';
    }
  }

  Future<void> _fetchMilestones() async {
    try {
      final ms = await _milestoneService.getProjectMilestones(
        widget.project['id'],
      );
      if (mounted) {
        setState(() {
          _milestones = ms;
          for (var m in ms) {
            _milestoneTitles.add(TextEditingController(text: m['title']));
            _milestoneAmounts.add(
              TextEditingController(text: (m['amount'] ?? 0).toString()),
            );
          }
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    budgetController.dispose();
    for (var c in _milestoneTitles) {
      c.dispose();
    }
    for (var c in _milestoneAmounts) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Edit Project',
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
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                      hintText: 'Platform',
                      hintStyle: const TextStyle(color: Colors.white54),
                    ),
                    items: _platforms
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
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
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide.none,
                      ),
                      hintText: 'Type',
                      hintStyle: const TextStyle(color: Colors.white54),
                    ),
                    items: _types
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (val) => setState(() => _selectedType = val),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),
            if (_milestones.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Edit Milestones',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _milestones.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _field(
                            _milestoneTitles[index],
                            'Milestone Title',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _field(
                            _milestoneAmounts[index],
                            '\$',
                            isNumber: true,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
            ],

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () async {
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);

                  try {
                    final title = titleController.text.trim();
                    final desc = descController.text.trim();
                    if (title.isEmpty || desc.isEmpty) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please fill out all project details.'),
                        ),
                      );
                      return;
                    }

                    final budget = int.tryParse(budgetController.text.trim());
                    if (budget == null || budget <= 0) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a valid budget amount.'),
                        ),
                      );
                      return;
                    }

                    await widget.projectService
                        .updateProject(widget.project['id'], {
                          'title': title,
                          'description': desc,
                          'budget': budget,
                          'platform': _selectedPlatform,
                          'project_type': _selectedType,
                        });

                    // Update Milestones
                    for (int i = 0; i < _milestones.length; i++) {
                      await _milestoneService.updateMilestone(
                        _milestones[i]['id'],
                        _milestoneTitles[i].text.trim(),
                        int.tryParse(_milestoneAmounts[i].text.trim()) ?? 0,
                      );
                    }

                    if (!mounted) return;

                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Project & Milestones updated!'),
                      ),
                    );
                    nav.pop(true);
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
                  'Save Changes',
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
