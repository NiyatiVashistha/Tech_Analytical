import 'package:isar/isar.dart';
import '../../data/local/isar_db.dart';
import '../../domain/models/participation_model.dart';
import '../../domain/models/enums.dart';
import '../../domain/providers/filter_provider.dart';
import '../../domain/models/analytics_models.dart';

class AnalyticsEngine {
  final IsarDatabase db;

  AnalyticsEngine(this.db);

  // Core Query Builder combining global filters
  QueryBuilder<ParticipationModel, ParticipationModel, QAfterFilterCondition> _buildBaseQuery(AnalyticsFilters filters) {
    var query = db.isar.participationModels.where().filter().idGreaterThan(0);

    if (filters.startDate != null) {
      query = query.dateGreaterThan(filters.startDate!);
    }
    if (filters.endDate != null) {
      query = query.dateLessThan(filters.endDate!);
    }
    if (filters.selectedCourses.isNotEmpty) {
      query = query.anyOf(filters.selectedCourses, (q, String c) => q.courseEqualTo(c));
    }
    if (filters.selectedSemesters.isNotEmpty) {
      query = query.anyOf(filters.selectedSemesters, (q, String s) => q.semesterEqualTo(s));
    }
    if (filters.selectedResults.isNotEmpty) {
      query = query.anyOf(filters.selectedResults, (q, ResultType r) => q.resultEqualTo(r));
    }
    if (filters.isTeam != null) {
      query = query.isTeamEqualTo(filters.isTeam!);
    }
    if (filters.isDetained != null) {
      query = query.isDetainedEqualTo(filters.isDetained!);
    }
    if (filters.datasetYear != null) {
      query = query.datasetYearEqualTo(filters.datasetYear!);
    }
    
    return query;
  }

  // 1. Core Summary Metrics
  Future<AnalyticsSummary> getSummary(AnalyticsFilters filters) async {
    final query = _buildBaseQuery(filters);
    
    // In Isar, we can aggregate directly or fetch. Since we might need conditional counts:
    final total = await query.count();
    final firstRanks = await query.resultEqualTo(ResultType.firstRank).count();
    final runnerUps = await query.resultEqualTo(ResultType.runnerUp).count();
    final detained = await query.isDetainedEqualTo(true).count();

    return AnalyticsSummary(
      totalParticipations: total,
      firstRankCount: firstRanks,
      runnerUpCount: runnerUps,
      detainedCount: detained,
    );
  }

  // 2. Course-wise Distribution
  Future<List<BarChartData>> getCourseDistribution(AnalyticsFilters filters) async {
    final participations = await _buildBaseQuery(filters).findAll();
    
    final Map<String, int> counts = {};
    for (var p in participations) {
      counts[p.course] = (counts[p.course] ?? 0) + 1;
    }
    
    return counts.entries.map((e) => BarChartData(e.key, e.value)).toList();
  }

  // 3. Result Distribution
  Future<List<PieChartData>> getResultDistribution(AnalyticsFilters filters) async {
    final participations = await _buildBaseQuery(filters).findAll();
    
    final Map<ResultType, int> counts = {};
    for (var p in participations) {
      counts[p.result] = (counts[p.result] ?? 0) + 1;
    }
    
    return counts.entries.map((e) => PieChartData(e.key.name, e.value)).toList();
  }

  // 4. Deterministic Leaderboard
  Future<List<LeaderboardEntry>> getLeaderboard(AnalyticsFilters filters) async {
    final participations = await _buildBaseQuery(filters).findAll();
    
    final Map<String, LeaderboardEntry> board = {};
    
    for (var p in participations) {
      var current = board[p.studentRollNo] ?? LeaderboardEntry(
        rollNo: p.studentRollNo, totalEvents: 0, firstRanks: 0, runnerUps: 0
      );
      
      board[p.studentRollNo] = LeaderboardEntry(
        rollNo: p.studentRollNo,
        totalEvents: current.totalEvents + 1,
        firstRanks: current.firstRanks + (p.result == ResultType.firstRank ? 1 : 0),
        runnerUps: current.runnerUps + (p.result == ResultType.runnerUp ? 1 : 0),
      );
    }
    
    final sorted = board.values.toList();
    sorted.sort((a, b) => b.score.compareTo(a.score)); // Descending
    return sorted;
  }
}
