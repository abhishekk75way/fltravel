import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/trip_provider.dart';
import '../../../theme/app_theme.dart';

class SettlementsTab extends StatelessWidget {
  final String tripId;
  const SettlementsTab({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final balances = provider.settlements(tripId);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Net Settlements', style: AppStyles.h2),
        const SizedBox(height: 16),
        ...balances.entries.map((e) {
          final owes = e.value < 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: owes ? Colors.red.shade50 : Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: owes ? Colors.red.shade100 : Colors.green.shade100,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  e.key,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${owes ? "" : "+"}${e.value.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: owes ? Colors.red : Colors.green.shade700,
                      ),
                    ),
                    Text(
                      owes ? 'needs to pay' : 'is owed',
                      style: TextStyle(
                        fontSize: 12,
                        color: owes
                            ? Colors.red.shade300
                            : Colors.green.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
