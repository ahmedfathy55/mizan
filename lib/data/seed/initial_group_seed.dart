import '../../domain/models/calorie_profile.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/group_state.dart';
import '../../domain/models/log_entry.dart';
import '../../domain/models/member_profile.dart';
import '../../domain/services/stats_calculator.dart';

class InitialGroupSeed {
  const InitialGroupSeed._();

  /// Creates a clean, empty production group with zero seeded demo accounts.
  static GroupState createEmpty([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    return GroupState(
      groupName: 'Mizan Group',
      groupNameAr: 'مجموعة ميزان',
      currentCycleMonth: StatsCalculator.currentMonthYm(now),
      weightUnit: WeightUnit.kg,
      violationsPerFreeDay: StatsCalculator.defaultViolationsPerFreeDay,
      monthlyWeighInDay: 1,
      isDemoMode: false,
      monthlyChampionId: null,
      recordHolderId: null,
      annualLegendId: null,
      members: const [],
      awardHistory: const [],
      activeMemberId: null,
    );
  }

  static String _daysAgoIso(DateTime now, int days) {
    return StatsCalculator.formatDateIso(now.subtract(Duration(days: days)));
  }

  static int _daysAgoTs(DateTime now, int days, {int hour = 8}) {
    final dt = now.subtract(Duration(days: days));
    return DateTime(dt.year, dt.month, dt.day, hour, 15).millisecondsSinceEpoch;
  }

  static MemberProfile _seedMember({
    required String id,
    required String username,
    required String displayName,
    required String displayNameAr,
    required String pin,
    required bool isAdmin,
    required AvatarIconKey avatarIcon,
    required AvatarTone avatarTone,
    required double startWeight,
    required double targetWeight,
    required int monthlyWinsCount,
    required int bonusDaysWon,
    required CalorieProfile calorieProfile,
    required String joinedAt,
    required List<LogEntry> logs,
    bool isMonthlyChampion = false,
  }) {
    return StatsCalculator.recomputeMemberDerivedFields(
      MemberProfile(
        id: id,
        username: username,
        displayName: displayName,
        displayNameAr: displayNameAr,
        pin: pin,
        isAdmin: isAdmin,
        avatarIcon: avatarIcon,
        avatarTone: avatarTone,
        startWeight: startWeight,
        currentWeight: startWeight,
        targetWeight: targetWeight,
        annualFreeDaysTotal: StatsCalculator.baseAnnualFreeDays + bonusDaysWon,
        freeDaysUsed: 0,
        manualFreeDaysUsed: 0,
        autoFreeDaysDeducted: 0,
        isMonthlyChampion: isMonthlyChampion,
        monthlyWinsCount: monthlyWinsCount,
        isRecordHolder: false,
        bonusDaysWon: bonusDaysWon,
        calorieProfile: calorieProfile,
        dailyMealTemplates: StatsCalculator.defaultDailyMealTemplates,
        logs: logs,
        joinedAt: joinedAt,
      ),
    );
  }

  static GroupState create([DateTime? referenceNow]) {
    final now = referenceNow ?? DateTime.now();
    final currentMonth = StatsCalculator.currentMonthYm(now);
    final prevMonthDate = DateTime(now.year, now.month - 1, 1);
    final prevMonthYm =
        '${prevMonthDate.year}-${prevMonthDate.month.toString().padLeft(2, '0')}';

    final tariq = _seedMember(
      id: 'm_tariq',
      username: 'tariq',
      displayName: 'Tariq Al-Mansoor',
      displayNameAr: 'طارق المنصور',
      pin: '1234',
      isAdmin: true, // Strictly 1 designated group admin
      avatarIcon: AvatarIconKey.initials,
      avatarTone: AvatarTone.gold,
      startWeight: 92.0,
      targetWeight: 80.0,
      monthlyWinsCount: 1,
      bonusDaysWon: 1,
      isMonthlyChampion: true,
      calorieProfile: const CalorieProfile(
        sex: Sex.male,
        heightCm: 178,
        age: 30,
        activityLevel: ActivityLevel.moderate,
        lossPace: WeightLossPace.moderate,
      ),
      joinedAt: _daysAgoIso(now, 46),
      logs: [
        LogEntry(
          id: 't1',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 34),
          createdAt: _daysAgoTs(now, 34),
          weight: 90.2,
          note: 'أسبوع أول ممتاز',
        ),
        LogEntry(
          id: 't2',
          type: LogEntryType.bonusDay,
          date: _daysAgoIso(now, 28),
          createdAt: _daysAgoTs(now, 28),
          note: 'جائزة بطل الشهر',
        ),
        LogEntry(
          id: 't3',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 24),
          createdAt: _daysAgoTs(now, 24),
          note: 'عزومة عائلية',
        ),
        LogEntry(
          id: 't4',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 19),
          createdAt: _daysAgoTs(now, 19),
          weight: 88.4,
          note: 'قياس الصباح',
        ),
        LogEntry(
          id: 't5',
          type: LogEntryType.exercise,
          date: _daysAgoIso(now, 14),
          createdAt: _daysAgoTs(now, 14),
          burnedCalories: 360,
          note: 'جري 35 دقيقة',
        ),
        LogEntry(
          id: 't6',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 9),
          createdAt: _daysAgoTs(now, 9),
          weight: 86.7,
          note: 'العودة للالتزام',
        ),
        LogEntry(
          id: 't7',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 5),
          createdAt: _daysAgoTs(now, 5),
          note: 'تجمع الأصدقاء',
        ),
        LogEntry(
          id: 't8',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 1),
          createdAt: _daysAgoTs(now, 1),
          weight: 85.1,
          note: 'أسبوع نظيف',
        ),
      ],
    );

    final lina = _seedMember(
      id: 'm_lina',
      username: 'lina',
      displayName: 'Lina Haddad',
      displayNameAr: 'لينا حداد',
      pin: '2345',
      isAdmin: false,
      avatarIcon: AvatarIconKey.flame,
      avatarTone: AvatarTone.emerald,
      startWeight: 74.0,
      targetWeight: 66.0,
      monthlyWinsCount: 0,
      bonusDaysWon: 0,
      calorieProfile: const CalorieProfile(
        sex: Sex.female,
        heightCm: 165,
        age: 27,
        activityLevel: ActivityLevel.light,
        lossPace: WeightLossPace.moderate,
      ),
      joinedAt: _daysAgoIso(now, 42),
      logs: [
        LogEntry(
          id: 'l1',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 31),
          createdAt: _daysAgoTs(now, 31),
          weight: 72.8,
        ),
        LogEntry(
          id: 'l2',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 22),
          createdAt: _daysAgoTs(now, 22),
          note: 'عيد ميلاد',
        ),
        LogEntry(
          id: 'l3',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 16),
          createdAt: _daysAgoTs(now, 16),
          weight: 71.1,
        ),
        LogEntry(
          id: 'l4',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 10),
          createdAt: _daysAgoTs(now, 10),
          note: 'يوم سفر',
        ),
        LogEntry(
          id: 'l5',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 2),
          createdAt: _daysAgoTs(now, 2),
          weight: 69.2,
          note: 'سلسلة كارديو',
        ),
      ],
    );

    final omar = _seedMember(
      id: 'm_omar',
      username: 'omar',
      displayName: 'Omar Farooq',
      displayNameAr: 'عمر فاروق',
      pin: '3456',
      isAdmin: false,
      avatarIcon: AvatarIconKey.shield,
      avatarTone: AvatarTone.teal,
      startWeight: 88.5,
      targetWeight: 79.5,
      monthlyWinsCount: 0,
      bonusDaysWon: 0,
      calorieProfile: const CalorieProfile(
        sex: Sex.male,
        heightCm: 175,
        age: 32,
        activityLevel: ActivityLevel.light,
        lossPace: WeightLossPace.moderate,
      ),
      joinedAt: _daysAgoIso(now, 40),
      logs: [
        LogEntry(
          id: 'o1',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 27),
          createdAt: _daysAgoTs(now, 27),
          weight: 87.0,
        ),
        LogEntry(
          id: 'o2',
          type: LogEntryType.exercise,
          date: _daysAgoIso(now, 20),
          createdAt: _daysAgoTs(now, 20),
          burnedCalories: 320,
          note: 'تمارين مقاومة',
        ),
        LogEntry(
          id: 'o3',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 12),
          createdAt: _daysAgoTs(now, 12),
          weight: 85.4,
        ),
        LogEntry(
          id: 'o4',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 8),
          createdAt: _daysAgoTs(now, 8),
          note: 'غداء إجازة',
        ),
        LogEntry(
          id: 'o5',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 3),
          createdAt: _daysAgoTs(now, 3),
          weight: 83.9,
        ),
      ],
    );

    final sara = _seedMember(
      id: 'm_sara',
      username: 'sara',
      displayName: 'Sara Nasser',
      displayNameAr: 'سارة ناصر',
      pin: '4567',
      isAdmin: false,
      avatarIcon: AvatarIconKey.mountain,
      avatarTone: AvatarTone.sky,
      startWeight: 68.0,
      targetWeight: 62.0,
      monthlyWinsCount: 0,
      bonusDaysWon: 0,
      calorieProfile: const CalorieProfile(
        sex: Sex.female,
        heightCm: 162,
        age: 26,
        activityLevel: ActivityLevel.moderate,
        lossPace: WeightLossPace.moderate,
      ),
      joinedAt: _daysAgoIso(now, 36),
      logs: [
        LogEntry(
          id: 's1',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 23),
          createdAt: _daysAgoTs(now, 23),
          weight: 67.2,
        ),
        LogEntry(
          id: 's2',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 17),
          createdAt: _daysAgoTs(now, 17),
        ),
        LogEntry(
          id: 's3',
          type: LogEntryType.exercise,
          date: _daysAgoIso(now, 11),
          createdAt: _daysAgoTs(now, 11),
          burnedCalories: 280,
          note: 'مشي سريع',
        ),
        LogEntry(
          id: 's4',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 4),
          createdAt: _daysAgoTs(now, 4),
          weight: 65.5,
        ),
      ],
    );

    final karim = _seedMember(
      id: 'm_karim',
      username: 'karim',
      displayName: 'Karim Ziad',
      displayNameAr: 'كريم زياد',
      pin: '5678',
      isAdmin: false,
      avatarIcon: AvatarIconKey.dumbbell,
      avatarTone: AvatarTone.amber,
      startWeight: 101.0,
      targetWeight: 88.0,
      monthlyWinsCount: 0,
      bonusDaysWon: 0,
      calorieProfile: const CalorieProfile(
        sex: Sex.male,
        heightCm: 182,
        age: 31,
        activityLevel: ActivityLevel.light,
        lossPace: WeightLossPace.moderate,
      ),
      joinedAt: _daysAgoIso(now, 35),
      logs: [
        LogEntry(
          id: 'k1',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 25),
          createdAt: _daysAgoTs(now, 25),
          weight: 99.6,
        ),
        LogEntry(
          id: 'k2',
          type: LogEntryType.exercise,
          date: _daysAgoIso(now, 18),
          createdAt: _daysAgoTs(now, 18),
          burnedCalories: 250,
          note: 'مشي 30 دقيقة',
        ),
        LogEntry(
          id: 'k3',
          type: LogEntryType.exercise,
          date: _daysAgoIso(now, 13),
          createdAt: _daysAgoTs(now, 13),
          burnedCalories: 310,
          note: 'دراجة',
        ),
        LogEntry(
          id: 'k4',
          type: LogEntryType.freeDay,
          date: _daysAgoIso(now, 7),
          createdAt: _daysAgoTs(now, 7),
        ),
        LogEntry(
          id: 'k5',
          type: LogEntryType.weight,
          date: _daysAgoIso(now, 2),
          createdAt: _daysAgoTs(now, 2),
          weight: 97.4,
        ),
      ],
    );

    final champPass = StatsCalculator.enforceSingleMonthlyChampion(
      [tariq, lina, omar, sara, karim],
      tariq.id,
    );
    final recordPass = StatsCalculator.recomputeRecordHolder(
      champPass.members,
      null,
      preferredWinnerId: tariq.id,
    );

    return GroupState(
      groupName: 'Mizan Friends Circle',
      groupNameAr: 'مجموعة ميزان الخاصة',
      currentCycleMonth: currentMonth,
      weightUnit: WeightUnit.kg,
      violationsPerFreeDay: StatsCalculator.defaultViolationsPerFreeDay,
      monthlyWeighInDay: 1,
      isDemoMode: true,
      monthlyChampionId: champPass.monthlyChampionId,
      recordHolderId: recordPass.recordHolderId,
      annualLegendId: null,
      members: recordPass.members,
      awardHistory: [
        MonthlyAwardRecord(
          id: 'aw_prev',
          monthLabel: prevMonthYm,
          winnerId: tariq.id,
          winnerName: tariq.displayName,
          winnerNameAr: tariq.displayNameAr,
          points: 1500,
          goalPercent: 30,
          awardedAt: _daysAgoIso(now, 28),
        ),
      ],
      activeMemberId: null,
    );
  }
}
