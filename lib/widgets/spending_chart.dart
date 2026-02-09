import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';

class SpendingChart extends StatelessWidget {
  final List<Expense> expenses;
  final Trip trip;

  const SpendingChart({super.key, required this.expenses, required this.trip});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const SizedBox.shrink();
    }

    DateTime firstDate = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day,
    );
    DateTime lastDate = DateTime(
      trip.endDate.year,
      trip.endDate.month,
      trip.endDate.day,
    );

    if (firstDate.isAfter(lastDate)) {
      final sorted = List<Expense>.from(expenses)
        ..sort((a, b) => a.date.compareTo(b.date));
      if (sorted.isNotEmpty) {
        firstDate = sorted.first.date;
        lastDate = sorted.last.date;
        firstDate = DateTime(firstDate.year, firstDate.month, firstDate.day);
        lastDate = DateTime(lastDate.year, lastDate.month, lastDate.day);
      }
    }

    if (firstDate.isAtSameMomentAs(lastDate)) {
      lastDate = lastDate.add(const Duration(days: 1));
    }

    final int daysInRange = lastDate.difference(firstDate).inDays + 1;

    final Map<DateTime, double> dailySpending = {};
    for (var expense in expenses) {
      final date = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      dailySpending[date] = (dailySpending[date] ?? 0.0) + expense.amount;
    }

    final List<FlSpot> spots = [];
    double maxAmount = 0;

    for (int i = 0; i < daysInRange; i++) {
      final date = firstDate.add(Duration(days: i));
      final amount = dailySpending[date] ?? 0.0;
      if (amount > maxAmount) maxAmount = amount;
      spots.add(FlSpot(i.toDouble(), amount));
    }

    final double maxY = maxAmount == 0 ? 100 : maxAmount * 1.2;

    return Container(
      height: 350,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Spending Trend', style: AppStyles.h2),
          const SizedBox(height: 24),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(color: AppColors.divider, strokeWidth: 1);
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: maxY / 5,
                      getTitlesWidget: (value, meta) {
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            meta.formattedValue,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= daysInRange) {
                          return const SizedBox.shrink();
                        }

                        bool showLabel = false;
                        if (daysInRange <= 7) {
                          showLabel = true;
                        } else if (daysInRange <= 14) {
                          showLabel = index % 2 == 0;
                        } else {
                          int step = (daysInRange / 5).ceil();
                          if (step < 1) step = 1;
                          showLabel = index % step == 0;
                        }

                        if (index == 0 || index == daysInRange - 1) {
                          showLabel = true;
                        }

                        if (!showLabel) return const SizedBox.shrink();

                        final date = firstDate.add(Duration(days: index));
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            DateFormat('MM/dd').format(date),
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (daysInRange - 1).toDouble(),
                minY: 0,
                maxY: maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.2,
                    color: AppColors.primary,
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: AppColors.primary,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.2),
                          AppColors.primary.withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    tooltipBgColor: AppColors.primary,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final date = firstDate.add(
                          Duration(days: spot.x.toInt()),
                        );
                        return LineTooltipItem(
                          '${DateFormat('MMM d').format(date)}\n',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  '${trip.currency} ${spot.y.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
