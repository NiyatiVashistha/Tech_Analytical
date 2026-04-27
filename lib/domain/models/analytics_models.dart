class PieChartData {
  final String label;
  final int count;
  PieChartData(this.label, this.count);
}

class BarChartData {
  final String category;
  final int value;
  BarChartData(this.category, this.value);
}

class LeaderboardEntry {
  final String rollNo;
  final int totalEvents;
  final int firstRanks;
  final int runnerUps;
  final int score;

  LeaderboardEntry({
    required this.rollNo,
    required this.totalEvents,
    required this.firstRanks,
    required this.runnerUps,
  }) : score = (firstRanks * 10) + (runnerUps * 5) + (totalEvents * 1); // Scientific deterministic scoring
}

class AnalyticsSummary {
  final int totalParticipations;
  final int firstRankCount;
  final int runnerUpCount;
  final int detainedCount;

  AnalyticsSummary({
    required this.totalParticipations,
    required this.firstRankCount,
    required this.runnerUpCount,
    required this.detainedCount,
  });
}
