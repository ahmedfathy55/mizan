import 'enums.dart';
import 'member_profile.dart';

class MonthlyAwardRecord {
  const MonthlyAwardRecord({
    required this.id,
    required this.monthLabel,
    required this.winnerId,
    required this.winnerName,
    required this.winnerNameAr,
    required this.points,
    required this.goalPercent,
    required this.awardedAt,
  });

  final String id;
  final String monthLabel;
  final String winnerId;
  final String winnerName;
  final String winnerNameAr;
  final int points;
  final int goalPercent;
  final String awardedAt;

  String localizedWinnerName(AppLocale locale) =>
      locale == AppLocale.ar && winnerNameAr.isNotEmpty
          ? winnerNameAr
          : winnerName;

  factory MonthlyAwardRecord.fromJson(Map<String, dynamic> json) {
    return MonthlyAwardRecord(
      id: json['id'] as String? ?? '',
      monthLabel: json['monthLabel'] as String? ?? '',
      winnerId: json['winnerId'] as String? ?? '',
      winnerName: json['winnerName'] as String? ?? '',
      winnerNameAr: json['winnerNameAr'] as String? ??
          json['winnerName'] as String? ??
          '',
      points: (json['points'] as num?)?.toInt() ?? 0,
      goalPercent: (json['goalPercent'] as num?)?.toInt() ?? 0,
      awardedAt: json['awardedAt'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'monthLabel': monthLabel,
      'winnerId': winnerId,
      'winnerName': winnerName,
      'winnerNameAr': winnerNameAr,
      'points': points,
      'goalPercent': goalPercent,
      'awardedAt': awardedAt,
    };
  }
}

class GroupState {
  const GroupState({
    required this.groupName,
    required this.groupNameAr,
    required this.currentCycleMonth,
    required this.weightUnit,
    required this.violationsPerFreeDay,
    this.monthlyWeighInDay = 1,
    this.isDemoMode = false,
    required this.monthlyChampionId,
    required this.recordHolderId,
    required this.annualLegendId,
    required this.members,
    required this.awardHistory,
    required this.activeMemberId,
  });

  final String groupName;
  final String groupNameAr;
  final String currentCycleMonth; // YYYY-MM
  final WeightUnit weightUnit;
  final int violationsPerFreeDay;
  final int monthlyWeighInDay; // 1..28 monthly weigh-in reminder day
  final bool isDemoMode; // true only for initial seeded demo group
  final String? monthlyChampionId;
  final String? recordHolderId;
  final String? annualLegendId;
  final List<MemberProfile> members;
  final List<MonthlyAwardRecord> awardHistory;
  final String? activeMemberId;

  String localizedName(AppLocale locale) =>
      locale == AppLocale.ar && groupNameAr.isNotEmpty
          ? groupNameAr
          : groupName;

  MemberProfile? get activeMember {
    if (activeMemberId == null) return null;
    for (final m in members) {
      if (m.id == activeMemberId) return m;
    }
    return null;
  }

  GroupState copyWith({
    String? groupName,
    String? groupNameAr,
    String? currentCycleMonth,
    WeightUnit? weightUnit,
    int? violationsPerFreeDay,
    int? monthlyWeighInDay,
    bool? isDemoMode,
    String? monthlyChampionId,
    bool clearMonthlyChampionId = false,
    String? recordHolderId,
    bool clearRecordHolderId = false,
    String? annualLegendId,
    bool clearAnnualLegendId = false,
    List<MemberProfile>? members,
    List<MonthlyAwardRecord>? awardHistory,
    String? activeMemberId,
    bool clearActiveMemberId = false,
  }) {
    return GroupState(
      groupName: groupName ?? this.groupName,
      groupNameAr: groupNameAr ?? this.groupNameAr,
      currentCycleMonth: currentCycleMonth ?? this.currentCycleMonth,
      weightUnit: weightUnit ?? this.weightUnit,
      violationsPerFreeDay: violationsPerFreeDay ?? this.violationsPerFreeDay,
      monthlyWeighInDay: monthlyWeighInDay ?? this.monthlyWeighInDay,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      monthlyChampionId: clearMonthlyChampionId
          ? null
          : (monthlyChampionId ?? this.monthlyChampionId),
      recordHolderId: clearRecordHolderId
          ? null
          : (recordHolderId ?? this.recordHolderId),
      annualLegendId: clearAnnualLegendId
          ? null
          : (annualLegendId ?? this.annualLegendId),
      members: members ?? this.members,
      awardHistory: awardHistory ?? this.awardHistory,
      activeMemberId: clearActiveMemberId
          ? null
          : (activeMemberId ?? this.activeMemberId),
    );
  }

  factory GroupState.fromJson(Map<String, dynamic> json) {
    final members = (json['members'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(MemberProfile.fromJson)
        .toList();

    final awards = (json['awardHistory'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(MonthlyAwardRecord.fromJson)
        .toList();

    return GroupState(
      groupName: json['groupName'] as String? ?? 'Mizan Friends Circle',
      groupNameAr: json['groupNameAr'] as String? ?? 'مجموعة ميزان الخاصة',
      currentCycleMonth: json['currentCycleMonth'] as String? ?? '2026-12',
      weightUnit: WeightUnit.fromName(json['weightUnit'] as String?),
      violationsPerFreeDay:
          ((json['violationsPerFreeDay'] as num?)?.toInt() ?? 3).clamp(1, 10),
      monthlyWeighInDay:
          ((json['monthlyWeighInDay'] as num?)?.toInt() ?? 1).clamp(1, 28),
      isDemoMode: json['isDemoMode'] as bool? ?? false,
      monthlyChampionId: json['monthlyChampionId'] as String?,
      recordHolderId: json['recordHolderId'] as String?,
      annualLegendId: json['annualLegendId'] as String?,
      members: members,
      awardHistory: awards,
      activeMemberId: json['activeMemberId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'groupName': groupName,
      'groupNameAr': groupNameAr,
      'currentCycleMonth': currentCycleMonth,
      'weightUnit': weightUnit.name,
      'violationsPerFreeDay': violationsPerFreeDay,
      'monthlyWeighInDay': monthlyWeighInDay,
      'isDemoMode': isDemoMode,
      'monthlyChampionId': monthlyChampionId,
      'recordHolderId': recordHolderId,
      'annualLegendId': annualLegendId,
      'members': members.map((e) => e.toJson()).toList(),
      'awardHistory': awardHistory.map((e) => e.toJson()).toList(),
      'activeMemberId': activeMemberId,
    };
  }
}
