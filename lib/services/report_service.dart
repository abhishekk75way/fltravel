import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import '../models/trip.dart';
import '../models/expense.dart';
import '../models/trip_item.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:flutter/foundation.dart';

class ReportService {
  static Future<pw.Document> generatePDF(
    Trip trip,
    List<Expense> expenses, {
    List<TripItem>? itinerary,
  }) async {
    final fontData = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final fontBoldData = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");

    final pdf = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.ttf(fontData),
        bold: pw.Font.ttf(fontBoldData),
      ),
    );

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(level: 0, text: 'Trip Report: ${trip.name}'),
              pw.Text('Destination: ${trip.destination}'),
              pw.Text(
                'Duration: ${DateFormat('MMM d, yyyy').format(trip.startDate)} - ${DateFormat('MMM d, yyyy').format(trip.endDate)}',
              ),
              pw.SizedBox(height: 20),
              pw.Header(level: 1, text: 'Expense Summary'),
              pw.TableHelper.fromTextArray(
                headers: ['Date', 'Category', 'Amount', 'Paid By'],
                data: expenses
                    .map(
                      (e) => [
                        DateFormat('yyyy-MM-dd').format(e.date),
                        e.category,
                        '${trip.currency} ${e.amount.toStringAsFixed(2)}',
                        e.paidBy,
                      ],
                    )
                    .toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'Total Spent: ${trip.currency} ${expenses.fold(0.0, (sum, e) => sum + e.amount).toStringAsFixed(2)}',
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              pw.Text(
                'Budget: ${trip.currency} ${trip.budget.toStringAsFixed(2)}',
                style: pw.TextStyle(fontSize: 14),
              ),
            ],
          );
        },
      ),
    );

    if (itinerary != null && itinerary.isNotEmpty) {
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Header(level: 1, text: 'Trip Itinerary'),
                pw.TableHelper.fromTextArray(
                  headers: ['Date', 'Time', 'Activity', 'Location'],
                  data: itinerary
                      .map(
                        (i) => [
                          DateFormat('MMM d, yyyy').format(i.date),
                          i.time,
                          i.title,
                          i.location,
                        ],
                      )
                      .toList(),
                ),
              ],
            );
          },
        ),
      );
    }
    return pdf;
  }

  static Future<void> sharePDFReport(
    Trip trip,
    List<Expense> expenses, {
    List<TripItem>? itinerary,
  }) async {
    try {
      final pdf = await generatePDF(trip, expenses, itinerary: itinerary);
      final output = await getTemporaryDirectory();
      final file = File(
        "${output.path}/trip_report_${trip.name.replaceAll(' ', '_')}.pdf",
      );
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'PDF Report for ${trip.name}');
    } catch (e) {
      debugPrint('Error sharing PDF report: $e');
      rethrow;
    }
  }

  static Future<void> printReport(
    Trip trip,
    List<Expense> expenses, {
    List<TripItem>? itinerary,
  }) async {
    try {
      final pdf = await generatePDF(trip, expenses, itinerary: itinerary);
      await Printing.layoutPdf(
        onLayout: (format) async => await pdf.save(),
        name: 'Report_${trip.name}',
      );
    } catch (e) {
      debugPrint('Error printing report: $e');
      rethrow;
    }
  }

  static Future<void> shareCSVReport(
    Trip trip,
    List<Expense> expenses, {
    List<TripItem>? itinerary,
  }) async {
    try {
      List<List<dynamic>> rows = [];
      rows.add(['--- EXPENSE SUMMARY ---']);
      rows.add(['Date', 'Category', 'Amount', 'Currency', 'Paid By']);
      for (var e in expenses) {
        rows.add([
          DateFormat('yyyy-MM-dd').format(e.date),
          e.category,
          e.amount.toStringAsFixed(2),
          trip.currency,
          e.paidBy,
        ]);
      }

      if (itinerary != null && itinerary.isNotEmpty) {
        rows.add([]);
        rows.add(['--- TRIP ITINERARY ---']);
        rows.add(['Date', 'Time', 'Event', 'Location', 'Notes']);
        for (var item in itinerary) {
          rows.add([
            DateFormat('yyyy-MM-dd').format(item.date),
            item.time,
            item.title,
            item.location,
            item.details,
          ]);
        }
      }

      String csvData = const ListToCsvConverter().convert(rows);
      final output = await getTemporaryDirectory();
      final file = File(
        "${output.path}/trip_report_${trip.name.replaceAll(' ', '_')}.csv",
      );
      await file.writeAsString(csvData);

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'CSV Export for ${trip.name}');
    } catch (e) {
      debugPrint('Error sharing CSV report: $e');
      rethrow;
    }
  }

  static Future<void> printCSV(
    Trip trip,
    List<Expense> expenses, {
    List<TripItem>? itinerary,
  }) async {
    try {
      final pdf = await generatePDF(trip, expenses, itinerary: itinerary);
      await Printing.layoutPdf(
        onLayout: (format) async => await pdf.save(),
        name: 'Report_${trip.name}',
      );
    } catch (e) {
      debugPrint('Error printing CSV report: $e');
      rethrow;
    }
  }

  static Future<void> shareTripSummary(
    Trip trip,
    List<Expense> expenses,
  ) async {
    try {
      final totalSpent = expenses.fold(0.0, (sum, e) => sum + e.amount);
      final summary =
          '''
Trip Summary: ${trip.name}
Destination: ${trip.destination}
Dates: ${DateFormat('MMM d').format(trip.startDate)} - ${DateFormat('MMM d, y').format(trip.endDate)}

Total Budget: ${trip.currency} ${trip.budget}
Total Spent: ${trip.currency} ${totalSpent.toStringAsFixed(2)}
Remaining: ${trip.currency} ${(trip.budget - totalSpent).toStringAsFixed(2)}

Participants: ${trip.participants.join(', ')}

Generated via Travel Expense App.
''';
      await Share.share(summary, subject: 'Trip Summary: ${trip.name}');
    } catch (e) {
      debugPrint('Error sharing trip summary: $e');
      rethrow;
    }
  }
}
