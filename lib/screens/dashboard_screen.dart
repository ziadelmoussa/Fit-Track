import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

import 'achievements_screen.dart';
import 'ai_assistant_screen.dart';
import 'health_alerts_screen.dart';
import 'health_insights_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'smartwatch_screen.dart';
import 'water_screen.dart';
import 'weight_screen.dart';
import 'wellness_score_screen.dart';
import 'workout_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = HealthDataService();
  int _refreshKey = 0;

  Future<void> _openScreen(Widget screen) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, secondaryAnimation) => screen,
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0.04),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: child,
            ),
          );
        },
      ),
    );

    if (mounted) {
      setState(() => _refreshKey++);
    }
  }

  String _greeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  String _dateText() {
    final now = DateTime.now();

    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];

    return "${months[now.month - 1]} ${now.day}, ${now.year}";
  }

  void _showQuickActions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        Widget quickTile({
          required String title,
          required String subtitle,
          required IconData icon,
          required Color color,
          required VoidCallback onTap,
        }) {
          return AnimatedTapCard(
            onTap: onTap,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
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
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textSecondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Quick Add",
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                quickTile(
                  title: "Add Water",
                  subtitle: "Log hydration quickly",
                  icon: Icons.water_drop_rounded,
                  color: Colors.blueAccent,
                  onTap: () {
                    Navigator.pop(context);
                    _openScreen(const WaterScreen());
                  },
                ),
                quickTile(
                  title: "Add Workout",
                  subtitle: "Save a workout session",
                  icon: Icons.fitness_center_rounded,
                  color: AppTheme.primary,
                  onTap: () {
                    Navigator.pop(context);
                    _openScreen(const WorkoutScreen());
                  },
                ),
                quickTile(
                  title: "Add Weight",
                  subtitle: "Update weight progress",
                  icon: Icons.monitor_weight_rounded,
                  color: Colors.purpleAccent,
                  onTap: () {
                    Navigator.pop(context);
                    _openScreen(const WeightScreen());
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFakeNotification(HealthSummary summary) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppTheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Row(
          children: [
            const Icon(
              Icons.notifications_active_rounded,
              color: AppTheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                summary.remainingWaterMl == 0
                    ? "Great job! You completed your hydration goal today."
                    : "Reminder: drink ${summary.remainingWaterMl} ml more water today.",
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.black,
        onPressed: _showQuickActions,
        child: const Icon(Icons.add_rounded),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => setState(() => _refreshKey++),
          child: FutureBuilder<HealthSummary>(
            key: ValueKey(_refreshKey),
            future: _service.getSummary(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      "Could not load dashboard: ${snapshot.error}",
                      style: const TextStyle(color: AppTheme.textPrimary),
                    ),
                  ],
                );
              }

              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final summary = snapshot.data!;
              final weightText = summary.currentWeightKg == null
                  ? "--"
                  : "${summary.currentWeightKg!.toStringAsFixed(1)}";

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
                children: [
                  ScrollReveal(
                    index: 0,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${_greeting()} 👋",
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                summary.displayName,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _dateText(),
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedTapCard(
                          onTap: () => _showFakeNotification(summary),
                          padding: const EdgeInsets.all(15),
                          child: const Icon(
                            Icons.notifications_active_rounded,
                            color: AppTheme.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        AnimatedTapCard(
                          onTap: () => _openScreen(const ProfileScreen()),
                          padding: const EdgeInsets.all(15),
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  ScrollReveal(
                    index: 1,
                    child: GestureDetector(
                      onTap: () => _openScreen(const WellnessScoreScreen()),
                      child: WellnessHeroCard(
                        score: summary.wellnessScore,
                        status: summary.wellnessStatus,
                      ),
                    ),
                  ),
                  const ModernSectionTitle(title: "Today’s Rings"),
                  ScrollReveal(
                    index: 2,
                    child: Row(
                      children: [
                        GoalRing(
                          label: "Water",
                          value: summary.waterProgress,
                          icon: Icons.water_drop_rounded,
                          color: Colors.blueAccent,
                        ),
                        const SizedBox(width: 10),
                        GoalRing(
                          label: "Workout",
                          value: summary.workoutProgress,
                          icon: Icons.fitness_center_rounded,
                          color: AppTheme.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  ScrollReveal(
                    index: 3,
                    child: Row(
                      children: [
                        GoalRing(
                          label: "Steps",
                          value: summary.stepsProgress,
                          icon: Icons.directions_walk_rounded,
                          color: Colors.cyanAccent,
                        ),
                        const SizedBox(width: 10),
                        GoalRing(
                          label: "Sleep",
                          value: summary.sleepProgress,
                          icon: Icons.bedtime_rounded,
                          color: Colors.purpleAccent,
                        ),
                      ],
                    ),
                  ),
                  const ModernSectionTitle(title: "Today’s Summary"),
                  ScrollReveal(
                    index: 4,
                    child: Row(
                      children: [
                        MiniStatCard(
                          value: "${summary.calories}",
                          label: "kcal",
                          icon: Icons.local_fire_department_rounded,
                          color: AppTheme.accent,
                        ),
                        const SizedBox(width: 12),
                        MiniStatCard(
                          value: "${summary.steps}",
                          label: "steps",
                          icon: Icons.directions_walk_rounded,
                          color: Colors.cyanAccent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ScrollReveal(
                    index: 5,
                    child: Row(
                      children: [
                        MiniStatCard(
                          value: "${summary.todayWaterMl}",
                          label: "water ml",
                          icon: Icons.water_drop_rounded,
                          color: Colors.blueAccent,
                        ),
                        const SizedBox(width: 12),
                        MiniStatCard(
                          value: "$weightText kg",
                          label: "weight",
                          icon: Icons.monitor_weight_rounded,
                          color: Colors.purpleAccent,
                        ),
                      ],
                    ),
                  ),
                  const ModernSectionTitle(title: "Health Journey Timeline"),
                  ScrollReveal(
                    index: 6,
                    child: TimelineItem(
                      title: "Water Progress",
                      subtitle:
                          "${summary.todayWaterMl}/${summary.waterGoalMl} ml logged today",
                      icon: Icons.water_drop_rounded,
                      color: Colors.blueAccent,
                    ),
                  ),
                  ScrollReveal(
                    index: 7,
                    child: TimelineItem(
                      title: "Workout Progress",
                      subtitle:
                          "${summary.weeklyWorkoutCount}/${summary.weeklyWorkoutGoal} workouts this week",
                      icon: Icons.fitness_center_rounded,
                      color: AppTheme.primary,
                    ),
                  ),
                  ScrollReveal(
                    index: 8,
                    child: TimelineItem(
                      title: "Smartwatch Sync",
                      subtitle:
                          "${summary.steps} steps • ${summary.calories} kcal • ${summary.sleepHours.toStringAsFixed(1)}h sleep",
                      icon: Icons.watch_rounded,
                      color: Colors.cyanAccent,
                    ),
                  ),
                  const ModernSectionTitle(title: "Smart Wellness"),
                  ModernFeatureTile(
                    title: "Progress Analytics",
                    subtitle: "Charts, goal progress, and wellness tips",
                    icon: Icons.bar_chart_rounded,
                    color: AppTheme.secondary,
                    onTap: () => _openScreen(const ProgressScreen()),
                  ),
                  ModernFeatureTile(
                    title: "Smartwatch Sync",
                    subtitle: "Simulated wearable health data integration",
                    icon: Icons.watch_rounded,
                    color: Colors.cyanAccent,
                    onTap: () => _openScreen(const SmartwatchScreen()),
                  ),
                  ModernFeatureTile(
                    title: "AI Wellness Assistant",
                    subtitle: "Ask questions about your health data",
                    icon: Icons.smart_toy_rounded,
                    color: Colors.tealAccent,
                    onTap: () => _openScreen(const AIAssistantScreen()),
                  ),
                  ModernFeatureTile(
                    title: "Health Insights",
                    subtitle: "Personalized recommendations from your data",
                    icon: Icons.psychology_rounded,
                    color: Colors.orangeAccent,
                    onTap: () => _openScreen(const HealthInsightsScreen()),
                  ),
                  ModernFeatureTile(
                    title: "Achievements",
                    subtitle: "Badges and milestones for healthy habits",
                    icon: Icons.emoji_events_rounded,
                    color: AppTheme.accent,
                    onTap: () => _openScreen(const AchievementsScreen()),
                  ),
                  ModernFeatureTile(
                    title: "Health Alerts",
                    subtitle: "Warnings and reminders based on your progress",
                    icon: Icons.notifications_active_rounded,
                    color: Colors.redAccent,
                    onTap: () => _openScreen(const HealthAlertsScreen()),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}