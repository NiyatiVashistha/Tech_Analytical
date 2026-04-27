import 'package:isar/isar.dart';
import 'enums.dart';

part 'user_model.g.dart';

@collection
class UserModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String rollNo; // Unique identifier for login & analytics linking

  late String name;

  @Index()
  late String course;

  @Index()
  late String semester;

  @enumerated
  late UserRole role;

  late String email;
  late String passwordHash; // In a production system, use external Auth. Kept for demo.
}
