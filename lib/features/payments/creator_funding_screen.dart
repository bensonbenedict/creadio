import 'package:flutter/material.dart';

class CreatorFundingScreen extends StatelessWidget {
  final bool isCreator;

  const CreatorFundingScreen({super.key, required this.isCreator});

  @override
  Widget build(BuildContext context) {
    // 🔒 ROLE GUARD
    if (!isCreator) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Restricted')),
        body: const Center(
          child: Text(
            'Only creators can fund a project.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      );
    }

    final int totalAmount = 1000;

    return Scaffold(
      appBar: AppBar(title: const Text('Fund Project')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Your payment will be held securely and released milestone-by-milestone.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 20),

            // Project title
            const Text(
              'Project: YouTube Video Editing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Milestones
            const _FundingMilestoneTile(
              title: 'Planning & Script Review',
              amount: 100,
            ),
            const _FundingMilestoneTile(
              title: 'Editing & Revisions',
              amount: 300,
            ),
            const _FundingMilestoneTile(title: 'Final Delivery', amount: 600),

            const Divider(height: 32),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '\$$totalAmount',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Spacer(),

            // Fund button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Project funded successfully (UI only).'),
                    ),
                  );
                },
                child: const Text('Fund Project'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FundingMilestoneTile extends StatelessWidget {
  final String title;
  final int amount;

  const _FundingMilestoneTile({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          '\$$amount',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
