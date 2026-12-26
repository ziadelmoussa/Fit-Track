import 'package:flutter/material.dart';

import '../services/health_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({
    required this.text,
    required this.isUser,
  });
}

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final controller = TextEditingController();
  final service = HealthDataService();

  bool isThinking = false;

  final List<ChatMessage> messages = [
    ChatMessage(
      text:
          "Hi, I’m your FitTrack AI Assistant. Ask me about hydration, sleep, workouts, steps, weight, calories, or your wellness score.",
      isUser: false,
    ),
  ];

  Future<void> sendMessage([String? quickQuestion]) async {
    final question = quickQuestion ?? controller.text.trim();

    if (question.isEmpty || isThinking) return;

    setState(() {
      messages.add(ChatMessage(text: question, isUser: true));
      controller.clear();
      isThinking = true;
    });

    final summary = await service.getSummary();
    final lower = question.toLowerCase();

    String answer;

    if (lower.contains("water")) {
      answer = summary.remainingWaterMl == 0
          ? "You reached your hydration goal today. Great work maintaining your water intake."
          : "You have logged ${summary.todayWaterMl}/${summary.waterGoalMl} ml today. Drink ${summary.remainingWaterMl} ml more to complete your goal.";
    } else if (lower.contains("sleep")) {
      answer = summary.sleepHours >= 7
          ? "Your latest sleep duration is ${summary.sleepHours.toStringAsFixed(1)} hours, which supports good recovery."
          : "Your latest sleep duration is ${summary.sleepHours.toStringAsFixed(1)} hours. Try aiming for at least 7 hours for better recovery.";
    } else if (lower.contains("workout")) {
      answer =
          "You completed ${summary.weeklyWorkoutCount}/${summary.weeklyWorkoutGoal} workouts this week. Keep building consistency.";
    } else if (lower.contains("steps")) {
      answer =
          "Your latest smartwatch sync shows ${summary.steps} steps. ${summary.steps >= 8000 ? "Great activity level today." : "Try adding a short walk to improve your activity score."}";
    } else if (lower.contains("weight")) {
      answer = summary.currentWeightKg == null
          ? "You have not logged your weight yet. Add your first weight entry to track progress."
          : "Your latest weight is ${summary.currentWeightKg!.toStringAsFixed(1)} kg. Your goal is ${summary.weightGoalKg.toStringAsFixed(1)} kg.";
    } else if (lower.contains("calorie") || lower.contains("food")) {
      answer =
          "The calorie camera tracker is currently in prototype mode. In a future version, users could scan meals using the camera and receive estimated calories, macronutrients, and healthier meal suggestions.";
    } else if (lower.contains("score") || lower.contains("wellness")) {
      answer =
          "Your wellness score is ${summary.wellnessScore}/100, rated as ${summary.wellnessStatus}. This score is calculated from hydration, workouts, steps, and sleep.";
    } else {
      answer =
          "Based on your latest data, water progress is ${(summary.waterProgress * 100).toStringAsFixed(0)}%, workouts are ${summary.weeklyWorkoutCount}/${summary.weeklyWorkoutGoal}, steps are ${summary.steps}, sleep is ${summary.sleepHours.toStringAsFixed(1)}h, and wellness score is ${summary.wellnessScore}/100.";
    }

    await Future.delayed(const Duration(milliseconds: 650));

    if (!mounted) return;

    setState(() {
      messages.add(ChatMessage(text: answer, isUser: false));
      isThinking = false;
    });
  }

  void _showCameraPrototype() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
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
              const SizedBox(height: 24),
              Container(
                width: 86,
                height: 86,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primary, AppTheme.secondary],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.black,
                  size: 42,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                "AI Calorie Camera",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Prototype feature: scan a meal photo to estimate calories, nutrition, and healthier recommendations.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    sendMessage("Tell me about the calorie camera tracker");
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text("Simulate Analysis"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget chatBubble(ChatMessage message) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primary : AppTheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: Radius.circular(isUser ? 22 : 6),
            bottomRight: Radius.circular(isUser ? 6 : 22),
          ),
          border: isUser
              ? null
              : Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isUser ? Colors.black : AppTheme.textPrimary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget quickChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () => sendMessage(text),
      backgroundColor: AppTheme.surface,
      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      labelStyle: const TextStyle(color: AppTheme.textPrimary),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("AI Assistant")),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF22C55E),
                  Color(0xFF06B6D4),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.black,
                  size: 44,
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    "Ask FitTrack AI about your latest health data.",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _showCameraPrototype,
                  icon: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                quickChip("How is my water?"),
                const SizedBox(width: 8),
                quickChip("What is my score?"),
                const SizedBox(width: 8),
                quickChip("How is my sleep?"),
                const SizedBox(width: 8),
                quickChip("Calorie camera"),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ...messages.map(chatBubble),
                if (isThinking)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        "FitTrack AI is thinking...",
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      labelText: "Ask a question",
                      prefixIcon: Icon(Icons.chat_rounded),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedTapCard(
                  onTap: isThinking ? null : () => sendMessage(),
                  padding: const EdgeInsets.all(16),
                  color: AppTheme.primary,
                  child: const Icon(Icons.send_rounded, color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}