import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class OnboardingData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int currentIndex = 0;

  final pages = const [
    OnboardingData(
      title: "Track Your Health",
      subtitle:
          "Log water, workouts, weight, and wellness habits in one modern dashboard.",
      icon: Icons.health_and_safety_rounded,
      color: AppTheme.primary,
    ),
    OnboardingData(
      title: "Sync Smartwatch Data",
      subtitle:
          "Simulate wearable data such as steps, calories, heart rate, active minutes, and sleep.",
      icon: Icons.watch_rounded,
      color: AppTheme.secondary,
    ),
    OnboardingData(
      title: "AI Wellness Insights",
      subtitle:
          "Use analytics, goal rings, health alerts, achievements, and AI guidance to improve daily habits.",
      icon: Icons.smart_toy_rounded,
      color: AppTheme.accent,
    ),
  ];

  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, secondaryAnimation) => const AuthGate(),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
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
  }

  void nextPage() {
    if (currentIndex == pages.length - 1) {
      finishOnboarding();
    } else {
      controller.nextPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget indicator(int index) {
    final active = currentIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: active ? 28 : 9,
      height: 9,
      decoration: BoxDecoration(
        color: active ? AppTheme.primary : Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }

  Widget onboardingPage(OnboardingData data, int index) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 36),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: finishOnboarding,
              child: const Text("Skip"),
            ),
          ),
          const Spacer(),
          ScrollReveal(
            index: index,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    data.color,
                    AppTheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: data.color.withValues(alpha: 0.32),
                    blurRadius: 42,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              child: Icon(
                data.icon,
                color: Colors.black,
                size: 88,
              ),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              data.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
                height: 1.55,
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = currentIndex == pages.length - 1;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() => currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return onboardingPage(pages[index], index);
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(pages.length, indicator),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: nextPage,
                    icon: Icon(
                      isLast
                          ? Icons.check_circle_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(isLast ? "Get Started" : "Next"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}