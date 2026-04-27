import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/filter_provider.dart';
import '../../domain/models/analytics_models.dart';
import '../../data/local/isar_db.dart';
import '../../services/analytics_engine.dart';
import '../../main.dart'; // To access global isarDb for now

// The Engine Provider
final analyticsEngineProvider = Provider<AnalyticsEngine>((ref) {
  // In a full DI setup, this would be injected cleanly.
  return AnalyticsEngine(isarDb);
});

// The UI state Provider for the Summary
final analyticsSummaryProvider = FutureProvider<AnalyticsSummary>((ref) async {
  final filters = ref.watch(analyticsFilterProvider);
  final engine = ref.watch(analyticsEngineProvider);
  return await engine.getSummary(filters);
});

// The UI state Provider for Course Distribution
final courseDistributionProvider = FutureProvider<List<BarChartData>>((ref) async {
  final filters = ref.watch(analyticsFilterProvider);
  final engine = ref.watch(analyticsEngineProvider);
  return await engine.getCourseDistribution(filters);
});

// Result Distribution
final resultDistributionProvider = FutureProvider<List<PieChartData>>((ref) async {
  final filters = ref.watch(analyticsFilterProvider);
  final engine = ref.watch(analyticsEngineProvider);
  return await engine.getResultDistribution(filters);
});
