import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/services/application_service.dart';
import '../../core/services/project_service.dart';
import '../../core/services/wallet_service.dart';
import '../notifications/notification_icon.dart';
import '../payments/provider_wallet_screen.dart';
import '../projects/project_details_screen.dart';
import '../projects/project_workspace_screen.dart';

class ProviderDashboard extends StatefulWidget {
  const ProviderDashboard({super.key});

  @override
  State<ProviderDashboard> createState() => _ProviderDashboardState();
}

class _ProviderDashboardState extends State<ProviderDashboard> {
  final projectService = ProjectService();
  final applicationService = ApplicationService();
  final walletService = WalletService();

  late Future<List<Map<String, dynamic>>> _activeProjectsFuture;
  late Future<List<Map<String, dynamic>>> _availableProjectsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _activeProjectsFuture = applicationService.getActiveProjectsForProvider();
      _availableProjectsFuture = projectService.fetchProjects();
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
          'Provider Dashboard',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          const NotificationIcon(),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProviderWalletScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder<int>(
              stream: walletService.getWalletBalanceStream(
                Supabase.instance.client.auth.currentUser!.id,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Error loading wallet',
                    style: TextStyle(color: Colors.redAccent),
                  );
                }
                final balance = snapshot.data ?? 0;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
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
                        const SizedBox(height: 8),
                        Text(
                          'Wallet: \$$balance',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 25),

            /// 🔵 YOUR PROJECTS
            const Text(
              'Your Projects',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: _activeProjectsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final projects = snapshot.data!;

                if (projects.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 20),
                    child: Text(
                      'No active projects yet',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return Column(
                  children: projects.map((project) {
                    return Card(
                      color: Colors.white10,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          project['title'],
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          'Status: ${project['status']}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectWorkspaceScreen(
                                project: project,
                                isCreator: false,
                              ),
                            ),
                          );
                          if (mounted) _loadData();
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 35),

            /// 🟡 AVAILABLE PROJECTS
            const Text(
              'Available Projects',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),

            FutureBuilder<List<Map<String, dynamic>>>(
              future: _availableProjectsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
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
                      'No projects yet',
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];

                    return Card(
                      color: Colors.white10,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          project['title'],
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          '\$${project['budget']} • Tap to view',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.white,
                        ),
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailsScreen(
                                project: project,
                                isOwner: false,
                              ),
                            ),
                          );
                          if (result == true && mounted) {
                            _loadData();
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
