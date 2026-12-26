import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get userId => _auth.currentUser!.uid;

  Future<void> addWaterLog(int amount) async {
    await _db.collection('users').doc(userId).collection('water_logs').add({
      'amount': amount,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getWaterLogs() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('water_logs')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateWaterLog(String docId, int amount) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('water_logs')
        .doc(docId)
        .update({
      'amount': amount,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteWaterLog(String docId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('water_logs')
        .doc(docId)
        .delete();
  }

  Future<void> addWorkoutLog(String name, int duration, String notes) async {
    await _db.collection('users').doc(userId).collection('workout_logs').add({
      'name': name,
      'duration': duration,
      'notes': notes,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getWorkoutLogs() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('workout_logs')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateWorkoutLog(
    String docId,
    String name,
    int duration,
    String notes,
  ) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('workout_logs')
        .doc(docId)
        .update({
      'name': name,
      'duration': duration,
      'notes': notes,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteWorkoutLog(String docId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('workout_logs')
        .doc(docId)
        .delete();
  }

  Future<void> addWeightLog(double weight) async {
    await _db.collection('users').doc(userId).collection('weight_logs').add({
      'weight': weight,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getWeightLogs() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('weight_logs')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> updateWeightLog(String docId, double weight) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('weight_logs')
        .doc(docId)
        .update({
      'weight': weight,
      'updatedAt': Timestamp.now(),
    });
  }

  Future<void> deleteWeightLog(String docId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('weight_logs')
        .doc(docId)
        .delete();
  }

  Future<void> saveSmartwatchData({
    required int steps,
    required int heartRate,
    required int calories,
    required int activeMinutes,
    required double sleepHours,
  }) async {
    await _db.collection('users').doc(userId).collection('smartwatch_data').add({
      'steps': steps,
      'heartRate': heartRate,
      'calories': calories,
      'activeMinutes': activeMinutes,
      'sleepHours': sleepHours,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getSmartwatchData() {
    return _db
        .collection('users')
        .doc(userId)
        .collection('smartwatch_data')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> deleteSmartwatchData(String docId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('smartwatch_data')
        .doc(docId)
        .delete();
  }
}