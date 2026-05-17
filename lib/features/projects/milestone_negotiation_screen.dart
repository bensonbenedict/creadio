import 'package:flutter/material.dart';
import 'milestone_edit_card.dart';

class MilestoneNegotiationScreen extends StatelessWidget {
  const MilestoneNegotiationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Milestones'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Edit milestone amounts and save changes.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: ListView(
                children: const [
                  MilestoneEditCard(
                    title: 'Planning & Script Review',
                    description: 'Understanding content structure',
                    amount: '100',
                  ),
                  MilestoneEditCard(
                    title: 'Editing & Revisions',
                    description: 'Full editing with revisions',
                    amount: '300',
                  ),
                  MilestoneEditCard(
                    title: 'Final Delivery',
                    description: 'Export and handover',
                    amount: '600',
                  ),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Milestones updated. Waiting for provider to lock again.',
                      ),
                    ),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
