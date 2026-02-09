import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/trip.dart';
import '../../../providers/trip_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/spending_chart.dart';
import 'package:intl/intl.dart';

class OverviewTab extends StatelessWidget {
  final Trip trip;
  const OverviewTab({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final spent = provider.totalExpense(trip.id);
    final ratio = (spent / trip.budget).clamp(0.0, 1.0);
    final isAlert = spent > trip.budget;
    final catData = provider.categoryWiseExpense(trip.id);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Participants', style: AppStyles.h2),
        const SizedBox(height: 12),
        SizedBox(
          height: 90,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: trip.participants.length,
            itemBuilder: (context, index) {
              final p = trip.participants[index];
              return Container(
                width: 80,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppStyles.softShadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(
                        p[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: AppStyles.cardRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Overall Budget Progress',
                style: AppStyles.labelSmall,
              ),
              const SizedBox(height: 24),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 180,
                    width: 180,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 14,
                      backgroundColor: AppColors.background,
                      color: isAlert ? Colors.red : AppColors.accent,
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '${(ratio * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: isAlert ? Colors.red : AppColors.primary,
                        ),
                      ),
                      const Text(
                        'Utilized',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _statItem(
                    'Budget',
                    '${trip.currency} ${trip.budget.toInt()}',
                  ),
                  _statItem(
                    'Spent',
                    '${trip.currency} ${spent.toInt()}',
                    color: isAlert ? Colors.red : Colors.green,
                  ),
                  _statItem(
                    'Left',
                    '${trip.currency} ${(trip.budget - spent).toInt()}',
                    isBold: true,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SpendingChart(trip: trip, expenses: provider.expensesForTrip(trip.id)),
        const SizedBox(height: 24),
        if (catData.isNotEmpty) ...[
          const Text('Top Categories', style: AppStyles.h2),
          const SizedBox(height: 16),
          ...catData.entries.map(
            (e) => _buildCategoryBar(e.key, e.value, spent, trip.currency),
          ),
        ],
        const SizedBox(height: 32),
        const Text('Daily Summary', style: AppStyles.h2),
        const SizedBox(height: 16),
        _buildDailySummary(context, provider),
      ],
    );
  }

  Widget _buildDailySummary(BuildContext context, TripProvider provider) {
    final dailyData = provider.dailyExpenses(trip.id);
    if (dailyData.isEmpty) {
      return const Center(
        child: Text(
          'No expenses yet',
          style: TextStyle(color: AppColors.textLight),
        ),
      );
    }

    final sortedDates = dailyData.keys.toList()..sort((a, b) => b.compareTo(a));

    return Column(
      children: sortedDates.take(5).map((date) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppStyles.softShadow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat('EEEE, MMM d').format(date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              Text(
                '${trip.currency} ${dailyData[date]!.toInt()}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _statItem(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textLight, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.w900 : FontWeight.bold,
            fontSize: 15,
            color: color ?? AppColors.textMain,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBar(
    String label,
    double amount,
    double total,
    String curr,
  ) {
    final perc = amount / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                '$curr ${amount.toInt()}',
                style: const TextStyle(color: AppColors.textLight),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: perc,
              minHeight: 6,
              backgroundColor: AppColors.background,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
