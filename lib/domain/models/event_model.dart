import 'package:isar/isar.dart';
import 'enums.dart';

part 'event_model.g.dart';

@collection
class EventModel {
  Id id = Isar.autoIncrement;

  @Index(caseSensitive: false)
  late String name;

  late String venue;

  late DateTime startDate;
  
  late DateTime endDate;

  late String category;
  
  String? officialLink;

  @enumerated
  late EventStatus status;

  @Index()
  late bool isPublished;

  @Index()
  late int datasetYear; // Useful for grouping by year
}
