import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/domain/models/calorie_profile.dart';
import 'package:mizan/domain/models/enums.dart';
import 'package:mizan/domain/models/log_entry.dart';
import 'package:mizan/domain/models/member_profile.dart';
import 'package:mizan/domain/services/calorie_calculator.dart';

void main() {
  group('CalorieCalculator (Mifflin-St Jeor)', () {
    test('calculates exact BMR and TDEE for men', () {
      const profile = CalorieProfile(
        sex: Sex.male,
        heightCm: 180,
        age: 30,
        activityLevel: ActivityLevel.moderate,
        lossPace: WeightLossPace.moderate,
      );
      // (10 * 80) + (6.25 * 180) - (5 * 30) + 5 = 800 + 1125 - 150 + 5 = 1780
      expect(CalorieCalculator.calculateBmr(80, profile), equals(1780));
      // 1780 * 1.55 = 2759
      expect(CalorieCalculator.calculateTdee(80, profile), equals(2759));
      // 2759 - 500 = 2259
      expect(
        CalorieCalculator.calculateDailyCalories(80, profile),
        equals(2259),
      );
    });

    test('calculates exact BMR and safety floor warning for women (<1200)', () {
      const profile = CalorieProfile(
        sex: Sex.female,
        heightCm: 160,
        age: 28,
        activityLevel: ActivityLevel.sedentary,
        lossPace: WeightLossPace.aggressive, // -1000 kcal/day
      );
      const member = MemberProfile(
        id: 'm1',
        username: 'sara',
        displayName: 'Sara',
        displayNameAr: 'سارة',
        pin: '1234',
        isAdmin: false,
        avatarIcon: AvatarIconKey.initials,
        avatarTone: AvatarTone.emerald,
        startWeight: 62,
        currentWeight: 60,
        targetWeight: 55,
        annualFreeDaysTotal: 30,
        freeDaysUsed: 0,
        manualFreeDaysUsed: 0,
        autoFreeDaysDeducted: 0,
        isMonthlyChampion: false,
        monthlyWinsCount: 0,
        isRecordHolder: false,
        bonusDaysWon: 0,
        calorieProfile: profile,
        logs: [],
        joinedAt: '2026-12-01',
      );

      final summary =
          CalorieCalculator.getTodayMealsSummary(member, '2026-12-27');
      // BMR = 600 + 1000 - 140 - 161 = 1299
      expect(summary.bmr, equals(1299));
      expect(summary.safeMinimum, equals(1200));
      expect(summary.dailyTarget, lessThan(1200));
      expect(summary.isBelowSafeMin, isTrue);
      expect(summary.isBelowBmr, isTrue);
      expect(summary.showSafetyWarning, isTrue);
    });

    test('adds burned exercise calories back to remaining daily calories', () {
      const profile = CalorieProfile(
        sex: Sex.male,
        heightCm: 175,
        age: 30,
        activityLevel: ActivityLevel.light,
        lossPace: WeightLossPace.moderate,
      );
      const member = MemberProfile(
        id: 'm2',
        username: 'omar',
        displayName: 'Omar',
        displayNameAr: 'عمر',
        pin: '2222',
        isAdmin: false,
        avatarIcon: AvatarIconKey.flame,
        avatarTone: AvatarTone.gold,
        startWeight: 85,
        currentWeight: 85,
        targetWeight: 78,
        annualFreeDaysTotal: 30,
        freeDaysUsed: 0,
        manualFreeDaysUsed: 0,
        autoFreeDaysDeducted: 0,
        isMonthlyChampion: false,
        monthlyWinsCount: 0,
        isRecordHolder: false,
        bonusDaysWon: 0,
        calorieProfile: profile,
        logs: [
          LogEntry(
            id: 'meal1',
            type: LogEntryType.meal,
            date: '2026-12-27',
            createdAt: 1000,
            calories: 600,
          ),
          LogEntry(
            id: 'ex1',
            type: LogEntryType.exercise,
            date: '2026-12-27',
            createdAt: 2000,
            burnedCalories: 350,
          ),
        ],
        joinedAt: '2026-12-01',
      );

      final summary =
          CalorieCalculator.getTodayMealsSummary(member, '2026-12-27');
      expect(summary.burnedCalories, equals(350));
      expect(summary.adjustedTarget, equals(summary.dailyTarget + 350));
      expect(
        summary.remainingCalories,
        equals(summary.dailyTarget + 350 - 600),
      );
    });

    test('suggestHealthyGoal recommends healthy target weight & safe pace above floor', () {
      // Man 178cm, 95kg, 30yo, light activity
      final manSug = CalorieCalculator.suggestHealthyGoal(
        currentWeightKg: 95,
        sex: Sex.male,
        heightCm: 178,
        age: 30,
        activityLevel: ActivityLevel.light,
      );
      expect(manSug.suggestedTargetWeightKg, lessThan(95));
      expect(manSug.suggestedTargetWeightKg, greaterThanOrEqualTo(68));
      expect(manSug.dailyCalories, greaterThanOrEqualTo(1500));
      expect(manSug.dailyCalories, greaterThanOrEqualTo(manSug.bmr));
      expect(manSug.estimatedWeeks, greaterThan(0));

      // Petite woman 158cm, 62kg, 26yo, sedentary -> must NEVER suggest below 1200 or BMR
      final womanSug = CalorieCalculator.suggestHealthyGoal(
        currentWeightKg: 62,
        sex: Sex.female,
        heightCm: 158,
        age: 26,
        activityLevel: ActivityLevel.sedentary,
      );
      expect(womanSug.suggestedTargetWeightKg, lessThan(62));
      expect(womanSug.dailyCalories, greaterThanOrEqualTo(1200));
      expect(womanSug.dailyCalories, greaterThanOrEqualTo(womanSug.bmr));

      // Person already at ideal BMI -> suggests gentle 2kg goal
      final fitSug = CalorieCalculator.suggestHealthyGoal(
        currentWeightKg: 70,
        sex: Sex.male,
        heightCm: 178,
        age: 28,
        activityLevel: ActivityLevel.moderate,
      );
      expect(fitSug.suggestedTargetWeightKg, equals(68.0));
      expect(fitSug.suggestedPace, equals(WeightLossPace.slow));
    });
  });
}
