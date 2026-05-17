import 'package:flutter/material.dart';
import '../chat/chat_screen.dart';

class ApplicationCard extends StatelessWidget {
  final String agencyName;
  final String proposal;
  final String experience;
  final String projectId;
  final String currentUserId;

  const ApplicationCard({
    super.key,
    required this.agencyName,
    required this.proposal,
    required this.experience,
    required this.projectId,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Agency name
            Text(
              agencyName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),

            // Experience
            Text(experience, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),

            // Proposal
            Text(proposal, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // Reject logic later
                    },
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // TEMP: Simulate creator accepting provider
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            projectId: projectId,
                            currentUserId: currentUserId,
                          ),
                        ),
                      );
                    },
                    child: const Text('Accept'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
