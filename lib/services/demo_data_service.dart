import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DemoDataService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get userId => _auth.currentUser!.uid;

  Future<void> generateDemoData() async {
    final random = Random();
    final now = DateTime.now();
    final userRef = _db.collection('users').doc(userId);

    await userRef.set({
      'waterGoalMl': 2500,
      'weeklyWorkoutGoal': 5,
      'weightGoalKg': 78.0,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    for (int i = 0; i < 8; i++) {
      await userRef.collection('water_logs').add({
        'amount': 250 + random.nextInt(550),
        'createdAt': Timestamp.fromDate(now.subtract(Duration(hours: i * 2))),
      });
    }

    final workouts = [
      'Morning Cardio',
      'Upper Body Strength',
      'Leg Day',
      'Evening Walk',
      'Cycling',
      'Core Training',
    ];

    for (int i = 0; i < 6; i++) {
      await userRef.collection('workout_logs').add({
        'name': workouts[i % workouts.length],
        'duration': 25 + random.nextInt(45),
        'notes': 'Generated demo workout',
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: i))),
      });
    }

    final weights = [82.5, 82.0, 81.7, 81.3, 80.9];

    for (int i = 0; i < weights.length; i++) {
      await userRef.collection('weight_logs').add({
        'weight': weights[i],
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: i * 3))),
      });
    }

    for (int i = 0; i < 7; i++) {
      await userRef.collection('smartwatch_data').add({
        'steps': 6500 + random.nextInt(5500),
        'heartRate': 68 + random.nextInt(32),
        'calories': 320 + random.nextInt(480),
        'activeMinutes': 30 + random.nextInt(65),
        'sleepHours': 6.0 + random.nextDouble() * 2.3,
        'createdAt': Timestamp.fromDate(now.subtract(Duration(days: i))),
      });
    }
  }
}