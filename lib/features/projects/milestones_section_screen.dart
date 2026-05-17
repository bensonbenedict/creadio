import 'package:flutter/material.dart';
import 'milestone_negotiation_screen.dart';
import '../payments/creator_funding_screen.dart';

/// TEMP ENUM
/// Will be replaced by backend-driven project state (Supabase)
enum MilestoneStatus { draft, providerLocked, creatorConfirmed }

class MilestonesSectionScreen extends StatefulWidget {
  const MilestonesSectionScreen({super.key});

  @override
  State<MilestonesSectionScreen> createState() =>
      _MilestonesSectionScreenState();
}

class _MilestonesSectionScreenState extends State<MilestonesSectionScreen> {
  // ===========================
  // TEMP SIMULATION (IMPORTANT)
  // These values will come from backend later
  // ===========================
  bool isCreator = false;
  MilestoneStatus status = MilestoneStatus.providerLocked;

  // ===========================

  String _statusText() {
    switch (status) {
      case MilestoneStatus.draft:
        return 'Milestones are being discussed.';
      case MilestoneStatus.providerLocked:
        return 'Provider has locked milestones. Waiting for creator action.';
      case MilestoneStatus.creatorConfirmed:
        return 'Milestones finalized.';
    }
  }

  Widget _buildActionButtons() {
    // PROVIDER: can lock only in draft
    if (!isCreator && status == MilestoneStatus.draft) {
      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            setState(() {
              status = MilestoneStatus.providerLocked;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Milestones locked. Waiting for creator confirmation.',
                ),
              ),
            );
          },
          child: const Text('Lock Milestones'),
        ),
      );
    }

    // CREATOR: can edit or confirm after provider locks
    if (isCreator && status == MilestoneStatus.providerLocked) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MilestoneNegotiationScreen(),
                  ),
                );
              },
              child: const Text('Edit Milestones'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (!isCreator) return;

                setState(() {
                  status = MilestoneStatus.creatorConfirmed;
                });

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreatorFundingScreen(isCreator: isCreator),
                  ),
                );
              },

              child: const Text('Confirm Milestones'),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Project Milestones')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATUS BANNER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _statusText(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 20),

            // MILESTONES LIST
            Expanded(
              child: ListView(
                children: const [
                  _MilestoneTile(
                    title: 'Planning & Script Review',
                    description: 'Understanding content structure',
                    amount: '\$100',
                  ),
                  _MilestoneTile(
                    title: 'Editing & Revisions',
                    description: 'Full editing with revisions',
                    amount: '\$300',
                  ),
                  _MilestoneTile(
                    title: 'Final Delivery',
                    description: 'Export and handover',
                    amount: '\$600',
                  ),
                ],
              ),
            ),

            _buildActionButtons(),
          ],
        ),
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  final String title;
  final String description;
  final String amount;

  const _MilestoneTile({
    required this.title,
    required this.description,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text(description),
        trailing: Text(
          amount,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
