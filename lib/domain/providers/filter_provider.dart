import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/enums.dart';

class AnalyticsFilters {
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> selectedCourses;
  final List<String> selectedSemesters;
  final List<ResultType> selectedResults;
  final bool? isTeam;
  final bool? isDetained;
  final int? datasetYear;

  const AnalyticsFilters({
    this.startDate,
    this.endDate,
    this.selectedCourses = const [],
    this.selectedSemesters = const [],
    this.selectedResults = const [],
    this.isTeam,
    this.isDetained,
    this.datasetYear,
  });

  AnalyticsFilters copyWith({
    DateTime? startDate,
    DateTime? endDate,
    List<String>? selectedCourses,
    List<String>? selectedSemesters,
    List<ResultType>? selectedResults,
    bool? isTeam,
    bool? isDetained,
    int? datasetYear,
  }) {
    return AnalyticsFilters(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      selectedCourses: selectedCourses ?? this.selectedCourses,
      selectedSemesters: selectedSemesters ?? this.selectedSemesters,
      selectedResults: selectedResults ?? this.selectedResults,
      isTeam: isTeam ?? this.isTeam,
      isDetained: isDetained ?? this.isDetained,
      datasetYear: datasetYear ?? this.datasetYear,
    );
  }
}

// Global Filter State Provider
final analyticsFilterProvider = StateProvider<AnalyticsFilters>((ref) => const AnalyticsFilters());
