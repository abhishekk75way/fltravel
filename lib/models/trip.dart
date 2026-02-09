import 'package:hive/hive.dart';

part 'trip.g.dart';

@HiveType(typeId: 0)
class Trip extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime startDate;

  @HiveField(3)
  DateTime endDate;

  @HiveField(4)
  double budget;

  @HiveField(5)
  String currency;

  @HiveField(6)
  String destination;

  @HiveField(7)
  List<String> participants;

  Trip({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.currency,
    required this.destination,
    required this.participants,
  });
}
