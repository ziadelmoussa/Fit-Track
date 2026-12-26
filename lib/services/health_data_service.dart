import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HealthSummary {
  final String displayName;
  final String email;

  final int todayWaterMl;
  final int waterGoalMl;

  final int weeklyWorkoutCount;
  final int weeklyWorkoutGoal;

  final double? currentWeightKg;
  final double weightGoalKg;

  final int wellnessScore;
  final String wellnessStatus;

  final int steps;
  final int heartRate;
  final int calories;
  final int activeMinutes;
  final double sleepHours;

  HealthSummary({
    required this.displayName,
    required this.email,
    required this.todayWaterMl,
    required this.waterGoalMl,
    required this.weeklyWorkoutCount,
    required this.weeklyWorkoutGoal,
    required this.currentWeightKg,
    required this.weightGoalKg,
    required this.wellnessScore,
    required this.wellnessStatus,
    required this.steps,
    required this.heartRate,
    required this.calories,
    required this.activeMinutes,
    required this.sleepHours,
  });

  int get remainingWaterMl {
    final remaining = waterGoalMl - todayWaterMl;
    return remaining < 0 ? 0 : remaining;
  }

  double get waterProgress {
    if (waterGoalMl <= 0) return 0;
    return (todayWaterMl / waterGoalMl).clamp(0.0, 1.0);
  }

  double get workoutProgress {
    if (weeklyWorkoutGoal <= 0) return 0;
    return (weeklyWorkoutCount / weeklyWorkoutGoal).clamp(0.0, 1.0);
  }

  double get stepsProgress {
    return (steps / 10000).clamp(0.0, 1.0);
  }

  double get sleepProgress {
    return (sleepHours / 8).clamp(0.0, 1.0);
  }
}

class HealthDataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User get _user {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("No authenticated user found");
    }
    return user;
  }

  DocumentReference<Map<String, dynamic>> get _userRef {
    return _db.collection('users').doc(_user.uid);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isThisWeek(DateTime date) {
    final now = DateTime.now();
    final startOfWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return date.isAfter(startOfWeek.subtract(const Duration(seconds: 1)));
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is num) return value.toInt();
    return 0;
  }

  double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return 0.0;
  }

  Timestamp? _timestamp(dynamic value) {
    if (value is Timestamp) return value;
    return null;
  }

  Future<void> ensureUserProfile({
    String? displayName,
    required String email,
  }) async {
    final user = _user;
    final doc = await _userRef.get();

    final fallbackName = displayName?.trim().isNotEmpty == true
        ? displayName!.trim()
        : user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : email.split('@').first;

    if (!doc.exists) {
      await _userRef.set({
        'displayName': fallbackName,
        'email': email.trim(),
        'waterGoalMl': 2500,
        'weeklyWorkoutGoal': 5,
        'weightGoalKg': 78.0,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });
    } else {
      final data = doc.data() ?? {};
      await _userRef.set({
        'displayName': data['displayName'] ?? fallbackName,
        'email': email.trim(),
        'waterGoalMl': data['waterGoalMl'] ?? 2500,
        'weeklyWorkoutGoal': data['weeklyWorkoutGoal'] ?? 5,
        'weightGoalKg': data['weightGoalKg'] ?? 78.0,
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));
    }
  }

  Future<void> updateProfile({
    required String displayName,
    required int waterGoalMl,
    required int weeklyWorkoutGoal,
    required double weightGoalKg,
  }) async {
    await _user.updateDisplayName(displayName.trim());

    await _userRef.set({
      'displayName': displayName.trim(),
      'email': _user.email ?? '',
      'waterGoalMl': waterGoalMl,
      'weeklyWorkoutGoal': weeklyWorkoutGoal,
      'weightGoalKg': weightGoalKg,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  Future<HealthSummary> getSummary() async {
    final user = _user;

    await ensureUserProfile(
      email: user.email ?? '',
      displayName: user.displayName,
    );

    final profileDoc = await _userRef.get();
    final profile = profileDoc.data() ?? {};

    final displayName =
        (profile['displayName'] ?? user.displayName ?? 'FitTrack User')
            .toString();
    final email = (profile['email'] ?? user.email ?? '').toString();

    final waterGoalMl = _toInt(profile['waterGoalMl'] ?? 2500);
    final weeklyWorkoutGoal = _toInt(profile['weeklyWorkoutGoal'] ?? 5);
    final weightGoalKg = _toDouble(profile['weightGoalKg'] ?? 78.0);

    final waterSnapshot = await _userRef.collection('water_logs').get();
    int todayWaterMl = 0;

    for (final doc in waterSnapshot.docs) {
      final data = doc.data();
      final ts = _timestamp(data['createdAt']);
      if (ts != null && _isSameDay(ts.toDate(), DateTime.now())) {
        todayWaterMl += _toInt(data['amount']);
      }
    }

    final workoutSnapshot = await _userRef.collection('workout_logs').get();
    int weeklyWorkoutCount = 0;

    for (final doc in workoutSnapshot.docs) {
      final data = doc.data();
      final ts = _timestamp(data['createdAt']);
      if (ts != null && _isThisWeek(ts.toDate())) {
        weeklyWorkoutCount++;
      }
    }

    final weightSnapshot = await _userRef
        .collection('weight_logs')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    double? currentWeightKg;
    if (weightSnapshot.docs.isNotEmpty) {
      currentWeightKg = _toDouble(weightSnapshot.docs.first.data()['weight']);
    }

    final watchSnapshot = await _userRef
        .collection('smartwatch_data')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    int steps = 0;
    int heartRate = 0;
    int calories = 0;
    int activeMinutes = 0;
    double sleepHours = 0;

    if (watchSnapshot.docs.isNotEmpty) {
      final watch = watchSnapshot.docs.first.data();
      steps = _toInt(watch['steps']);
      heartRate = _toInt(watch['heartRate']);
      calories = _toInt(watch['calories']);
      activeMinutes = _toInt(watch['activeMinutes']);
      sleepHours = _toDouble(watch['sleepHours']);
    }

    final waterProgress =
        waterGoalMl <= 0 ? 0.0 : (todayWaterMl / waterGoalMl).clamp(0.0, 1.0);
    final workoutProgress = weeklyWorkoutGoal <= 0
        ? 0.0
        : (weeklyWorkoutCount / weeklyWorkoutGoal).clamp(0.0, 1.0);
    final stepsProgress = (steps / 10000).clamp(0.0, 1.0);
    final sleepProgress = (sleepHours / 8).clamp(0.0, 1.0);

    final wellnessScore = ((waterProgress * 30) +
            (workoutProgress * 20) +
            (stepsProgress * 25) +
            (sleepProgress * 25))
        .round()
        .clamp(0, 100);

    String wellnessStatus;
    if (wellnessScore >= 85) {
      wellnessStatus = "Excellent";
    } else if (wellnessScore >= 70) {
      wellnessStatus = "Strong";
    } else if (wellnessScore >= 50) {
      wellnessStatus = "Improving";
    } else {
      wellnessStatus = "Needs Attention";
    }

    return HealthSummary(
      displayName: displayName,
      email: email,
      todayWaterMl: todayWaterMl,
      waterGoalMl: waterGoalMl,
      weeklyWorkoutCount: weeklyWorkoutCount,
      weeklyWorkoutGoal: weeklyWorkoutGoal,
      currentWeightKg: currentWeightKg,
      weightGoalKg: weightGoalKg,
      wellnessScore: wellnessScore,
      wellnessStatus: wellnessStatus,
      steps: steps,
      heartRate: heartRate,
      calories: calories,
      activeMinutes: activeMinutes,
      sleepHours: sleepHours,
    );
  }
}