import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/health_data_service.dart';
import '../services/demo_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = HealthDataService();

  final _nameController = TextEditingController();
  final _waterGoalController = TextEditingController();
  final _workoutGoalController = TextEditingController();
  final _weightGoalController = TextEditingController();

  bool _isSaving = false;
  bool _isGenerating = false;
  bool _loaded = false;

  Future<void> _loadProfile() async {
    if (_loaded) return;

    final summary = await _service.getSummary();

    _nameController.text = summary.displayName;
    _waterGoalController.text = summary.waterGoalMl.toString();
    _workoutGoalController.text = summary.weeklyWorkoutGoal.toString();
    _weightGoalController.text = summary.weightGoalKg.toStringAsFixed(1);

    _loaded = true;
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final waterGoal = int.tryParse(_waterGoalController.text.trim());
    final workoutGoal = int.tryParse(_workoutGoalController.text.trim());
    final weightGoal = double.tryParse(_weightGoalController.text.trim());

    if (name.isEmpty ||
        waterGoal == null ||
        workoutGoal == null ||
        weightGoal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid profile values")),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _service.updateProfile(
        displayName: name,
        waterGoalMl: waterGoal,
        weeklyWorkoutGoal: workoutGoal,
        weightGoalKg: weightGoal,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated")),
      );

      setState(() {});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _generateDemoData() async {
    setState(() => _isGenerating = true);

    try {
      await DemoDataService().generateDemoData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Demo data generated successfully")),
      );

      setState(() {});
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating demo data: $e")),
      );
    }

    if (mounted) setState(() => _isGenerating = false);
  }

  Future<void> _logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _waterGoalController.dispose();
    _workoutGoalController.dispose();
    _weightGoalController.dispose();
    super.dispose();
  }

  Widget goalField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  Widget profileStat(String title, String value, IconData icon, Color color) {
    return AnimatedTapCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: SizedBox(
        height: 86,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileStatsGrid(HealthSummary summary) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900 ? 4 : 2;
        const spacing = 12.0;
        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: profileStat(
                "Water Goal",
                "${summary.waterGoalMl} ml",
                Icons.water_drop_rounded,
                Colors.blueAccent,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: profileStat(
                "Workout Goal",
                "${summary.weeklyWorkoutGoal}/week",
                Icons.fitness_center_rounded,
                AppTheme.primary,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: profileStat(
                "Weight Goal",
                "${summary.weightGoalKg.toStringAsFixed(1)} kg",
                Icons.monitor_weight_rounded,
                Colors.purpleAccent,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: profileStat(
                "Wellness",
                "${summary.wellnessScore}/100",
                Icons.health_and_safety_rounded,
                AppTheme.accent,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget actionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool loading = false,
    bool outlined = false,
  }) {
    if (outlined) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.redAccent,
            side: const BorderSide(color: Colors.redAccent),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: loading
            ? const CircularProgressIndicator(color: Colors.black)
            : Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isSaving || _isGenerating;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Profile")),
      body: FutureBuilder(
        future: _loadProfile(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: AppTheme.textPrimary),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return FutureBuilder<HealthSummary>(
            future: _service.getSummary(),
            builder: (context, profileSnapshot) {
              if (!profileSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final summary = profileSnapshot.data!;

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                children: [
                  ScrollReveal(
                    index: 0,
                    child: Container(
                      padding: const EdgeInsets.all(24),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 34,
                            backgroundColor: Colors.black,
                            child: Icon(
                              Icons.person_rounded,
                              color: AppTheme.primary,
                              size: 38,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            summary.displayName,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            summary.email,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ScrollReveal(
                    index: 1,
                    child: profileStatsGrid(summary),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    "Edit Goals",
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  goalField(
                    "Display Name",
                    _nameController,
                    Icons.person_rounded,
                  ),
                  goalField(
                    "Daily Water Goal (ml)",
                    _waterGoalController,
                    Icons.water_drop_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  goalField(
                    "Weekly Workout Goal",
                    _workoutGoalController,
                    Icons.fitness_center_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  goalField(
                    "Weight Goal (kg)",
                    _weightGoalController,
                    Icons.monitor_weight_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 10),
                  actionButton(
                    label: "Save Profile",
                    icon: Icons.save_rounded,
                    onPressed: busy ? null : _saveProfile,
                    loading: _isSaving,
                  ),
                  const SizedBox(height: 14),
                  actionButton(
                    label: "Generate Demo Data",
                    icon: Icons.auto_awesome_rounded,
                    onPressed: busy ? null : _generateDemoData,
                    loading: _isGenerating,
                  ),
                  const SizedBox(height: 14),
                  actionButton(
                    label: "Logout",
                    icon: Icons.logout_rounded,
                    onPressed: busy ? null : _logout,
                    outlined: true,
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}