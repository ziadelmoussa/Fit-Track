import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';

class HealthInsightsScreen extends StatelessWidget {
  const HealthInsightsScreen({super.key});

  Widget insightCard(String title, String message, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = HealthDataService();

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Health Insights")),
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
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFF59E0B),
                      Color(0xFF22C55E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.psychology_rounded, color: Colors.black, size: 42),
                    SizedBox(height: 16),
                    Text(
                      "Smart Insights",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Personalized feedback from your health data",
                      style: TextStyle(color: Colors.black87, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              insightCard(
                "Hydration",
                s.remainingWaterMl == 0
                    ? "You reached your daily water goal. Keep maintaining this routine."
                    : "You still need ${s.remainingWaterMl} ml of water today to reach your hydration goal.",
                Icons.water_drop_rounded,
                Colors.blueAccent,
              ),
              insightCard(
                "Workout Progress",
                "You completed ${s.weeklyWorkoutCount}/${s.weeklyWorkoutGoal} workouts this week.",
                Icons.fitness_center_rounded,
                AppTheme.primary,
              ),
              insightCard(
                "Wearable Activity",
                "Your latest smartwatch sync recorded ${s.steps} steps, ${s.calories} kcal, and ${s.activeMinutes} active minutes.",
                Icons.watch_rounded,
                Colors.cyanAccent,
              ),
              insightCard(
                "Sleep Recovery",
                s.sleepHours >= 7
                    ? "Your sleep duration is healthy at ${s.sleepHours.toStringAsFixed(1)} hours."
                    : "Your sleep is below target. Try aiming for at least 7 hours.",
                Icons.bedtime_rounded,
                Colors.purpleAccent,
              ),
              insightCard(
                "Overall Wellness",
                "Your wellness score is ${s.wellnessScore}/100, rated as ${s.wellnessStatus}.",
                Icons.health_and_safety_rounded,
                AppTheme.accent,
              ),
            ],
          );
        },
      ),
    );
  }
}