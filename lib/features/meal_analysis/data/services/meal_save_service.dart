import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/meal_analysis_model.dart';
import '../models/meal_record_model.dart';

class MealSaveException implements Exception {
  final String message;

  const MealSaveException(this.message);

  @override
  String toString() => message;
}

class MealSaveTarget {
  final String userId;
  final String mealId;

  const MealSaveTarget({required this.userId, required this.mealId});
}

class MealSaveService {
  // Confirm this project with the team before enabling live saves.
  final String expectedProjectId;

  const MealSaveService({this.expectedProjectId = 'nutrivision-d349c'});

  String _requireUser() {
    if (Firebase.apps.isEmpty) {
      throw const MealSaveException('Firebase is not configured yet.');
    }
    if (Firebase.app().options.projectId != expectedProjectId) {
      throw const MealSaveException(
        'Incorrect Firebase project configuration.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const MealSaveException('Please sign in before saving a meal.');
    }
    return user.uid;
  }

  // Generate one document ID per analyzed meal without writing to Firestore.
  MealSaveTarget createTarget() {
    final uid = _requireUser();
    final id = FirebaseFirestore.instance.collection('meals').doc().id;
    return MealSaveTarget(userId: uid, mealId: id);
  }

  Future<void> saveMeal({
    required MealSaveTarget target,
    required MealAnalysisModel analysis,
    required String mealType,
  }) async {
    final uid = _requireUser();
    if (uid != target.userId) {
      throw const MealSaveException('Account changed. Please analyze again.');
    }

    final record = MealRecordModel(
      userId: uid,
      analysis: analysis,
      mealType: mealType,
    );
    await _saveRecord(target, record.toMap());
  }

  Future<void> saveRecipe({
    required MealSaveTarget target,
    required RecipeMealRecordModel record,
  }) async {
    final uid = _requireUser();

    if (uid != target.userId || uid != record.userId) {
      throw const MealSaveException('Account changed. Please sign in again.');
    }

    await _saveRecord(target, record.toMap());
  }

  Future<void> _saveRecord(
    MealSaveTarget target,
    Map<String, dynamic> data,
  ) async {
    for (final key in ['quantity', 'calories', 'protein', 'carbs', 'fat']) {
      final value = data[key];
      if (value is! num || !value.isFinite || value < 0) {
        throw const MealSaveException('Invalid nutrition values.');
      }
    }
    if ((data['foodName'] as String).trim().isEmpty) {
      throw const MealSaveException('Meal name is missing.');
    }

    try {
      // A retry uses the same document ID instead of creating a duplicate.
      await FirebaseFirestore.instance
          .collection('meals')
          .doc(target.mealId)
          .set({...data, 'createdAt': FieldValue.serverTimestamp()});
    } on FirebaseException catch (error) {
      switch (error.code) {
        case 'permission-denied':
          throw const MealSaveException(
            'Saving is not permitted. Check Firestore rules.',
          );
        case 'unauthenticated':
          throw const MealSaveException('Please sign in again.');
        case 'unavailable':
        case 'deadline-exceeded':
          throw const MealSaveException('Database unavailable. Please retry.');
        default:
          throw const MealSaveException(
            'Unable to save meal. Please try again.',
          );
      }
    }
  }
}
