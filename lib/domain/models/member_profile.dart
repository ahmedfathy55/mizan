import 'calorie_profile.dart';
import 'daily_meal_template.dart';
import 'enums.dart';
import 'log_entry.dart';

class MemberProfile {
  const MemberProfile({
    required this.id,
    required this.username,
    required this.displayName,
    required this.displayNameAr,
    required this.pin,
    required this.isAdmin,
    required this.avatarIcon,
    required this.avatarTone,
    required this.startWeight,
    required this.currentWeight,
    required this.targetWeight,
    required this.annualFreeDaysTotal,
    required this.freeDaysUsed,
    required this.manualFreeDaysUsed,
    required this.autoFreeDaysDeducted,
    required this.isMonthlyChampion,
    required this.monthlyWinsCount,
    required this.isRecordHolder,
    required this.bonusDaysWon,
    this.claimedTrophyIds = const [],
    this.rewardPointsEarned = 0,
    this.rewardFreeDaysEarned = 0,
    this.calorieShieldsCount = 0,
    this.shieldedDates = const [],
    this.doubleCalorieBoostUntil,
    this.customTitle,
    this.adminWeightOverride,
    this.adminPointsAdjustment = 0,
    this.adminViolationsAdjustment = 0,
    this.adminFreeDaysAdjustment = 0,
    this.calorieProfile = CalorieProfile.defaultProfile,
    this.dailyMealTemplates,
    required this.logs,
    required this.joinedAt,
  });

  final String id;
  final String username;
  final String displayName;
  final String displayNameAr;
  final String pin;
  final bool isAdmin;
  final AvatarIconKey avatarIcon;
  final AvatarTone avatarTone;
  final double startWeight;
  final double currentWeight;
  final double targetWeight;
  final int annualFreeDaysTotal;
  final int freeDaysUsed;
  final int manualFreeDaysUsed;
  final int autoFreeDaysDeducted;
  final bool isMonthlyChampion;
  final int monthlyWinsCount;
  final bool isRecordHolder;
  final int bonusDaysWon;

  // Escalating Achievement Rewards & Power-Ups
  final List<String> claimedTrophyIds;
  final int rewardPointsEarned;
  final int rewardFreeDaysEarned;
  final int calorieShieldsCount;
  final List<String> shieldedDates; // YYYY-MM-DD dates protected by a shield
  final String? doubleCalorieBoostUntil; // YYYY-MM-DD (inclusive)
  final String? customTitle; // Unlocked via Champions-tier reward

  final double? adminWeightOverride;
  final int adminPointsAdjustment;
  final int adminViolationsAdjustment;
  final int adminFreeDaysAdjustment;
  final CalorieProfile calorieProfile;
  final List<DailyMealTemplate>? dailyMealTemplates;
  final List<LogEntry> logs;
  final String joinedAt;

  String localizedName(AppLocale locale) {
    if (locale == AppLocale.ar && displayNameAr.trim().isNotEmpty) {
      return displayNameAr;
    }
    return displayName;
  }

  MemberProfile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? displayNameAr,
    String? pin,
    bool? isAdmin,
    AvatarIconKey? avatarIcon,
    AvatarTone? avatarTone,
    double? startWeight,
    double? currentWeight,
    double? targetWeight,
    int? annualFreeDaysTotal,
    int? freeDaysUsed,
    int? manualFreeDaysUsed,
    int? autoFreeDaysDeducted,
    bool? isMonthlyChampion,
    int? monthlyWinsCount,
    bool? isRecordHolder,
    int? bonusDaysWon,
    List<String>? claimedTrophyIds,
    int? rewardPointsEarned,
    int? rewardFreeDaysEarned,
    int? calorieShieldsCount,
    List<String>? shieldedDates,
    String? doubleCalorieBoostUntil,
    bool clearDoubleCalorieBoostUntil = false,
    String? customTitle,
    bool clearCustomTitle = false,
    double? adminWeightOverride,
    bool clearAdminWeightOverride = false,
    int? adminPointsAdjustment,
    int? adminViolationsAdjustment,
    int? adminFreeDaysAdjustment,
    CalorieProfile? calorieProfile,
    List<DailyMealTemplate>? dailyMealTemplates,
    List<LogEntry>? logs,
    String? joinedAt,
  }) {
    return MemberProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      displayNameAr: displayNameAr ?? this.displayNameAr,
      pin: pin ?? this.pin,
      isAdmin: isAdmin ?? this.isAdmin,
      avatarIcon: avatarIcon ?? this.avatarIcon,
      avatarTone: avatarTone ?? this.avatarTone,
      startWeight: startWeight ?? this.startWeight,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      annualFreeDaysTotal: annualFreeDaysTotal ?? this.annualFreeDaysTotal,
      freeDaysUsed: freeDaysUsed ?? this.freeDaysUsed,
      manualFreeDaysUsed: manualFreeDaysUsed ?? this.manualFreeDaysUsed,
      autoFreeDaysDeducted: autoFreeDaysDeducted ?? this.autoFreeDaysDeducted,
      isMonthlyChampion: isMonthlyChampion ?? this.isMonthlyChampion,
      monthlyWinsCount: monthlyWinsCount ?? this.monthlyWinsCount,
      isRecordHolder: isRecordHolder ?? this.isRecordHolder,
      bonusDaysWon: bonusDaysWon ?? this.bonusDaysWon,
      claimedTrophyIds: claimedTrophyIds ?? this.claimedTrophyIds,
      rewardPointsEarned: rewardPointsEarned ?? this.rewardPointsEarned,
      rewardFreeDaysEarned: rewardFreeDaysEarned ?? this.rewardFreeDaysEarned,
      calorieShieldsCount: calorieShieldsCount ?? this.calorieShieldsCount,
      shieldedDates: shieldedDates ?? this.shieldedDates,
      doubleCalorieBoostUntil: clearDoubleCalorieBoostUntil
          ? null
          : (doubleCalorieBoostUntil ?? this.doubleCalorieBoostUntil),
      customTitle: clearCustomTitle ? null : (customTitle ?? this.customTitle),
      adminWeightOverride: clearAdminWeightOverride
          ? null
          : (adminWeightOverride ?? this.adminWeightOverride),
      adminPointsAdjustment:
          adminPointsAdjustment ?? this.adminPointsAdjustment,
      adminViolationsAdjustment:
          adminViolationsAdjustment ?? this.adminViolationsAdjustment,
      adminFreeDaysAdjustment:
          adminFreeDaysAdjustment ?? this.adminFreeDaysAdjustment,
      calorieProfile: calorieProfile ?? this.calorieProfile,
      dailyMealTemplates: dailyMealTemplates ?? this.dailyMealTemplates,
      logs: logs ?? this.logs,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  factory MemberProfile.fromJson(Map<String, dynamic> json) {
    final rawLogs = (json['logs'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(LogEntry.fromJson)
        .toList();

    final rawTemplates = json['dailyMealTemplates'] as List<dynamic>?;
    final templates = rawTemplates
        ?.whereType<Map<String, dynamic>>()
        .map(DailyMealTemplate.fromJson)
        .toList();

    final winsCount = (json['monthlyWinsCount'] as num?)?.toInt() ??
        (json['monthlyWins'] as num?)?.toInt() ??
        0;

    return MemberProfile(
      id: json['id'] as String? ?? '',
      username: (json['username'] as String? ?? '').toLowerCase(),
      displayName: json['displayName'] as String? ?? '',
      displayNameAr:
          json['displayNameAr'] as String? ?? json['displayName'] as String? ?? '',
      pin: json['pin'] as String? ?? '0000',
      isAdmin: json['isAdmin'] as bool? ?? false,
      avatarIcon: AvatarIconKey.fromName(json['avatarIcon'] as String?),
      avatarTone: AvatarTone.fromName(json['avatarTone'] as String?),
      startWeight: (json['startWeight'] as num?)?.toDouble() ?? 80.0,
      currentWeight: (json['currentWeight'] as num?)?.toDouble() ??
          (json['startWeight'] as num?)?.toDouble() ??
          80.0,
      targetWeight: (json['targetWeight'] as num?)?.toDouble() ?? 70.0,
      annualFreeDaysTotal: (json['annualFreeDaysTotal'] as num?)?.toInt() ?? 30,
      freeDaysUsed: (json['freeDaysUsed'] as num?)?.toInt() ?? 0,
      manualFreeDaysUsed: (json['manualFreeDaysUsed'] as num?)?.toInt() ?? 0,
      autoFreeDaysDeducted: (json['autoFreeDaysDeducted'] as num?)?.toInt() ?? 0,
      isMonthlyChampion: json['isMonthlyChampion'] as bool? ?? false,
      monthlyWinsCount: winsCount,
      isRecordHolder: json['isRecordHolder'] as bool? ?? false,
      bonusDaysWon: (json['bonusDaysWon'] as num?)?.toInt() ?? 0,
      claimedTrophyIds: (json['claimedTrophyIds'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      rewardPointsEarned: (json['rewardPointsEarned'] as num?)?.toInt() ?? 0,
      rewardFreeDaysEarned:
          (json['rewardFreeDaysEarned'] as num?)?.toInt() ?? 0,
      calorieShieldsCount: (json['calorieShieldsCount'] as num?)?.toInt() ?? 0,
      shieldedDates: (json['shieldedDates'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      doubleCalorieBoostUntil: json['doubleCalorieBoostUntil'] as String?,
      customTitle: json['customTitle'] as String?,
      adminWeightOverride: (json['adminWeightOverride'] as num?)?.toDouble(),
      adminPointsAdjustment:
          (json['adminPointsAdjustment'] as num?)?.toInt() ?? 0,
      adminViolationsAdjustment:
          (json['adminViolationsAdjustment'] as num?)?.toInt() ?? 0,
      adminFreeDaysAdjustment:
          (json['adminFreeDaysAdjustment'] as num?)?.toInt() ?? 0,
      calorieProfile: json['calorieProfile'] is Map<String, dynamic>
          ? CalorieProfile.fromJson(
              json['calorieProfile'] as Map<String, dynamic>,
            )
          : CalorieProfile.defaultProfile,
      dailyMealTemplates: templates,
      logs: rawLogs,
      joinedAt: json['joinedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'displayName': displayName,
      'displayNameAr': displayNameAr,
      'pin': pin,
      'isAdmin': isAdmin,
      'avatarIcon': avatarIcon.name,
      'avatarTone': avatarTone.name,
      'startWeight': startWeight,
      'currentWeight': currentWeight,
      'targetWeight': targetWeight,
      'annualFreeDaysTotal': annualFreeDaysTotal,
      'freeDaysUsed': freeDaysUsed,
      'manualFreeDaysUsed': manualFreeDaysUsed,
      'autoFreeDaysDeducted': autoFreeDaysDeducted,
      'isMonthlyChampion': isMonthlyChampion,
      'monthlyWins': monthlyWinsCount,
      'monthlyWinsCount': monthlyWinsCount,
      'isRecordHolder': isRecordHolder,
      'bonusDaysWon': bonusDaysWon,
      'claimedTrophyIds': claimedTrophyIds,
      'rewardPointsEarned': rewardPointsEarned,
      'rewardFreeDaysEarned': rewardFreeDaysEarned,
      'calorieShieldsCount': calorieShieldsCount,
      'shieldedDates': shieldedDates,
      if (doubleCalorieBoostUntil != null)
        'doubleCalorieBoostUntil': doubleCalorieBoostUntil,
      if (customTitle != null) 'customTitle': customTitle,
      'adminWeightOverride': adminWeightOverride,
      'adminPointsAdjustment': adminPointsAdjustment,
      'adminViolationsAdjustment': adminViolationsAdjustment,
      'adminFreeDaysAdjustment': adminFreeDaysAdjustment,
      'calorieProfile': calorieProfile.toJson(),
      if (dailyMealTemplates != null)
        'dailyMealTemplates':
            dailyMealTemplates!.map((e) => e.toJson()).toList(),
      'logs': logs.map((e) => e.toJson()).toList(),
      'joinedAt': joinedAt,
    };
  }
}
