import 'package:hive/hive.dart';

part 'participant.g.dart';

@HiveType(typeId: 3)
class Participant extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  Participant({required this.id, required this.name});
}
