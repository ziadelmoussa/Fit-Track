import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';

class HealthAlertsScreen extends StatelessWidget {
  const HealthAlertsScreen({super.key});

  Widget alertCard(String title, String message, IconData icon, Color color) {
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
      appBar: AppBar(title: const Text("Health Alerts")),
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
                      Color(0xFFEF4444),
                      Color(0xFFF59E0B),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.notifications_active_rounded, color: Colors.black, size: 42),
                    SizedBox(height: 16),
                    Text(
                      "Health Alerts",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Important reminders based on your progress",
                      style: TextStyle(color: Colors.black87, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              alertCard(
                "Hydration",
                s.remainingWaterMl == 0
                    ? "Daily water goal completed."
                    : "You still need ${s.remainingWaterMl} ml of water today.",
                s.remainingWaterMl == 0
                    ? Icons.check_circle_rounded
                    : Icons.warning_rounded,
                s.remainingWaterMl == 0 ? AppTheme.primary : AppTheme.accent,
              ),
              alertCard(
                "Activity",
                s.steps >= 8000
                    ? "Your activity level is good today."
                    : "Your step count is low. Try a short walk.",
                s.steps >= 8000
                    ? Icons.check_circle_rounded
                    : Icons.directions_walk_rounded,
                s.steps >= 8000 ? AppTheme.primary : Colors.orangeAccent,
              ),
              alertCard(
                "Sleep",
                s.sleepHours >= 7
                    ? "Your sleep duration supports recovery."
                    : "Sleep is below target. Aim for at least 7 hours.",
                Icons.bedtime_rounded,
                s.sleepHours >= 7 ? AppTheme.primary : Colors.purpleAccent,
              ),
              alertCard(
                "Workout Goal",
                s.weeklyWorkoutCount >= s.weeklyWorkoutGoal
                    ? "Weekly workout goal completed."
                    : "You need ${s.weeklyWorkoutGoal - s.weeklyWorkoutCount} more workouts this week.",
                Icons.fitness_center_rounded,
                AppTheme.primary,
              ),
            ],
          );
        },
      ),
    );
  }
}