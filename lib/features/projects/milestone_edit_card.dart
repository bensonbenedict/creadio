import 'package:flutter/material.dart';

class MilestoneEditCard extends StatelessWidget {
  final String title;
  final String description;
  final String amount;

  const MilestoneEditCard({
    super.key,
    required this.title,
    required this.description,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(description),
            const SizedBox(height: 10),

            TextField(
              decoration: InputDecoration(
                labelText: 'Amount',
                prefixText: '\$',
                hintText: amount,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
