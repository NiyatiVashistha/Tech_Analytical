import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../widgets/metric_card.dart';
import '../providers/dashboard_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/analytics_models.dart';

class HODDashboardScreen extends ConsumerWidget {
  const HODDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the summary future
    final summaryAsync = ref.watch(analyticsSummaryProvider);

    return Scaffold(
      backgroundColor: Colors.transparent, // Background managed by Shell
      appBar: AppBar(
        title: const Text('Department Analytics Overview'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppTheme.primaryBlue,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            onPressed: () {
              // Open filter side sheet
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Key Performance Indicators",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue),
            ),
            const SizedBox(height: 24),
            
            // 1. Metric Cards Grid
            summaryAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error: $err'),
              data: (summary) => LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = constraints.maxWidth > 1200 ? 4 : (constraints.maxWidth > 800 ? 2 : 1);
                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.8,
                    children: [
                      PremiumMetricCard(
                        title: "Total Participations",
                        value: summary.totalParticipations.toString(),
                        icon: Icons.groups,
                        gradientColors: const [AppTheme.primaryBlue, Color(0xFF005b9f)],
                      ),
                      PremiumMetricCard(
                        title: "First Ranks (Gold)",
                        value: summary.firstRankCount.toString(),
                        icon: Icons.emoji_events,
                        gradientColors: const [Color(0xFFFFB300), Color(0xFFFFD54F)],
                      ),
                      PremiumMetricCard(
                        title: "Runner Ups (Green)",
                        value: summary.runnerUpCount.toString(),
                        icon: Icons.stars,
                        gradientColors: const [Color(0xFF43A047), Color(0xFF81C784)],
                      ),
                      PremiumMetricCard(
                        title: "Detained Alerts",
                        value: summary.detainedCount.toString(),
                        icon: Icons.warning_rounded,
                        gradientColors: const [Color(0xFFE53935), Color(0xFFEF5350)],
                      ),
                    ],
                  );
                },
              ),
            ),
            
            const SizedBox(height: 48),

            // 2. Charts Matrix
            LayoutBuilder(
              builder: (context, constraints) {
                bool isDesktop = constraints.maxWidth > 900;
                return Flex(
                  direction: isDesktop ? Axis.horizontal : Axis.vertical,
                  children: [
                    Expanded(flex: isDesktop ? 1 : 0, child: const _ResultDistributionChart()),
                    if (isDesktop) const SizedBox(width: 24) else const SizedBox(height: 24),
                    Expanded(flex: isDesktop ? 2 : 0, child: const _CourseDistributionChart()),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultDistributionChart extends ConsumerWidget {
  const _ResultDistributionChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distAsync = ref.watch(resultDistributionProvider);

    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5)),
        ],
      ),
      child: distAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Err: $err")),
        data: (data) {
          return SfCircularChart(
            title: const ChartTitle(text: 'Achievement Breakdown', textStyle: TextStyle(fontWeight: FontWeight.bold)),
            legend: const Legend(isVisible: true, overflowMode: LegendItemOverflowMode.wrap),
            tooltipBehavior: TooltipBehavior(enable: true, animationDuration: 150),
            series: <PieSeries<PieChartData, String>>[
              PieSeries<PieChartData, String>(
                dataSource: data,
                xValueMapper: (PieChartData data, _) => data.label,
                yValueMapper: (PieChartData data, _) => data.count,
                pointColorMapper: (PieChartData data, _) {
                  if (data.label == "firstRank") return AppTheme.firstRankGold;
                  if (data.label == "runnerUp") return AppTheme.runnerUpGreen;
                  return AppTheme.primaryBlue.withOpacity(0.5);
                },
                dataLabelSettings: const DataLabelSettings(isVisible: true, labelPosition: ChartDataLabelPosition.outside),
                animationDuration: 800,
              )
            ],
          );
        },
      ),
    );
  }
}

class _CourseDistributionChart extends ConsumerWidget {
  const _CourseDistributionChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distAsync = ref.watch(courseDistributionProvider);

    return Container(
      height: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 5)),
        ],
      ),
      child: distAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Err: $err")),
        data: (data) {
          return SfCartesianChart(
            title: const ChartTitle(text: 'Course-wise Participation', textStyle: TextStyle(fontWeight: FontWeight.bold)),
            primaryXAxis: const CategoryAxis(
              majorGridLines: MajorGridLines(width: 0),
            ),
            primaryYAxis: const NumericAxis(
              majorGridLines: MajorGridLines(width: 0.5, dashArray: <double>[5, 5]),
            ),
            tooltipBehavior: TooltipBehavior(enable: true),
            series: <ColumnSeries<BarChartData, String>>[
              ColumnSeries<BarChartData, String>(
                dataSource: data,
                xValueMapper: (BarChartData data, _) => data.category,
                yValueMapper: (BarChartData data, _) => data.value,
                color: AppTheme.primaryBlue,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                animationDuration: 800,
              )
            ],
          );
        },
      ),
    );
  }
}
