import 'package:isar/isar.dart';
import 'enums.dart';

part 'participation_model.g.dart';

@collection
class ParticipationModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String studentRollNo; // Denormalized ID for faster offline lookups without massive object graphs

  @Index()
  late int eventId; // Linked to EventModel's Id

  @enumerated
  @Index()
  late ResultType result;

  late bool isTeam;
  
  late bool isDetained;
  
  late int noOfDays;

  @Index()
  late DateTime date;

  // We denormalize course and semester for faster aggregation (so we don't have to join user table on charts)
  @Index()
  late String course;

  @Index()
  late String semester;

  @Index()
  late int datasetYear; 
}
