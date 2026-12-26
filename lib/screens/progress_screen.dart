import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class ProgressScreen extends StatefulWidget {
  final bool showBackButton;

  const ProgressScreen({
    super.key,
    this.showBackButton = true,
  });

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final service = HealthDataService();
  int refreshKey = 0;

  Widget tipCard(HealthSummary s) {
    String tip;

    if (s.remainingWaterMl > 0) {
      tip =
          "Drink ${s.remainingWaterMl} ml more water today to complete your hydration goal.";
    } else if (s.steps < 8000) {
      tip = "A short walk could improve your steps score and wellness rating.";
    } else if (s.sleepHours < 7) {
      tip = "Try to sleep at least 7 hours tonight to improve recovery.";
    } else {
      tip =
          "Your health data looks strong today. Keep maintaining this routine.";
    }

    return AnimatedTapCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppTheme.primary,
            child: Icon(Icons.lightbulb_rounded, color: Colors.black),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget progressCard(String label, double value, IconData icon, Color color) {
    final safeValue = value.clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 700),
      tween: Tween(begin: 0, end: safeValue),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return AnimatedTapCard(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(icon, color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    "${(animatedValue * 100).toStringAsFixed(0)}%",
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: animatedValue,
                  minHeight: 10,
                  color: color,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget chartCard(HealthSummary s) {
    return AnimatedTapCard(
      padding: const EdgeInsets.all(18),
      child: SizedBox(
        height: 250,
        child: BarChart(
          BarChartData(
            maxY: 100,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.white.withValues(alpha: 0.06),
                  strokeWidth: 1,
                );
              },
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const labels = ["Water", "Workout", "Steps", "Sleep"];
                    final index = value.toInt();

                    if (index < 0 || index >= labels.length) {
                      return const SizedBox();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        labels[index],
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              BarChartGroupData(x: 0, barRods: [
                BarChartRodData(
                  toY: s.waterProgress * 100,
                  color: Colors.blueAccent,
                  width: 18,
                  borderRadius: BorderRadius.circular(10),
                ),
              ]),
              BarChartGroupData(x: 1, barRods: [
                BarChartRodData(
                  toY: s.workoutProgress * 100,
                  color: AppTheme.primary,
                  width: 18,
                  borderRadius: BorderRadius.circular(10),
                ),
              ]),
              BarChartGroupData(x: 2, barRods: [
                BarChartRodData(
                  toY: s.stepsProgress * 100,
                  color: Colors.cyanAccent,
                  width: 18,
                  borderRadius: BorderRadius.circular(10),
                ),
              ]),
              BarChartGroupData(x: 3, barRods: [
                BarChartRodData(
                  toY: s.sleepProgress * 100,
                  color: Colors.purpleAccent,
                  width: 18,
                  borderRadius: BorderRadius.circular(10),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: const Text("Progress Analytics"),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => refreshKey++),
        child: FutureBuilder<HealthSummary>(
          key: ValueKey(refreshKey),
          future: service.getSummary(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    "Error: ${snapshot.error}",
                    style: const TextStyle(color: AppTheme.textPrimary),
                  ),
                ],
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final s = snapshot.data!;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ScrollReveal(
                  index: 0,
                  child: WellnessHeroCard(
                    score: s.wellnessScore,
                    status: s.wellnessStatus,
                  ),
                ),
                const ModernSectionTitle(title: "AI Wellness Tip"),
                ScrollReveal(index: 1, child: tipCard(s)),
                const ModernSectionTitle(title: "Visual Analytics"),
                ScrollReveal(index: 2, child: chartCard(s)),
                const ModernSectionTitle(title: "Goal Completion"),
                ScrollReveal(
                  index: 3,
                  child: progressCard(
                    "Water Intake",
                    s.waterProgress,
                    Icons.water_drop_rounded,
                    Colors.blueAccent,
                  ),
                ),
                ScrollReveal(
                  index: 4,
                  child: progressCard(
                    "Workout Completion",
                    s.workoutProgress,
                    Icons.fitness_center_rounded,
                    AppTheme.primary,
                  ),
                ),
                ScrollReveal(
                  index: 5,
                  child: progressCard(
                    "Steps Goal",
                    s.stepsProgress,
                    Icons.directions_walk_rounded,
                    Colors.cyanAccent,
                  ),
                ),
                ScrollReveal(
                  index: 6,
                  child: progressCard(
                    "Sleep Goal",
                    s.sleepProgress,
                    Icons.bedtime_rounded,
                    Colors.purpleAccent,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}