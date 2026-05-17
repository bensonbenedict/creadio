import 'package:flutter/material.dart';
import 'project_details_screen.dart';

class ProjectCard extends StatelessWidget {
  final String projectId; // 👈 New
  final String title;
  final String platform;
  final String budget;
  final String type;
  final String description;

  final VoidCallback? onProjectUpdated;

  const ProjectCard({
    super.key,
    required this.projectId, // 👈 New
    required this.title,
    required this.platform,
    required this.budget,
    required this.type,
    required this.description,
    this.onProjectUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white10,
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            // Meta info
            Row(
              children: [
                Chip(
                  label: Text(platform),
                  backgroundColor: Colors.grey[800],
                  labelStyle: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(type),
                  backgroundColor: Colors.grey[800],
                  labelStyle: const TextStyle(color: Colors.white70),
                ),
                const Spacer(),
                Text(
                  budget,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.greenAccent,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 12),

            // CTA
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailsScreen(
                        project: {
                          'id': projectId,
                          'title': title,
                          'description': description,
                          'budget': budget,
                          'platform': platform,
                          'type': type,
                          'status': 'open', // defaulted to avoid null issues
                        },
                        isOwner: false,
                      ),
                    ),
                  );

                  if (result == true) {
                    onProjectUpdated?.call();
                  }
                },
                child: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
