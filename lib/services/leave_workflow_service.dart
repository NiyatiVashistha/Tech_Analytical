import '../../domain/models/enums.dart';
import '../../domain/models/leave_request_model.dart';
import '../../domain/models/participation_model.dart';
import '../../data/local/isar_db.dart';

class LeaveWorkflowService {
  final IsarDatabase db;

  LeaveWorkflowService(this.db);

  // Called by Student
  Future<void> submitRequest(LeaveRequestModel req) async {
    // Validation: prevent same student submitting multiple requests for same event
    if (req.eventId != null) {
      final existingReq = await db.isar.leaveRequestModels
          .where()
          .studentRollNoEqualTo(req.studentRollNo)
          .filter()
          .eventIdEqualTo(req.eventId)
          .findFirst();
      
      if (existingReq != null) {
        throw Exception("Request for this event already exists.");
      }
    }

    req.createdAt = DateTime.now();
    req.status = LeaveRequestStatus.pending;
    await db.insertLeaveRequest(req);
  }

  // Called by Admin/HOD
  Future<void> approveRequest(int requestId) async {
    await db.isar.writeTxn(() async {
      final req = await db.isar.leaveRequestModels.get(requestId);
      if (req == null) throw Exception("Request not found");
      if (req.status != LeaveRequestStatus.pending) throw Exception("Request is not pending.");

      req.status = LeaveRequestStatus.approved;
      req.updatedAt = DateTime.now();
      await db.isar.leaveRequestModels.put(req);

      // System must convert the approved request into a Core Analytics Participation record.
      // E.g., if it's Mode 1 (eventId != null):
      if (req.eventId != null) {
        final event = await db.getEventById(req.eventId!);
        if (event == null) throw Exception("Event not found");

        final user = await db.getUserByRollNo(req.studentRollNo);
        if (user == null) throw Exception("User not found");

        final part = ParticipationModel()
          ..studentRollNo = req.studentRollNo
          ..eventId = req.eventId!
          ..result = ResultType.none // Updates later when results are out
          ..isTeam = req.participationType == ParticipationType.team
          ..isDetained = false // Default
          ..noOfDays = event.endDate.difference(event.startDate).inDays + 1
          ..date = event.startDate
          ..course = user.course
          ..semester = user.semester
          ..datasetYear = event.datasetYear;
          
        await db.isar.participationModels.put(part);
      } else {
        // Mode 2: Handle manual event data creation and participation 
        // Read JSON req.manualEventData -> Insert Event -> Insert Participation
      }
    });
  }

  Future<void> rejectRequest(int requestId) async {
    await db.isar.writeTxn(() async {
      final req = await db.isar.leaveRequestModels.get(requestId);
      if (req != null) {
        req.status = LeaveRequestStatus.rejected;
        req.updatedAt = DateTime.now();
        await db.isar.leaveRequestModels.put(req);
      }
    });
  }
}
