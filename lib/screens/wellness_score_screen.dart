import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class WellnessScoreScreen extends StatelessWidget {
  const WellnessScoreScreen({super.key});

  Widget factor(String title, String value, IconData icon, Color color) {
    return ModernMetricCard(
      title: title,
      value: value,
      icon: icon,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = HealthDataService();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text("Wellness Score"),
      ),
      body: FutureBuilder<HealthSummary>(
        future: service.getSummary(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final s = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              WellnessHeroCard(
                score: s.wellnessScore,
                status: s.wellnessStatus,
              ),

              const ModernSectionTitle(title: "Score Factors"),

              factor(
                "Water Goal",
                "${s.todayWaterMl} / ${s.waterGoalMl} ml",
                Icons.water_drop,
                Colors.blueAccent,
              ),
              factor(
                "Workout Goal",
                "${s.weeklyWorkoutCount} / ${s.weeklyWorkoutGoal} workouts",
                Icons.fitness_center,
                AppTheme.primary,
              ),
              factor(
                "Daily Steps",
                "${s.steps} steps",
                Icons.directions_walk,
                Colors.cyanAccent,
              ),
              factor(
                "Sleep",
                "${s.sleepHours.toStringAsFixed(1)} hours",
                Icons.bedtime,
                Colors.purpleAccent,
              ),
            ],
          );
        },
      ),
    );
  }
}