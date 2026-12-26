import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  Widget achievementCard(
    String title,
    String description,
    IconData icon,
    bool unlocked,
  ) {
    final color = unlocked ? AppTheme.accent : AppTheme.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: unlocked
              ? AppTheme.accent.withValues(alpha: 0.25)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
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
                  style: TextStyle(
                    color: unlocked
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
            color: color,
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
      appBar: AppBar(title: const Text("Achievements")),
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
                      Color(0xFFA855F7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.emoji_events_rounded, color: Colors.black, size: 42),
                    SizedBox(height: 16),
                    Text(
                      "Achievements",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Milestones that reward healthy consistency",
                      style: TextStyle(color: Colors.black87, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              achievementCard(
                "Hydration Starter",
                "Reach at least 50% of your daily water goal.",
                Icons.water_drop_rounded,
                s.waterProgress >= 0.5,
              ),
              achievementCard(
                "Workout Warrior",
                "Complete at least 3 workouts this week.",
                Icons.fitness_center_rounded,
                s.weeklyWorkoutCount >= 3,
              ),
              achievementCard(
                "10K Steps Club",
                "Reach 10,000 steps from smartwatch sync.",
                Icons.directions_walk_rounded,
                s.steps >= 10000,
              ),
              achievementCard(
                "Sleep Champion",
                "Reach at least 7 hours of sleep.",
                Icons.bedtime_rounded,
                s.sleepHours >= 7,
              ),
              achievementCard(
                "Wellness Pro",
                "Reach a wellness score of 80 or above.",
                Icons.health_and_safety_rounded,
                s.wellnessScore >= 80,
              ),
            ],
          );
        },
      ),
    );
  }
}
