import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_widgets.dart';

class SmartwatchScreen extends StatefulWidget {
  const SmartwatchScreen({super.key});

  @override
  State<SmartwatchScreen> createState() => _SmartwatchScreenState();
}

class _SmartwatchScreenState extends State<SmartwatchScreen> {
  final firestoreService = FirestoreService();

  int steps = 7842;
  int heartRate = 82;
  int calories = 420;
  int activeMinutes = 55;
  double sleepHours = 7.3;

  bool isSaving = false;
  String syncStatus = "Ready to sync";

  Future<void> syncWatchData() async {
    final random = Random();

    setState(() {
      isSaving = true;
      syncStatus = "Connecting to FitTrack Smart Band...";
    });

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() => syncStatus = "Reading health sensors...");

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() {
      steps = 5000 + random.nextInt(7000);
      heartRate = 65 + random.nextInt(45);
      calories = 250 + random.nextInt(500);
      activeMinutes = 25 + random.nextInt(75);
      sleepHours = 5.5 + random.nextDouble() * 3;
      syncStatus = "Uploading data to Firebase...";
    });

    await Future.delayed(const Duration(milliseconds: 700));

    try {
      await firestoreService.saveSmartwatchData(
        steps: steps,
        heartRate: heartRate,
        calories: calories,
        activeMinutes: activeMinutes,
        sleepHours: sleepHours,
      );

      if (!mounted) return;

      setState(() => syncStatus = "Sync completed successfully");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Smartwatch data synced")),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => syncStatus = "Sync failed");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) setState(() => isSaving = false);
  }

  Future<void> deleteSync(String docId) async {
    try {
      await firestoreService.deleteSmartwatchData(docId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Smartwatch sync deleted")),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting sync: $e")),
      );
    }
  }

  Widget metric(String title, String value, IconData icon, Color color) {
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
              textAlign: TextAlign.center,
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

  Widget metricsGrid() {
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
              child: metric(
                "Steps",
                "$steps",
                Icons.directions_walk_rounded,
                Colors.cyanAccent,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: metric(
                "Heart Rate",
                "$heartRate BPM",
                Icons.favorite_rounded,
                Colors.redAccent,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: metric(
                "Calories",
                "$calories kcal",
                Icons.local_fire_department_rounded,
                AppTheme.accent,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: metric(
                "Sleep",
                "${sleepHours.toStringAsFixed(1)}h",
                Icons.bedtime_rounded,
                Colors.purpleAccent,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget historyCard(DocumentSnapshot doc, int index) {
    final data = doc.data() as Map<String, dynamic>;

    final steps = data['steps'] ?? 0;
    final heartRate = data['heartRate'] ?? 0;
    final calories = data['calories'] ?? 0;
    final activeMinutes = data['activeMinutes'] ?? 0;
    final sleep = (data['sleepHours'] ?? 0).toDouble();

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
          await deleteSync(doc.id);
          return true;
        },
        child: AnimatedTapCard(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.cyanAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.watch_rounded, color: Colors.cyanAccent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  "$steps steps • $heartRate BPM\n$calories kcal • $activeMinutes min • ${sleep.toStringAsFixed(1)}h sleep",
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
              const Icon(
                Icons.swipe_left_rounded,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text("Smartwatch Sync")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ScrollReveal(
            index: 0,
            child: Container(
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF06B6D4),
                    Color(0xFF22C55E),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(34),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyanAccent.withValues(alpha: 0.20),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.watch_rounded, color: Colors.black, size: 48),
                  const SizedBox(height: 18),
                  const Text(
                    "FitTrack Smart Band",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    syncStatus,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isSaving) ...[
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const LinearProgressIndicator(
                        minHeight: 10,
                        color: Colors.black,
                        backgroundColor: Colors.black26,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ScrollReveal(
            index: 1,
            child: metricsGrid(),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : syncWatchData,
              icon: const Icon(Icons.sync_rounded),
              label: Text(isSaving ? "Syncing..." : "Sync Watch Data"),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "Sync History",
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Swipe left on a sync record to delete it.",
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: firestoreService.getSmartwatchData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return const Text(
                  "Could not load sync history",
                  style: TextStyle(color: AppTheme.textSecondary),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return AnimatedTapCard(
                  padding: const EdgeInsets.all(22),
                  child: const Text(
                    "No smartwatch syncs yet.",
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                );
              }

              return Column(
                children: snapshot.data!.docs.asMap().entries.map(
                      (entry) => historyCard(entry.value, entry.key),
                    ).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}