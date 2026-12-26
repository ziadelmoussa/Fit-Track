import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  final nameController = TextEditingController();
  final durationController = TextEditingController();
  final notesController = TextEditingController();

  final firestoreService = FirestoreService();
  bool isLoading = false;

  Future<void> saveWorkout() async {
    final name = nameController.text.trim();
    final duration = int.tryParse(durationController.text.trim());
    final notes = notesController.text.trim();

    if (name.isEmpty || duration == null || duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid workout")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await firestoreService.addWorkoutLog(name, duration, notes);

      nameController.clear();
      durationController.clear();
      notesController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Workout saved")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> deleteWorkoutLog(String docId) async {
    await firestoreService.deleteWorkoutLog(docId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Workout deleted")),
    );
  }

  void openEditSheet(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    final editNameController =
        TextEditingController(text: (data['name'] ?? '').toString());
    final editDurationController =
        TextEditingController(text: (data['duration'] ?? 0).toString());
    final editNotesController =
        TextEditingController(text: (data['notes'] ?? '').toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 26,
          ),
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
              const SizedBox(height: 22),
              const Text(
                "Edit Workout",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: editNameController,
                decoration: const InputDecoration(
                  labelText: "Workout name",
                  prefixIcon: Icon(Icons.fitness_center_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: editDurationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Duration in minutes",
                  prefixIcon: Icon(Icons.timer_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: editNotesController,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final name = editNameController.text.trim();
                    final duration =
                        int.tryParse(editDurationController.text.trim());
                    final notes = editNotesController.text.trim();

                    if (name.isEmpty || duration == null || duration <= 0) {
                      return;
                    }

                    await firestoreService.updateWorkoutLog(
                      doc.id,
                      name,
                      duration,
                      notes,
                    );

                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text("Save Changes"),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await deleteWorkoutLog(doc.id);

                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.delete_rounded),
                  label: const Text("Delete Workout"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    durationController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Widget workoutCard(DocumentSnapshot doc, int index) {
    final data = doc.data() as Map<String, dynamic>;
    final name = data['name'] ?? "Workout";
    final duration = data['duration'] ?? 0;
    final notes = data['notes'] ?? "";

    return ScrollReveal(
      index: index,
      child: Dismissible(
        key: ValueKey(doc.id),
        direction: DismissDirection.endToStart,
        background: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.only(right: 24),
          alignment: Alignment.centerRight,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(Icons.delete_rounded, color: Colors.white),
        ),
        confirmDismiss: (_) async {
          await deleteWorkoutLog(doc.id);
          return true;
        },
        child: AnimatedTapCard(
          onTap: () => openEditSheet(doc),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "$name\n$duration minutes${notes.toString().isNotEmpty ? " • $notes" : ""}",
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    height: 1.4,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.tune_rounded, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const weeklyGoal = 5;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Workout Tracking")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getWorkoutLogs(),
        builder: (context, snapshot) {
          final workoutCount = snapshot.hasData ? snapshot.data!.docs.length : 0;
          final progress = (workoutCount / weeklyGoal).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Weekly Workout Goal",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "$workoutCount / $weeklyGoal",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Workout sessions completed",
                      style: TextStyle(color: Colors.black87, fontSize: 16),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        color: Colors.black,
                        backgroundColor: Colors.black.withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Workout name",
                  prefixIcon: Icon(Icons.fitness_center_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Duration in minutes",
                  prefixIcon: Icon(Icons.timer_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: const InputDecoration(
                  labelText: "Notes",
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : saveWorkout,
                  icon: const Icon(Icons.add_rounded),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("Save Workout"),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Recent Workouts",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Tap to edit. Swipe left to delete.",
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                const Text(
                  "No workouts logged yet.",
                  style: TextStyle(color: AppTheme.textSecondary),
                )
              else
                ...snapshot.data!.docs.asMap().entries.map(
                      (entry) => workoutCard(entry.value, entry.key),
                    ),
            ],
          );
        },
      ),
    );
  }
}