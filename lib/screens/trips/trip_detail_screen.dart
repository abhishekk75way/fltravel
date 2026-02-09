import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/trip.dart';
import '../../providers/trip_provider.dart';
import '../../theme/app_theme.dart';
import '../expenses/add_expense_screen.dart';
import 'add_itinerary_screen.dart';
import 'add_trip_screen.dart';
import '../../services/report_service.dart';
import '../../utils/app_utils.dart';
import 'tabs/overview_tab.dart';
import 'tabs/itinerary_tab.dart';
import 'tabs/expenses_tab.dart';
import 'tabs/settlements_tab.dart';

class TripDetailScreen extends StatefulWidget {
  final Trip trip;
  const TripDetailScreen({super.key, required this.trip});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TripProvider>();
    final trip = provider.tripBox.get(widget.trip.id) ?? widget.trip;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 120.0,
              floating: false,
              pinned: true,
              backgroundColor: AppColors.primary,
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              title: Text(
                trip.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.share_outlined, color: Colors.white),
                  onPressed: () => _showExportOptions(context, provider, trip),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.settings_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () => _showTripSettings(context, provider, trip),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primary,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.secondary,
                  indicatorWeight: 4,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Plan'),
                    Tab(text: 'Expenses'),
                    Tab(text: 'Split'),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            OverviewTab(trip: trip),
            ItineraryTab(tripId: trip.id),
            ExpensesTab(trip: trip),
            SettlementsTab(tripId: trip.id),
          ],
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tabController,
        builder: (context, child) {
          if (_tabController.index == 1) {
            return FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Add Activity',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddItineraryScreen(trip: trip),
                ),
              ),
            );
          } else if (_tabController.index == 2) {
            return FloatingActionButton.extended(
              backgroundColor: AppColors.secondary,
              icon: const Icon(Icons.add_card, color: Colors.white),
              label: const Text(
                'Add Expense',
                style: TextStyle(color: Colors.white),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddExpenseScreen(trip: trip)),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _showExportOptions(
    BuildContext context,
    TripProvider provider,
    Trip trip,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Export Report', style: AppStyles.h2),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('Share PDF File'),
              onTap: () async {
                Navigator.pop(sheetContext);
                try {
                  await ReportService.sharePDFReport(
                    trip,
                    provider.expensesForTrip(trip.id),
                    itinerary: provider.itineraryForTrip(trip.id),
                  );
                } catch (e) {
                  if (context.mounted) {
                    AppUtils.showSnackBar(
                      context,
                      'Failed to share PDF: $e',
                      isError: true,
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_view, color: Colors.green),
              title: const Text('Share CSV File'),
              onTap: () async {
                Navigator.pop(sheetContext);
                try {
                  await ReportService.shareCSVReport(
                    trip,
                    provider.expensesForTrip(trip.id),
                    itinerary: provider.itineraryForTrip(trip.id),
                  );
                } catch (e) {
                  if (context.mounted) {
                    AppUtils.showSnackBar(
                      context,
                      'Failed to share CSV: $e',
                      isError: true,
                    );
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.text_snippet_outlined,
                color: Colors.blue,
              ),
              title: const Text('Share Details'),
              onTap: () async {
                Navigator.pop(sheetContext);
                try {
                  await ReportService.shareTripSummary(
                    widget.trip,
                    provider.expensesForTrip(widget.trip.id),
                  );
                } catch (e) {
                  if (context.mounted) {
                    AppUtils.showSnackBar(
                      context,
                      'Failed to share summary: $e',
                      isError: true,
                    );
                  }
                }
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showTripSettings(
    BuildContext context,
    TripProvider provider,
    Trip trip,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Trip Settings', style: AppStyles.h2),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Trip Details'),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddTripScreen(trip: trip)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                'Delete Trip',
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                _confirmDelete(context, provider);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, TripProvider provider) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Trip?'),
        content: const Text(
          'All expenses and plans will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pop(context);
              provider.deleteTrip(widget.trip.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
