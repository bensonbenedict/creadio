import 'package:flutter/material.dart';
import '../../core/services/project_service.dart';
import '../projects/post_project_screen.dart';
import '../projects/project_details_screen.dart';
import '../projects/project_workspace_screen.dart';
import '../notifications/notification_icon.dart';

class CreatorDashboard extends StatefulWidget {
  const CreatorDashboard({super.key});

  @override
  State<CreatorDashboard> createState() => _CreatorDashboardState();
}

class _CreatorDashboardState extends State<CreatorDashboard> {
  final ProjectService projectService = ProjectService();
  late Future<List<Map<String, dynamic>>> projectsFuture;

  @override
  void initState() {
    super.initState();
    projectsFuture = projectService.fetchCreatorProjects();
  }

  void refreshProjects() {
    setState(() {
      projectsFuture = projectService.fetchCreatorProjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text(
          'Creator Dashboard',
          style: TextStyle(color: Colors.white),
        ),
        actions: const [NotificationIcon(), SizedBox(width: 16)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome back 👋',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 25),

            // 🔹 POST PROJECT BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostProjectScreen(projectService),
                    ),
                  );
                  refreshProjects();
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  'Post a New Project',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 35),

            const Text(
              'My Projects',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),

            // 🔹 PROJECT LIST
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: projectsFuture,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading projects: ${snapshot.error}',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final projects = snapshot.data!;

                  if (projects.isEmpty) {
                    return const Center(
                      child: Text(
                        'No projects posted yet',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: projects.length,
                    itemBuilder: (context, i) {
                      final project = projects[i];
                      final status = project['status'] ?? 'Open';

                      return Card(
                        color: Colors.white10,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            project['title'] ?? '',
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            'Budget: \$${project['budget']} • Status: $status',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.white,
                          ),
                          onTap: () async {
                            if (status == 'active') {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProjectWorkspaceScreen(
                                    project: project,
                                    isCreator: true,
                                  ),
                                ),
                              );
                              if (mounted) refreshProjects();
                            } else {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProjectDetailsScreen(
                                    project: project,
                                    isOwner: true,
                                  ),
                                ),
                              );
                              if (result == true && mounted) {
                                refreshProjects();
                              }
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
