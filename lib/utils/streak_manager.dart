import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StreakManager {
  static const String keyTotalStreak = 'total_streak';
  static const String keyLastActiveDate = 'last_active_date';
  static const String keyAppOpenedToday = 'app_opened_today';
  static const String keyStepsAchievedToday = 'steps_achieved_today';
  static const String keyWorkoutDoneToday = 'workout_done_today';
  static const String keyDietAchievedToday = 'diet_achieved_today';
  static const String keyWorkoutPopupShownToday = 'workout_popup_shown_today';
  static const String keyWaterAchievedToday = 'water_achieved_today';

  static final ValueNotifier<int> streakNotifier = ValueNotifier<int>(0);

  // Initialize and check daily reset
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    streakNotifier.value = prefs.getInt(keyTotalStreak) ?? 0;

    final String todayDate = DateTime.now().toIso8601String().split('T')[0];
    final String lastActive = prefs.getString(keyLastActiveDate) ?? '';

    if (lastActive != todayDate) {
      // It's a new day! Reset daily flags.
      await prefs.setBool(keyAppOpenedToday, false);
      await prefs.setBool(keyStepsAchievedToday, false);
      await prefs.setBool(keyWorkoutDoneToday, false);
      await prefs.setBool(keyDietAchievedToday, false);
      await prefs.setBool(keyWorkoutPopupShownToday, false);
      await prefs.setBool(keyWaterAchievedToday, false);
      
      await prefs.setString(keyLastActiveDate, todayDate);
    }

    // Dependency 1: App opened for the first time today
    final bool appOpened = prefs.getBool(keyAppOpenedToday) ?? false;
    if (!appOpened) {
      await prefs.setBool(keyAppOpenedToday, true);
      await _incrementStreak();
    }
  }

  static Future<void> _incrementStreak() async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(keyTotalStreak) ?? 0;
    current += 1;
    await prefs.setInt(keyTotalStreak, current);
    streakNotifier.value = current;
  }

  // Dependency 2: Daily step count goal achieved
  static Future<void> checkStepGoal(int currentSteps, int stepGoal) async {
    if (stepGoal <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final bool stepsAchieved = prefs.getBool(keyStepsAchievedToday) ?? false;
    
    if (!stepsAchieved && currentSteps >= stepGoal) {
      await prefs.setBool(keyStepsAchievedToday, true);
      await _incrementStreak();
    }
  }

  // Dependency 3: Workout popup -> "Yes"
  static Future<void> markWorkoutDone() async {
    final prefs = await SharedPreferences.getInstance();
    final bool workoutDone = prefs.getBool(keyWorkoutDoneToday) ?? false;
    
    if (!workoutDone) {
      await prefs.setBool(keyWorkoutDoneToday, true);
      await _incrementStreak();
    }
  }

  static Future<bool> shouldShowWorkoutPopup() async {
    final prefs = await SharedPreferences.getInstance();
    final bool popupShown = prefs.getBool(keyWorkoutPopupShownToday) ?? false;
    final bool workoutDone = prefs.getBool(keyWorkoutDoneToday) ?? false;
    return !popupShown && !workoutDone;
  }

  static Future<void> markWorkoutPopupShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyWorkoutPopupShownToday, true);
  }

  // Dependency 4: Diet calculator target kcal achieved
  static Future<void> checkDietGoal(double currentKcal, double targetKcal) async {
    if (targetKcal <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final bool dietAchieved = prefs.getBool(keyDietAchievedToday) ?? false;

    if (!dietAchieved && currentKcal >= targetKcal) {
      await prefs.setBool(keyDietAchievedToday, true);
      await _incrementStreak();
    }
  }

  // Dependency 5: Water intake goal achieved
  static Future<void> checkWaterGoal(double currentWater, double waterGoal) async {
    if (waterGoal <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    final bool waterAchieved = prefs.getBool(keyWaterAchievedToday) ?? false;

    if (!waterAchieved && currentWater >= waterGoal) {
      await prefs.setBool(keyWaterAchievedToday, true);
      await _incrementStreak();
    }
  }
}
