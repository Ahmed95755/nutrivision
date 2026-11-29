
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/home_data.dart';

class HomeService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<HomeData> getHomeData() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No user is currently logged in.');
    }

    final uid = user.uid;

    final userDoc = await _firestore
        .collection('users')
        .doc(uid)
        .get();

    final userData = userDoc.data() ?? {};

    final now = DateTime.now();

    final startOfDay = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startOfTomorrow = startOfDay.add(
      const Duration(days: 1),
    );

    final mealsSnapshot = await _firestore
        .collection('meals')
        .where('userId', isEqualTo: uid)
        .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
        )
        .where(
          'createdAt',
          isLessThan: Timestamp.fromDate(startOfTomorrow),
        )
        .get();

    final meals = mealsSnapshot.docs.map((doc) {
      final data = doc.data();

      return MealData(
        foodName: data['foodName']?.toString() ?? 'Unknown food',
        mealType: data['mealType']?.toString() ?? 'other',
        calories: (data['calories'] as num?)?.round() ?? 0,
      );
    }).toList();

    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    int totalCalories = 0;

    for (final doc in mealsSnapshot.docs) {
      final data = doc.data();

      totalCalories += (data['calories'] as num?)?.round() ?? 0;
      totalProtein += (data['protein'] as num?)?.toDouble() ?? 0;
      totalCarbs += (data['carbs'] as num?)?.toDouble() ?? 0;
      totalFat += (data['fat'] as num?)?.toDouble() ?? 0;
    }

    return HomeData(
      userName: userData['name']?.toString() ?? 'User',
      caloriesConsumed: totalCalories,
      dailyCalorieGoal:
          (userData['dailyCalorieGoal'] as num?)?.round() ?? 2000,
      proteinConsumed: totalProtein,
      proteinGoal:
          (userData['proteinGoal'] as num?)?.toDouble() ?? 80,
      carbsConsumed: totalCarbs,
      carbsGoal:
          (userData['carbsGoal'] as num?)?.toDouble() ?? 250,
      fatConsumed: totalFat,
      fatGoal:
          (userData['fatGoal'] as num?)?.toDouble() ?? 65,
      meals: meals,
    );
  }
}

