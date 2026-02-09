import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../theme/app_theme.dart';
import '../screens/trips/trip_detail_screen.dart';
import 'trip_details_sheets.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  const TripCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final spent = provider.totalExpense(trip.id);
    final progress = (spent / trip.budget).clamp(0.0, 1.0);
    final isAlert = spent > trip.budget;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppStyles.softShadow,
          border: Border.all(color: Colors.white.withOpacity(0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildCardHeader(context, trip),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          trip.name,
                          style: AppStyles.h2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            trip,
                            isAlert,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _getStatusText(trip, isAlert),
                          style: TextStyle(
                            color: _getStatusColor(trip, isAlert),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 16,
                        color: AppColors.textLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trip.destination,
                        style: const TextStyle(color: AppColors.textLight),
                      ),
                      const SizedBox(width: 16),
                      const Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: AppColors.textLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${DateFormat('MMM d').format(trip.startDate)} - ${DateFormat('MMM d').format(trip.endDate)}',
                        style: const TextStyle(color: AppColors.textLight),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoColumn(
                        'BUDGET',
                        '${trip.currency} ${trip.budget.toStringAsFixed(0)}',
                      ),
                      _buildInfoColumn(
                        'SPENT',
                        '${trip.currency} ${spent.toStringAsFixed(0)}',
                        color: isAlert ? Colors.red : AppColors.primary,
                      ),
                      _buildInfoColumn(
                        'LEFT',
                        '${trip.currency} ${(trip.budget - spent).toStringAsFixed(0)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: AppColors.background,
                      color: isAlert ? Colors.red : AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            _buildPreviewSection(context, trip),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewSection(BuildContext context, Trip trip) {
    final provider = context.watch<TripProvider>();

    final now = DateTime.now();
    final allItems = provider.itineraryForTrip(trip.id);
    final upcoming =
        allItems.where((i) {
          final itemDate = DateTime(i.date.year, i.date.month, i.date.day);
          final today = DateTime(now.year, now.month, now.day);
          return itemDate.isAtSameMomentAs(today) || itemDate.isAfter(today);
        }).toList()..sort((a, b) {
          int dateComp = a.date.compareTo(b.date);
          if (dateComp == 0) {
            final aTime = a.time.split(':').map(int.tryParse).toList();
            final bTime = b.time.split(':').map(int.tryParse).toList();
            if (aTime.length == 2 &&
                bTime.length == 2 &&
                aTime[0] != null &&
                bTime[0] != null) {
              final aMin = aTime[0]! * 60 + (aTime[1] ?? 0);
              final bMin = bTime[0]! * 60 + (bTime[1] ?? 0);
              return aMin.compareTo(bMin);
            }
            return a.time.compareTo(b.time);
          }
          return dateComp;
        });

    final nextItem = upcoming.isNotEmpty ? upcoming.first : null;

    final allExpenses = provider.expensesForTrip(trip.id)
      ..sort((a, b) => b.date.compareTo(a.date));
    final lastExpense = allExpenses.isNotEmpty ? allExpenses.first : null;

    if (nextItem == null && lastExpense == null) return const SizedBox.shrink();

    return Column(
      children: [
        Container(width: double.infinity, height: 1, color: AppColors.divider),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (nextItem != null)
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () =>
                          TripDetailSheets.showPlanDetails(context, nextItem),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.event_available,
                                  size: 14,
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'NEXT UP',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textLight,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              nextItem.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${DateFormat('MMM d').format(nextItem.date)} • ${nextItem.time}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (nextItem != null && lastExpense != null)
                Container(
                  width: 1,
                  height: 40,
                  color: AppColors.divider,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                ),
              if (lastExpense != null)
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => TripDetailSheets.showExpenseDetails(
                        context,
                        lastExpense,
                        trip,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.receipt_long,
                                  size: 14,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  'LAST SPENT',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textLight,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${trip.currency} ${lastExpense.amount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              lastExpense.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoColumn(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppStyles.labelSmall.copyWith(color: AppColors.textLight),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColors.textMain,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildCardHeader(BuildContext context, Trip trip) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TripDetailScreen(trip: trip)),
        );
      },
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4CA1AF), Color(0xFFC4E0E5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                Icons.location_on,
                size: 140,
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            Positioned(
              left: 20,
              bottom: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Text(
                      'Trip Plan',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusText(Trip trip, bool isOverBudget) {
    if (isOverBudget) return 'Over Budget';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day,
    );
    final end = DateTime(
      trip.endDate.year,
      trip.endDate.month,
      trip.endDate.day,
    );

    if (end.isBefore(today)) {
      return 'Completed';
    } else if (start.isAfter(today)) {
      return 'Upcoming';
    } else {
      return 'Enjoying!';
    }
  }

  Color _getStatusColor(Trip trip, bool isOverBudget) {
    if (isOverBudget) return Colors.red;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day,
    );
    final end = DateTime(
      trip.endDate.year,
      trip.endDate.month,
      trip.endDate.day,
    );

    if (end.isBefore(today)) {
      return Colors.grey;
    } else if (start.isAfter(today)) {
      return AppColors.accent;
    } else {
      return Colors.green;
    }
  }
}
