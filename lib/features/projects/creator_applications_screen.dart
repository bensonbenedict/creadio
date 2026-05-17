import 'package:flutter/material.dart';
import '../../core/services/application_service.dart';
import '../profile/profile_screen.dart';

class CreatorApplicationsScreen extends StatefulWidget {
  final String projectId;

  const CreatorApplicationsScreen({super.key, required this.projectId});

  @override
  State<CreatorApplicationsScreen> createState() =>
      _CreatorApplicationsScreenState();
}

class _CreatorApplicationsScreenState extends State<CreatorApplicationsScreen> {
  final applicationService = ApplicationService();
  late Future<List<Map<String, dynamic>>> applicationsFuture;

  @override
  void initState() {
    super.initState();
    applicationsFuture = applicationService.getApplicationsForProject(
      widget.projectId,
    );
  }

  void refresh() {
    setState(() {
      applicationsFuture = applicationService.getApplicationsForProject(
        widget.projectId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Applications',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: applicationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          final apps = snapshot.data ?? [];

          if (apps.isEmpty) {
            return const Center(
              child: Text(
                'No applications yet',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: apps.length,
            itemBuilder: (context, i) {
              final app = apps[i];
              final provider = app['provider'] ?? {};
              final providerName = provider['name'] ?? 'Unknown Provider';
              final providerId = provider['id'];
              final status = app['status'] ?? 'applied';

              return Card(
                color: Colors.white10,
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            providerName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (providerId != null)
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProfileScreen(
                                      userId: providerId,
                                      showBackButton: true,
                                    ),
                                  ),
                                );
                              },
                              child: const Text('View Profile'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (app['message'] != null && app['message'].isNotEmpty)
                        ...() {
                          final fullMessage = app['message'] as String;
                          final parts = fullMessage.split(
                            '\n\nMilestone Note:\n',
                          );
                          final proposal = parts[0];
                          final milestone = parts.length > 1 ? parts[1] : '';

                          return [
                            const Text(
                              'Proposal:',
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              proposal,
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            if (milestone.isNotEmpty) ...[
                              const Text(
                                'Milestone Note:',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                milestone,
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ];
                        }(),

                      if (providerId == null)
                        const Text(
                          'Provider info unavailable',
                          style: TextStyle(color: Colors.red),
                        )
                      else if (status == 'applied')
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                onPressed: () async {
                                  try {
                                    await applicationService
                                        .updateApplicationStatus(
                                          applicationId: app['id'],
                                          status: 'accepted',
                                          projectId: widget.projectId,
                                          providerId: providerId,
                                        );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Application accepted'),
                                        ),
                                      );
                                      refresh();
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().replaceAll(
                                              'Exception: ',
                                              '',
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                onPressed: () async {
                                  try {
                                    await applicationService
                                        .updateApplicationStatus(
                                          applicationId: app['id'],
                                          status: 'rejected',
                                          projectId: widget.projectId,
                                          providerId: providerId,
                                        );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Application rejected'),
                                        ),
                                      );
                                      refresh();
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            e.toString().replaceAll(
                                              'Exception: ',
                                              '',
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Status: ${status.toUpperCase()}',
                          style: TextStyle(
                            color: status == 'accepted'
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
