import 'package:isar/isar.dart';
import 'enums.dart';

part 'leave_request_model.g.dart';

@collection
class LeaveRequestModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String studentRollNo;

  @Index()
  int? eventId; // If null, means it's a Manual Event (Mode 2)

  // JSON representation of Manual Event Details if eventId is null
  String? manualEventData; 

  @enumerated
  late ParticipationType participationType;

  // Comma-separated or JSON list of team members' roll numbers
  String? teamDetails;

  @enumerated
  @Index()
  late LeaveRequestStatus status; // Pending, Approved, Rejected

  late DateTime createdAt;
  
  DateTime? updatedAt;
}
