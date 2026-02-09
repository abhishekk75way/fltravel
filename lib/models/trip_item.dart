import 'package:hive/hive.dart';

part 'trip_item.g.dart';

@HiveType(typeId: 2)
class TripItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String tripId;

  @HiveField(2)
  String title;

  @HiveField(3)
  DateTime date;

  @HiveField(4)
  String time;

  @HiveField(5)
  String location;

  @HiveField(6)
  String details;

  TripItem({
    required this.id,
    required this.tripId,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.details,
  });
}
