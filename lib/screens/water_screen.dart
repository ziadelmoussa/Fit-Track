import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  final waterController = TextEditingController();
  final firestoreService = FirestoreService();

  bool isLoading = false;

  Future<void> saveWaterLog() async {
    final amount = int.tryParse(waterController.text.trim());

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid water amount")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await firestoreService.addWaterLog(amount);
      waterController.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Water intake saved")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> deleteWaterLog(String docId) async {
    await firestoreService.deleteWaterLog(docId);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Water log deleted")),
    );
  }

  void openEditSheet(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final amountController =
        TextEditingController(text: (data['amount'] ?? 0).toString());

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
                "Edit Water Log",
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Water amount (ml)",
                  prefixIcon: Icon(Icons.water_drop_rounded),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final newAmount =
                        int.tryParse(amountController.text.trim());

                    if (newAmount == null || newAmount <= 0) return;

                    await firestoreService.updateWaterLog(doc.id, newAmount);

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
                    await deleteWaterLog(doc.id);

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
    waterController.dispose();
    super.dispose();
  }

  Widget waterLogCard(DocumentSnapshot doc, int index) {
    final data = doc.data() as Map<String, dynamic>;
    final amount = data['amount'] ?? 0;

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
          await deleteWaterLog(doc.id);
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
                  color: Colors.blueAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "$amount ml",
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
    const dailyGoal = 2500;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Water Intake")),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getWaterLogs(),
        builder: (context, snapshot) {
          int totalWater = 0;

          if (snapshot.hasData) {
            final now = DateTime.now();

            for (final doc in snapshot.data!.docs) {
              final data = doc.data() as Map<String, dynamic>;
              final ts = data['createdAt'];

              if (ts is Timestamp) {
                final date = ts.toDate();
                if (date.year == now.year &&
                    date.month == now.month &&
                    date.day == now.day) {
                  totalWater += (data['amount'] ?? 0) as int;
                }
              }
            }
          }

          final progress = (totalWater / dailyGoal).clamp(0.0, 1.0);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFF06B6D4)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Hydration",
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      "$totalWater ml",
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 44,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      "Goal: 2500 ml",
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
                controller: waterController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Add water intake (ml)",
                  prefixIcon: Icon(Icons.water_drop_rounded),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : saveWaterLog,
                  icon: const Icon(Icons.add_rounded),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : const Text("Add Water"),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Recent Logs",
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
                  "No water logs yet.",
                  style: TextStyle(color: AppTheme.textSecondary),
                )
              else
                ...snapshot.data!.docs.asMap().entries.map(
                      (entry) => waterLogCard(entry.value, entry.key),
                    ),
            ],
          );
        },
      ),
    );
  }
}