import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/project_service.dart';
import '../../core/services/milestone_service.dart';
import 'apply_project_screen.dart';
import 'creator_applications_screen.dart';
import 'edit_project_screen.dart';
import 'milestone_card.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final Map project;
  final bool isOwner;

  const ProjectDetailsScreen({
    super.key,
    required this.project,
    required this.isOwner,
  });

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  late Map _project;
  final _milestoneService = MilestoneService();
  final projectService = ProjectService();
  List<Map<String, dynamic>> _milestones = [];
  bool _isLoadingMilestones = true;
  bool _wasEdited = false;

  bool _isOwner = false;
  String? _userRole;
  int _applicantCount = 0;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    debugPrint('DEBUG: Project keys: ${_project.keys.toList()}');

    // 🔥 Initialize directly without setState
    _isOwner = _calculateOwnership();

    _refreshProject();
    _fetchUserRole();
    _fetchApplicantCount();
    _fetchMilestones();
  }

  Future<void> _fetchMilestones() async {
    try {
      final milestones = await _milestoneService.getProjectMilestones(
        _project['id'],
      );
      if (mounted) {
        setState(() {
          _milestones = milestones;
          _isLoadingMilestones = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching milestones: $e');
      if (mounted) {
        setState(() => _isLoadingMilestones = false);
      }
    }
  }

  Future<void> _fetchUserRole() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final res = await Supabase.instance.client
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      if (res != null && mounted) {
        setState(() {
          _userRole = res['role'];
        });
      }
    }
  }

  Future<void> _fetchApplicantCount() async {
    final res = await Supabase.instance.client
        .from('applications')
        .select('id')
        .eq('project_id', _project['id'])
        .count(CountOption.exact);

    if (mounted) {
      setState(() {
        _applicantCount = res.count;
      });
    }
  }

  bool _calculateOwnership() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final String currentUserId = user.id;
      final String? creatorId = _project['creator_id']?.toString();

      final isCreator = creatorId != null && currentUserId == creatorId;
      return isCreator;
    } else {
      return false;
    }
  }

  Future<void> _refreshProject() async {
    try {
      final res = await Supabase.instance.client
          .from('projects')
          .select()
          .eq('id', _project['id'])
          .maybeSingle();

      if (res != null && mounted) {
        setState(() {
          _project = res;
          _wasEdited = true;
          _isOwner = _calculateOwnership(); // Update with setState
          _fetchApplicantCount();
          // Refresh milestones too in case they changed
          _fetchMilestones();
        });
      }
    } catch (e) {
      debugPrint('Error refreshing project: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Project Details',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(_wasEdited),
        ),
        actions: _isOwner
            ? [
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      final nav = Navigator.of(context);
                      final result = await nav.push(
                        MaterialPageRoute(
                          builder: (_) => EditProjectScreen(
                            project: _project as Map<String, dynamic>,
                            projectService: projectService,
                          ),
                        ),
                      );

                      if (result == true) {
                        await _refreshProject();
                      }
                    } else if (value == 'complete') {
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);

                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Complete Project'),
                          content: const Text(
                            'Mark this project as completed? This will release funds to the provider for withdrawal.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'Complete',
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        try {
                          await projectService.updateProjectStatus(
                            _project['id'],
                            'completed',
                          );
                          if (nav.mounted) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Project marked as completed'),
                              ),
                            );
                            await _refreshProject();
                          }
                        } catch (e) {
                          if (nav.mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                              ),
                            );
                          }
                        }
                      }
                    } else if (value == 'delete') {
                      final nav = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);

                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Project'),
                          content: const Text(
                            'Are you sure you want to delete this project? This action cannot be undone.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text(
                                'Delete',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        try {
                          await projectService.deleteProject(_project['id']);
                          if (nav.mounted) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('Project deleted successfully'),
                              ),
                            );
                            nav.pop(true);
                          }
                        } catch (e) {
                          if (nav.mounted) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceAll('Exception: ', ''),
                                ),
                              ),
                            );
                          }
                        }
                      }
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Project'),
                    ),
                    const PopupMenuItem(
                      value: 'complete',
                      child: Text(
                        'Complete Project',
                        style: TextStyle(color: Colors.green),
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'Delete Project',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ]
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _project['title'],
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Chip(label: Text('Creator Job')),
                const SizedBox(width: 12),
                Text(
                  '$_applicantCount Applicants',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Spacer(),
                Text(
                  '\$${_project['budget']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Project Description',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              _project['description'],
              style: const TextStyle(color: Colors.white70),
            ),

            const SizedBox(height: 30),

            // Milestones Section
            const Text(
              'Milestones',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),

            if (_isLoadingMilestones)
              const Center(child: CircularProgressIndicator())
            else if (_milestones.isEmpty)
              const Text(
                'No milestones for this project.',
                style: TextStyle(color: Colors.white54),
              )
            else
              ..._milestones.map((m) {
                return MilestoneCard(
                  title: m['title'] ?? 'Untitled',
                  description: 'Amount: \$${m['amount']}',
                  amount: '\$${m['amount']}',
                );
              }),

            const SizedBox(height: 30),

            // Button Logic
            if (_isOwner)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreatorApplicationsScreen(
                          projectId: _project['id'],
                        ),
                      ),
                    );
                  },
                  child: Text(
                    'View Applications ($_applicantCount)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              )
            else if (_userRole == 'provider')
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ApplyProjectScreen(projectId: _project['id']),
                      ),
                    );
                  },
                  child: const Text(
                    'Apply to Project',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
