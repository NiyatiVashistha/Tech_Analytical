import 'package:isar/isar.dart';
import 'package:path_provider/package_provider.dart'; // We actually used path_provider: ^2.1.2 in pubspec
import 'package:path_provider/path_provider.dart';

import '../../domain/models/user_model.dart';
import '../../domain/models/event_model.dart';
import '../../domain/models/participation_model.dart';
import '../../domain/models/leave_request_model.dart';

class IsarDatabase {
  late Isar isar;
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;
    
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [
        UserModelSchema,
        EventModelSchema,
        ParticipationModelSchema,
        LeaveRequestModelSchema,
      ],
      directory: dir.path,
    );
    _isInitialized = true;
  }

  // --- Users ---
  Future<int> insertUser(UserModel user) async {
    return await isar.writeTxn(() async {
      return await isar.userModels.put(user);
    });
  }

  Future<UserModel?> getUserByRollNo(String rollNo) async {
    return await isar.userModels.where().rollNoEqualTo(rollNo).findFirst();
  }

  // --- Events ---
  Future<int> insertEvent(EventModel event) async {
    return await isar.writeTxn(() async {
      return await isar.eventModels.put(event);
    });
  }

  Future<EventModel?> getEventById(int id) async {
    return await isar.eventModels.get(id);
  }

  Future<List<EventModel>> getAllEvents() async {
    return await isar.eventModels.where().findAll();
  }

  // --- Participations ---
  Future<int> insertParticipation(ParticipationModel participation) async {
    return await isar.writeTxn(() async {
      return await isar.participationModels.put(participation);
    });
  }

  Future<List<ParticipationModel>> getAllParticipations() async {
    return await isar.participationModels.where().findAll();
  }

  // --- Leave Requests ---
  Future<int> insertLeaveRequest(LeaveRequestModel request) async {
    return await isar.writeTxn(() async {
      return await isar.leaveRequestModels.put(request);
    });
  }

  Future<List<LeaveRequestModel>> getRequestsByStatus(LeaveRequestStatus status) async {
    return await isar.leaveRequestModels.where().statusEqualTo(status).findAll();
  }
}
