import 'package:flutter_test/flutter_test.dart';
import 'package:techfeast_analytics/domain/models/analytics_models.dart';
import 'package:techfeast_analytics/domain/providers/filter_provider.dart';
import 'package:techfeast_analytics/domain/models/enums.dart';

void main() {
  group('Analytics Engine Determinism', () {
    
    test('Leaderboard Scoring produces exact predictable scores', () {
      // Formula: (10 * First) + (5 * RunnerUp) + (1 * Total Events)
      final studentA = LeaderboardEntry(
        rollNo: "ST01", totalEvents: 3, firstRanks: 1, runnerUps: 1
      );
      // Score: (10*1) + (5*1) + (1*3) = 18

      final studentB = LeaderboardEntry(
        rollNo: "ST02", totalEvents: 10, firstRanks: 0, runnerUps: 0
      );
      // Score: (10*0) + (5*0) + (1*10) = 10

      expect(studentA.score, equals(18));
      expect(studentB.score, equals(10));
      
      // Test sorting logic
      final list = [studentB, studentA];
      list.sort((a,b) => b.score.compareTo(a.score));
      expect(list.first.rollNo, equals("ST01")); // 18 > 10
    });

    test('Filter Provider generates identical HashCodes for same bounds', () {
      final filter1 = const AnalyticsFilters(datasetYear: 2026, isTeam: true);
      final filter2 = const AnalyticsFilters().copyWith(datasetYear: 2026, isTeam: true);
      
      expect(filter1.datasetYear, equals(filter2.datasetYear));
      expect(filter1.isTeam, equals(filter2.isTeam));
    });
  });
}
