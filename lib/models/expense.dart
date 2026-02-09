import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 1)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String tripId;

  @HiveField(2)
  String category;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String? receiptPath;

  @HiveField(6)
  String paidBy;

  @HiveField(7)
  Map<String, double> splitWith;

  Expense({
    required this.id,
    required this.tripId,
    required this.category,
    required this.amount,
    required this.date,
    this.receiptPath,
    required this.paidBy,
    required this.splitWith,
  });
}
