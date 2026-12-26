import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final weightController = TextEditingController();
  final firestoreService = FirestoreService();

  bool isLoading = false;

  Future<void> saveWeight() async {
    final weight = double.tryParse(weightController.text.trim());

    if (weight == null || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid weight")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await firestoreService.addWeightLog(weight);
      weightController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Weight saved")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> deleteWeightLog(String docId) async {
    await firestoreService.deleteWeightLog(docId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Weight log deleted")),
    );
  }

  void openEditSheet(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final weight = (data['weight'] ?? 0).toDouble();

    final editWeightController =
        TextEditingController(text: weight.toStringAsFixed(1));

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
                "Edit Weight Log",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: editWeightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Weight (kg)",
                  prefixIcon: Icon(Icons.monitor_weight_rounded),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final newWeight =
                        double.tryParse(editWeightController.text.trim());

                    if (newWeight == null || newWeight <= 0) return;

                    await firestoreService.updateWeightLog(doc.id, newWeight);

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
                    await deleteWeightLog(doc.id);

                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  icon: const Icon(Icons.delete_rounded),
                  label: const Text("Delete Log"),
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
    weightController.dispose();
    super.dispose();
  }

  Widget weightCard(DocumentSnapshot doc, int index) {
    final data = doc.data() as Map<String, dynamic>;
    final weight = (data['weight'] ?? 0).toDouble();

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
          await deleteWeightLog(doc.id);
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
                  color: Colors.purpleAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.monitor_weight_rounded,
                  color: Colors.purpleAccent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "${weight.toStringAsFixed(1)} kg",
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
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
    const goalWeight = 78.0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Weight Tracking")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getWeightLogs(),
        builder: (context, snapshot) {
          double? latestWeight;

          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            final data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
            latestWeight = (data['weight'] ?? 0).toDouble();
          }

          final progress = latestWeight == null
              ? 0.0
              : latestWeight <= goalWeight
                  ? 1.0
                  : (goalWeight / latestWeight).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFA855F7), Color(0xFF6366F1)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Current Weight",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      latestWeight == null
                          ? "-- kg"
                          : "${latestWeight.toStringAsFixed(1)} kg",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Goal: 78.0 kg",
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
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Enter weight (kg)",
                  prefixIcon: Icon(Icons.monitor_weight_rounded),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : saveWeight,
                  icon: const Icon(Icons.add_rounded),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("Save Weight"),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Weight History",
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
                  "No weight entries yet.",
                  style: TextStyle(color: AppTheme.textSecondary),
                )
              else
                ...snapshot.data!.docs.asMap().entries.map(
                      (entry) => weightCard(entry.value, entry.key),
                    ),
            ],
          );
        },
      ),
    );
  }
}