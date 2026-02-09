import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 4)
class User extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String email;

  @HiveField(2)
  String name;

  @HiveField(3)
  String passwordHash;

  @HiveField(4)
  DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.passwordHash,
    required this.createdAt,
  });
}
