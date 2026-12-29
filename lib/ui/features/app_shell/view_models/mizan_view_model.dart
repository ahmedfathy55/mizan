import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/group_repository.dart';
import '../../../../data/services/lan_sync_service.dart';
import '../../../../domain/models/calorie_profile.dart';
import '../../../../domain/models/daily_meal_template.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/models/group_state.dart';
import '../../../../domain/models/lan_sync_config.dart';
import '../../../../domain/models/log_entry.dart';
import '../../../../domain/models/member_profile.dart';
import '../../../../domain/models/member_stats.dart';
import '../../../../domain/models/recipe.dart';
import '../../../../domain/models/trophy_definition.dart';
import '../../../../domain/services/calorie_calculator.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../../domain/services/trophy_engine.dart';

class AdminMemberUpdatePayload {
  const AdminMemberUpdatePayload({
    required this.memberId,
    this.displayName,
    this.username,
    this.pin,
    required this.targetWeightKg,
    required this.targetNetPoints,
    required this.targetFreeDaysRemaining,
    required this.targetMonthlyWinsCount,
    required this.isMonthlyChampion,
    required this.isAnnualLegend,
  });

  final String memberId;
  final String? displayName;
  final String? username;
  final String? pin;
  final double targetWeightKg;
  final int targetNetPoints;
  final int targetFreeDaysRemaining;
  final int targetMonthlyWinsCount;
  final bool isMonthlyChampion;
  final bool isAnnualLegend;
}

class RankedMember {
  const RankedMember({
    required this.member,
    required this.stats,
    required this.rank,
  });

  final MemberProfile member;
  final MemberStats stats;
  final int rank;
}

class WeightLogOutcome {
  const WeightLogOutcome({
    required this.deltaKg,
    required this.newWeightKg,
    required this.oldRank,
    required this.newRank,
    required this.goalPercent,
    required this.messageIndex,
    this.aheadRivalName,
    this.aheadRivalRank,
    this.pointsGapToAhead,
  });

  final double deltaKg;
  final double newWeightKg;
  final int oldRank;
  final int newRank;
  final int goalPercent;
  final int messageIndex;
  final String? aheadRivalName;
  final int? aheadRivalRank;
  final int? pointsGapToAhead;

  bool get lostWeight => deltaKg < -0.01;
  bool get rankedUp => newRank < oldRank;
  bool get droppedRank => newRank > oldRank;
}

class OvertakenAlert {
  const OvertakenAlert({
    required this.rivalName,
    required this.rivalRank,
    required this.myNewRank,
    required this.pointsGap,
    required this.messageIndex,
  });

  final String rivalName;
  final int rivalRank;
  final int myNewRank;
  final int pointsGap;
  final int messageIndex;
}

class MizanViewModel extends ChangeNotifier {
  MizanViewModel({
    required GroupRepository repository,
    bool enableTimers = true,
  }) : _repository = repository,
       _enableTimers = enableTimers;

  final GroupRepository _repository;
  final bool _enableTimers;

  bool _isInitialized = false;
  bool _isDisposed = false;
  late GroupState _group;
  AppLocale _locale = AppLocale.ar; // Arabic RTL default
  AppThemeMode _themeMode = AppThemeMode.dark; // Dark mode default
  ScreenTab _activeTab = ScreenTab.leaderboard;
  LanSyncConfig _syncConfig = const LanSyncConfig();
  bool _lanReachable = true;
  bool _isSyncing = false;
  List<String> _hostedUrls = const [];
  String _todayIso = StatsCalculator.todayIso();
  String? _dismissedWeighInAlertKey;
  ({
    String memberName,
    String groupName,
    Sex sex,
    int dailyCalories,
    double targetWeightKg,
  })? _pendingWelcomeBanner;
  Map<String, int> _lastSeenRanks = {};
  OvertakenAlert? _activeOvertakenAlert;
  int _motivationCursor = 0;
  Timer? _midnightTimer;
  Timer? _lanProbeTimer;

  bool get hasPendingWelcomeBanner => _pendingWelcomeBanner != null;
  OvertakenAlert? get activeOvertakenAlert => _activeOvertakenAlert;

  int _nextMotivationIndex() {
    final idx = _motivationCursor;
    _motivationCursor += 1;
    return idx;
  }

  ({
    String memberName,
    String groupName,
    Sex sex,
    int dailyCalories,
    double targetWeightKg,
  })? consumePendingWelcomeBanner() {
    final banner = _pendingWelcomeBanner;
    _pendingWelcomeBanner = null;
    return banner;
  }

  void dismissOvertakenAlert() {
    final m = currentMember;
    if (m != null) {
      final standing = _standingFor(m.id);
      if (standing != null) {
        _lastSeenRanks[m.id] = standing.rank;
        unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
      }
    }
    _activeOvertakenAlert = null;
    notifyListeners();
  }

  ({int rank, RankedMember? ahead, int gapToAhead})? _standingFor(
    String memberId,
  ) {
    final ranked = getRankedMembers();
    final idx = ranked.indexWhere((r) => r.member.id == memberId);
    if (idx < 0) return null;
    final me = ranked[idx];
    final ahead = idx > 0 ? ranked[idx - 1] : null;
    final gap = ahead != null
        ? math.max(1, ahead.stats.totalPoints - me.stats.totalPoints + 1)
        : 0;
    return (rank: me.rank, ahead: ahead, gapToAhead: gap);
  }

  void _refreshRankAlertForCurrentMember() {
    final m = currentMember;
    if (m == null) {
      _activeOvertakenAlert = null;
      return;
    }
    final standing = _standingFor(m.id);
    if (standing == null) return;

    final prevRank = _lastSeenRanks[m.id];
    if (prevRank == null) {
      _lastSeenRanks[m.id] = standing.rank;
      unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
      _activeOvertakenAlert = null;
      return;
    }

    if (standing.rank > prevRank && standing.ahead != null) {
      _activeOvertakenAlert = OvertakenAlert(
        rivalName: standing.ahead!.member.localizedName(_locale),
        rivalRank: standing.ahead!.rank,
        myNewRank: standing.rank,
        pointsGap: standing.gapToAhead,
        messageIndex: _nextMotivationIndex(),
      );
    } else if (standing.rank <= prevRank) {
      _activeOvertakenAlert = null;
      if (standing.rank != prevRank) {
        _lastSeenRanks[m.id] = standing.rank;
        unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
      }
    }
  }

  bool get isInitialized => _isInitialized;
  GroupState get group => _group;
  AppLocale get locale => _locale;
  AppThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode.isDark;
  ScreenTab get activeTab => _activeTab;
  LanSyncConfig get syncConfig => _syncConfig;
  bool get lanOnline => _lanReachable && !_syncConfig.offlineSimulated;
  bool get isSyncing => _isSyncing;
  bool get isHostingLanServer => _repository.lanSyncService.isHostingServer;
  List<String> get hostedLanUrls => _hostedUrls;
  String get todayIso => _todayIso;

  MemberProfile? get currentMember => _isInitialized ? _group.activeMember : null;

  MemberStats? get currentStats {
    final m = currentMember;
    if (m == null) return null;
    return StatsCalculator.computeMemberStats(
      m,
      violationsPerFreeDay: _group.violationsPerFreeDay,
    );
  }

  TodayMealsSummary? get todayMealsSummary {
    final m = currentMember;
    if (m == null) return null;
    return CalorieCalculator.getTodayMealsSummary(m, _todayIso);
  }

  int get unclaimedRewardsCount {
    final m = currentMember;
    final st = currentStats;
    if (m == null || st == null) return 0;
    return TrophyEngine.countUnclaimedRewards(m, st, _group);
  }

  bool get isTodayShielded {
    final m = currentMember;
    if (m == null) return false;
    return m.shieldedDates.contains(_todayIso);
  }

  bool get hasUnlockedCustomTitle {
    final m = currentMember;
    final st = currentStats;
    if (m == null || st == null) return false;
    return st.hasLegendaryAura;
  }

  MonthlyWeighInStatus? get currentWeighInStatus {
    final m = currentMember;
    if (m == null) return null;
    return StatsCalculator.computeMonthlyWeighInStatus(
      m,
      weighInDay: _group.monthlyWeighInDay,
    );
  }

  bool get shouldShowWeighInPopup {
    final m = currentMember;
    final st = currentWeighInStatus;
    if (m == null || st == null || !st.needsAction) return false;
    final key = '${m.id}_$_todayIso';
    return _dismissedWeighInAlertKey != key;
  }

  void dismissWeighInPopupForToday() {
    final m = currentMember;
    if (m == null) return;
    _dismissedWeighInAlertKey = '${m.id}_$_todayIso';
    notifyListeners();
  }

  void updateMonthlyWeighInDay(int day) {
    if (currentMember?.isAdmin != true) return;
    final cleanDay = day.clamp(1, 28);
    _group = _group.copyWith(monthlyWeighInDay: cleanDay);
    _commitMutation(
      SyncOpKind.settings,
      'Monthly weigh-in day set to day $cleanDay',
      'تحديد ميعاد الوزن الشهري يوم $cleanDay من كل شهر',
    );
  }

  /// Removes a member from the group (Admin-only). Protects against deleting
  /// the sole Group Admin and recalculates exclusive titles automatically.
  bool deleteMember(String memberId) {
    if (currentMember?.isAdmin != true) return false;
    final target = _group.members.where((m) => m.id == memberId).firstOrNull;
    if (target == null || target.isAdmin || _group.members.length <= 1) {
      return false;
    }

    final remaining = _group.members.where((m) => m.id != memberId).toList();
    final champPass = StatsCalculator.enforceSingleMonthlyChampion(
      remaining,
      _group.monthlyChampionId == memberId ? null : _group.monthlyChampionId,
    );
    final recordPass = StatsCalculator.recomputeRecordHolder(
      champPass.members,
      _group.recordHolderId == memberId ? null : _group.recordHolderId,
    );

    _group = _group.copyWith(
      monthlyChampionId: champPass.monthlyChampionId,
      clearMonthlyChampionId: champPass.monthlyChampionId == null,
      recordHolderId: recordPass.recordHolderId,
      clearRecordHolderId: recordPass.recordHolderId == null,
      clearAnnualLegendId: _group.annualLegendId == memberId,
      members: recordPass.members,
      clearActiveMemberId: _group.activeMemberId == memberId,
    );

    _commitMutation(
      SyncOpKind.admin,
      'Removed member ${target.displayName}',
      'حذف العضو ${target.displayNameAr}',
    );
    return true;
  }

  /// Starts a clean real group with the user as the sole Group Admin.
  void resetGroupForRealUsers({
    required String groupName,
    required String adminDisplayName,
    required String adminUsername,
    required String adminPin,
    required double startWeight,
    required double targetWeight,
    int monthlyWeighInDay = 1,
    CalorieProfile? calorieProfile,
    AvatarIconKey avatarIcon = AvatarIconKey.initials,
    AvatarTone avatarTone = AvatarTone.gold,
  }) {
    final cleanGroup = groupName.trim().isEmpty ? 'مجموعة ميزان' : groupName.trim();
    final cleanDisplay = adminDisplayName.trim();
    final cleanUser = adminUsername.trim().toLowerCase();
    final adminId = 'm_admin_${DateTime.now().millisecondsSinceEpoch}';

    final cleanStartWeight = StatsCalculator.roundOne(startWeight);
    final initialWeightLog = LogEntry(
      id: 'w_init_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.weight,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      weight: cleanStartWeight,
      note: _locale == AppLocale.ar ? 'وزن البداية' : 'Starting weight',
    );

    final adminMember = StatsCalculator.recomputeMemberDerivedFields(
      MemberProfile(
        id: adminId,
        username: cleanUser,
        displayName: cleanDisplay,
        displayNameAr: cleanDisplay,
        pin: adminPin.trim(),
        isAdmin: true,
        avatarIcon: avatarIcon,
        avatarTone: avatarTone,
        startWeight: cleanStartWeight,
        currentWeight: cleanStartWeight,
        targetWeight: StatsCalculator.roundOne(targetWeight),
        annualFreeDaysTotal: StatsCalculator.baseAnnualFreeDays,
        freeDaysUsed: 0,
        manualFreeDaysUsed: 0,
        autoFreeDaysDeducted: 0,
        isMonthlyChampion: false,
        monthlyWinsCount: 0,
        isRecordHolder: false,
        bonusDaysWon: 0,
        calorieProfile: calorieProfile ?? CalorieProfile.defaultProfile,
        dailyMealTemplates: StatsCalculator.defaultDailyMealTemplates,
        logs: [initialWeightLog],
        joinedAt: _todayIso,
      ),
    );

    _group = GroupState(
      groupName: cleanGroup,
      groupNameAr: cleanGroup,
      currentCycleMonth: StatsCalculator.currentMonthYm(),
      weightUnit: WeightUnit.kg,
      violationsPerFreeDay: StatsCalculator.defaultViolationsPerFreeDay,
      monthlyWeighInDay: monthlyWeighInDay.clamp(1, 28),
      isDemoMode: false,
      monthlyChampionId: null,
      recordHolderId: null,
      annualLegendId: null,
      members: [adminMember],
      awardHistory: const [],
      activeMemberId: adminId,
    );
    _activeTab = ScreenTab.leaderboard;
    _dismissedWeighInAlertKey = null;
    _activeOvertakenAlert = null;
    _lastSeenRanks = {adminId: 1};
    unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
    _pendingWelcomeBanner = (
      memberName: cleanDisplay,
      groupName: cleanGroup,
      sex: adminMember.calorieProfile.sex,
      dailyCalories: CalorieCalculator.calculateDailyCalories(
        cleanStartWeight,
        adminMember.calorieProfile,
      ),
      targetWeightKg: adminMember.targetWeight,
    );

    _commitMutation(
      SyncOpKind.settings,
      'Started fresh real group: $cleanGroup',
      'بدء مجموعة حقيقية جديدة: $cleanGroup',
    );
  }

  Future<void> initialize() async {
    _group = await _repository.loadGroupState();
    _locale = await _repository.loadLocale();
    _themeMode = await _repository.loadThemeMode();
    _syncConfig = await _repository.loadSyncConfig();
    _lastSeenRanks = await _repository.loadLastSeenRanks();
    _lanReachable = await _repository.checkLanReachable(_syncConfig);
    _isInitialized = true;
    _refreshRankAlertForCurrentMember();
    notifyListeners();

    if (_enableTimers) {
      _scheduleMidnightReset();
      _startLanReconnectWatcher();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _midnightTimer?.cancel();
    _lanProbeTimer?.cancel();
    unawaited(_repository.lanSyncService.stopHostServer());
    super.dispose();
  }

  void _scheduleMidnightReset() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 2);
    final delay = nextMidnight.difference(now);
    _midnightTimer = Timer(delay, () {
      refreshTodayDate();
      _scheduleMidnightReset();
    });
  }

  void refreshTodayDate() {
    final nextIso = StatsCalculator.todayIso();
    if (nextIso != _todayIso) {
      _todayIso = nextIso;
      notifyListeners();
    }
  }

  void _startLanReconnectWatcher() {
    _lanProbeTimer?.cancel();
    _lanProbeTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      unawaited(probeAndAutoSync());
    });
  }

  Future<void> probeAndAutoSync() async {
    if (!_isInitialized) return;
    final wasOnline = lanOnline;
    final reachable = await _repository.checkLanReachable(_syncConfig);
    if (reachable != _lanReachable) {
      _lanReachable = reachable;
      notifyListeners();
    }
    if (lanOnline &&
        _syncConfig.pendingOps.isNotEmpty &&
        (!wasOnline || _syncConfig.lanEndpoint.trim().isNotEmpty)) {
      await flushSyncQueue();
    }
  }

  void selectTab(ScreenTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  Future<void> toggleLocale() async {
    _locale = _locale == AppLocale.ar ? AppLocale.en : AppLocale.ar;
    notifyListeners();
    await _repository.saveLocale(_locale);
  }

  Future<void> toggleThemeMode() async {
    _themeMode = _themeMode == AppThemeMode.dark
        ? AppThemeMode.light
        : AppThemeMode.dark;
    notifyListeners();
    await _repository.saveThemeMode(_themeMode);
  }

  bool signIn(String username, String pin) {
    final normalized = username.trim().toLowerCase();
    for (final m in _group.members) {
      if (m.username.toLowerCase() == normalized && m.pin == pin.trim()) {
        _group = _group.copyWith(activeMemberId: m.id);
        _activeTab = ScreenTab.leaderboard;
        _refreshRankAlertForCurrentMember();
        notifyListeners();
        unawaited(_repository.saveGroupState(_group));
        return true;
      }
    }
    return false;
  }

  void lockAccount() {
    _activeOvertakenAlert = null;
    _group = _group.copyWith(clearActiveMemberId: true);
    notifyListeners();
    unawaited(_repository.saveGroupState(_group));
  }

  ({bool ok, String? errorCode}) createMember({
    required String username,
    required String displayName,
    required String pin,
    required double startWeight,
    required double targetWeight,
    AvatarIconKey avatarIcon = AvatarIconKey.initials,
    AvatarTone avatarTone = AvatarTone.emerald,
    CalorieProfile? calorieProfile,
  }) {
    final cleanUser = username.trim().toLowerCase();
    if (_group.members.any((m) => m.username.toLowerCase() == cleanUser)) {
      return (ok: false, errorCode: 'username_taken');
    }

    final isFirstEverMember = _group.members.isEmpty;
    final cleanStartWeight = StatsCalculator.roundOne(startWeight);
    final initialWeightLog = LogEntry(
      id: 'w_init_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.weight,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      weight: cleanStartWeight,
      note: _locale == AppLocale.ar ? 'وزن البداية' : 'Starting weight',
    );
    final member = StatsCalculator.recomputeMemberDerivedFields(
      MemberProfile(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        username: cleanUser,
        displayName: displayName.trim(),
        displayNameAr: displayName.trim(),
        pin: pin.trim(),
        isAdmin: isFirstEverMember, // Strictly 1 Group Admin exists
        avatarIcon: avatarIcon,
        avatarTone: avatarTone,
        startWeight: cleanStartWeight,
        currentWeight: cleanStartWeight,
        targetWeight: StatsCalculator.roundOne(targetWeight),
        annualFreeDaysTotal: StatsCalculator.baseAnnualFreeDays,
        freeDaysUsed: 0,
        manualFreeDaysUsed: 0,
        autoFreeDaysDeducted: 0,
        isMonthlyChampion: false,
        monthlyWinsCount: 0,
        isRecordHolder: false,
        bonusDaysWon: 0,
        calorieProfile: calorieProfile ?? CalorieProfile.defaultProfile,
        dailyMealTemplates: StatsCalculator.defaultDailyMealTemplates,
        logs: [initialWeightLog],
        joinedAt: _todayIso,
      ),
      violationsPerFreeDay: _group.violationsPerFreeDay,
    );

    _group = _group.copyWith(
      isDemoMode: false,
      members: [..._group.members, member],
      activeMemberId: member.id,
    );
    _activeTab = ScreenTab.leaderboard;
    final initialStanding = _standingFor(member.id);
    if (initialStanding != null) {
      _lastSeenRanks[member.id] = initialStanding.rank;
      unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
    }
    _activeOvertakenAlert = null;
    _pendingWelcomeBanner = (
      memberName: member.localizedName(_locale),
      groupName: _group.localizedName(_locale),
      sex: member.calorieProfile.sex,
      dailyCalories: CalorieCalculator.calculateDailyCalories(
        cleanStartWeight,
        member.calorieProfile,
      ),
      targetWeightKg: member.targetWeight,
    );
    _commitMutation(
      SyncOpKind.member,
      'Added member ${member.displayName}',
      'إضافة عضو جديد ${member.displayNameAr}',
    );
    return (ok: true, errorCode: null);
  }

  List<RankedMember> getRankedMembers({bool sortByGoal = false}) {
    final enriched = _group.members
        .map(
          (m) => (
            member: m,
            stats: StatsCalculator.computeMemberStats(
              m,
              violationsPerFreeDay: _group.violationsPerFreeDay,
            ),
          ),
        )
        .toList();

    enriched.sort((a, b) {
      if (sortByGoal) {
        if (b.stats.goalPercent != a.stats.goalPercent) {
          return b.stats.goalPercent.compareTo(a.stats.goalPercent);
        }
        return b.stats.totalPoints.compareTo(a.stats.totalPoints);
      }
      if (b.stats.totalPoints != a.stats.totalPoints) {
        return b.stats.totalPoints.compareTo(a.stats.totalPoints);
      }
      return b.stats.goalPercent.compareTo(a.stats.goalPercent);
    });

    return [
      for (var i = 0; i < enriched.length; i++)
        RankedMember(
          member: enriched[i].member,
          stats: enriched[i].stats,
          rank: i + 1,
        ),
    ];
  }

  void _mutateCurrentMember(
    MemberProfile Function(MemberProfile member) updater,
  ) {
    final activeId = _group.activeMemberId;
    if (activeId == null) return;
    _group = _group.copyWith(
      members: _group.members.map((m) {
        if (m.id != activeId) return m;
        return StatsCalculator.recomputeMemberDerivedFields(
          updater(m),
          violationsPerFreeDay: _group.violationsPerFreeDay,
        );
      }).toList(),
    );
  }

  /// Logs a new weigh-in and returns full rank & weight outcome so the UI can
  /// celebrate weight drops, congratulate rank-ups, and motivate close rivalries.
  WeightLogOutcome logWeight(double weightKg, {String? note}) {
    final active = currentMember;
    final prevWeight = active?.currentWeight ?? weightKg;
    final oldStanding = active != null ? _standingFor(active.id) : null;
    final oldRank = oldStanding?.rank ?? 1;

    final cleanWeight = StatsCalculator.roundOne(weightKg);
    final delta = StatsCalculator.roundOne(cleanWeight - prevWeight);
    final entry = LogEntry(
      id: 'w_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.weight,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      weight: cleanWeight,
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : null,
    );
    _mutateCurrentMember(
      (m) => m.copyWith(
        clearAdminWeightOverride: true,
        logs: [entry, ...m.logs],
      ),
    );

    final updatedMember = currentMember;
    final newStanding =
        updatedMember != null ? _standingFor(updatedMember.id) : null;
    final newRank = newStanding?.rank ?? oldRank;
    if (updatedMember != null) {
      if (newRank <= oldRank) {
        _lastSeenRanks[updatedMember.id] = newRank;
        _activeOvertakenAlert = null;
        unawaited(_repository.saveLastSeenRanks(_lastSeenRanks));
      } else {
        _refreshRankAlertForCurrentMember();
      }
    }

    _commitMutation(
      SyncOpKind.weight,
      'Weigh-in: $cleanWeight kg',
      'تسجيل وزن: $cleanWeight كجم',
    );

    return WeightLogOutcome(
      deltaKg: delta,
      newWeightKg: updatedMember?.currentWeight ?? cleanWeight,
      oldRank: oldRank,
      newRank: newRank,
      goalPercent: currentStats?.goalPercent ?? 0,
      messageIndex: _nextMotivationIndex(),
      aheadRivalName: newStanding?.ahead?.member.localizedName(_locale),
      aheadRivalRank: newStanding?.ahead?.rank,
      pointsGapToAhead: newStanding?.gapToAhead,
    );
  }

  /// Claims the escalating tier reward for an earned trophy:
  /// - Bronze:   +50 pts
  /// - Silver:   +150 pts + 1 Calorie Shield
  /// - Gold:     +400 pts + 1 Bonus Free Day + 7-day ×2 Calorie Boost
  /// - Champion: +800 pts + 2 Bonus Free Days + Legendary Aura & Custom Title
  TierRewardSpec? claimTrophyReward(TrophyId id) {
    final member = currentMember;
    final stats = currentStats;
    if (member == null || stats == null) return null;
    final def = TrophyEngine.findById(id);
    if (def == null) return null;
    if (!def.isEarned(member, stats, _group)) return null;
    if (member.claimedTrophyIds.contains(id.jsonValue)) return null;

    final reward = def.reward;
    String? nextBoostUntil = member.doubleCalorieBoostUntil;
    if (reward.doubleBoostDays > 0) {
      final now = DateTime.now();
      final currentEnd =
          nextBoostUntil != null ? DateTime.tryParse(nextBoostUntil) : null;
      final base =
          (currentEnd != null && currentEnd.isAfter(now)) ? currentEnd : now;
      nextBoostUntil = StatsCalculator.formatDateIso(
        base.add(Duration(days: reward.doubleBoostDays)),
      );
    }

    _mutateCurrentMember(
      (m) => m.copyWith(
        claimedTrophyIds: [...m.claimedTrophyIds, id.jsonValue],
        rewardPointsEarned: m.rewardPointsEarned + reward.bonusPoints,
        rewardFreeDaysEarned: m.rewardFreeDaysEarned + reward.bonusFreeDays,
        calorieShieldsCount: m.calorieShieldsCount + reward.calorieShields,
        doubleCalorieBoostUntil: nextBoostUntil,
      ),
    );
    _commitMutation(
      SyncOpKind.reward,
      'Claimed ${id.jsonValue} reward (+${reward.bonusPoints} pts)',
      'استلام مكافأة إنجاز (+${reward.bonusPoints} نقطة)',
    );
    return reward;
  }

  /// Spends 1 Calorie Shield to protect today from over-calorie Free Day deduction.
  bool activateCalorieShieldToday() {
    final member = currentMember;
    if (member == null) return false;
    if (member.calorieShieldsCount <= 0) return false;
    if (member.shieldedDates.contains(_todayIso)) return false;

    _mutateCurrentMember(
      (m) => m.copyWith(
        calorieShieldsCount: m.calorieShieldsCount - 1,
        shieldedDates: [...m.shieldedDates, _todayIso],
      ),
    );
    _commitMutation(
      SyncOpKind.shield,
      'Activated Calorie Shield for $_todayIso',
      'تفعيل درع حماية السعرات ليوم $_todayIso',
    );
    return true;
  }

  /// Sets the Champion custom flair title displayed on the Leaderboard.
  void updateCustomTitle(String rawTitle) {
    final clean = rawTitle.trim();
    _mutateCurrentMember(
      (m) => clean.isEmpty
          ? m.copyWith(clearCustomTitle: true)
          : m.copyWith(
              customTitle: clean.length > 24 ? clean.substring(0, 24) : clean,
            ),
    );
    _commitMutation(
      SyncOpKind.profile,
      'Updated custom champion title',
      'تحديث اللقب الخاص للبطل',
    );
  }

  /// Connects a brand-new or existing phone to a group hosted on the same LAN
  /// using a short IP (e.g. `192.168.1.10`) or full URL, pulling and merging
  /// the group's real data immediately.
  Future<({bool ok, String? errorCode})> joinGroupOverLan(
    String rawIpOrUrl,
  ) async {
    final uri = LanSyncService.parseAllowedLanUri(rawIpOrUrl);
    if (uri == null) {
      return (ok: false, errorCode: 'external_url_blocked');
    }

    _isSyncing = true;
    notifyListeners();
    final res = await _repository.pullFromLan(uri.toString());
    _isSyncing = false;

    if (!res.ok || res.mergedState == null) {
      _lanReachable = false;
      notifyListeners();
      return (ok: false, errorCode: res.errorCode ?? 'lan_unreachable');
    }

    _group = _repository.mergeGroupStates(_group, res.mergedState!);
    _syncConfig = _syncConfig.copyWith(
      lanEndpoint: uri.toString(),
      offlineSimulated: false,
      lastSyncedAt: res.syncedAt ?? DateTime.now().millisecondsSinceEpoch,
    );
    _lanReachable = true;

    await _repository.saveGroupState(_group);
    await _repository.saveSyncConfig(_syncConfig);
    notifyListeners();
    return (ok: true, errorCode: null);
  }

  bool useFreeDay({String? note}) {
    final stats = currentStats;
    if (stats == null || stats.freeDaysRemaining <= 0) return false;
    final entry = LogEntry(
      id: 'f_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.freeDay,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : null,
    );
    _mutateCurrentMember((m) => m.copyWith(logs: [entry, ...m.logs]));
    _commitMutation(
      SyncOpKind.freeDay,
      'Used 1 Annual Free Day',
      'استخدام يوم مجاني واحد',
    );
    return true;
  }

  void updateViolationsThreshold(int threshold) {
    final clean = threshold.clamp(1, 10);
    _group = _group.copyWith(
      violationsPerFreeDay: clean,
      members: _group.members
          .map(
            (m) => StatsCalculator.recomputeMemberDerivedFields(
              m,
              violationsPerFreeDay: clean,
            ),
          )
          .toList(),
    );
    _commitMutation(
      SyncOpKind.settings,
      'Violation rule: every $clean = 1 Free Day',
      'قاعدة المخالفات: كل $clean = يوم مجاني',
    );
  }

  void deleteLog(String logId) {
    _mutateCurrentMember(
      (m) => m.copyWith(logs: m.logs.where((l) => l.id != logId).toList()),
    );
    _commitMutation(SyncOpKind.undo, 'Removed log entry', 'التراجع عن سجل');
  }

  void updateCalorieProfile(CalorieProfile profile) {
    _mutateCurrentMember((m) => m.copyWith(calorieProfile: profile));
    _commitMutation(
      SyncOpKind.profile,
      'Updated calorie profile',
      'تحديث بيانات حاسبة السعرات',
    );
  }

  void logRecipeMeal(Recipe recipe) {
    final entry = LogEntry(
      id: 'meal_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.meal,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      recipeId: recipe.id,
      recipeName: recipe.name,
      recipeNameAr: recipe.nameAr,
      calories: recipe.calories,
      carbs: recipe.carbs,
      fat: recipe.fat,
      protein: recipe.protein,
    );
    _mutateCurrentMember((m) => m.copyWith(logs: [entry, ...m.logs]));
    _commitMutation(
      SyncOpKind.meal,
      'Meal: ${recipe.name} (${recipe.calories} kcal)',
      'وجبة: ${recipe.nameAr} (${recipe.calories} سعرة)',
    );
  }

  void logCustomMeal({
    String? name,
    required int calories,
    required bool saveToChecklist,
    required String defaultName,
  }) {
    final member = currentMember;
    if (member == null || calories <= 0) return;

    final cleanName =
        (name != null && name.trim().isNotEmpty) ? name.trim() : defaultName;
    final existing = StatsCalculator.resolveMemberMealTemplates(member);
    final canSaveTemplate =
        saveToChecklist &&
        existing.length < StatsCalculator.maxDailyMealTemplates;
    final templateId =
        canSaveTemplate ? 'tpl_${DateTime.now().microsecondsSinceEpoch}' : null;

    final entry = LogEntry(
      id: 'cmeal_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.meal,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      templateId: templateId,
      recipeName: cleanName,
      recipeNameAr: cleanName,
      calories: calories,
    );

    final nextTemplates = templateId != null
        ? [
            ...existing,
            DailyMealTemplate(
              id: templateId,
              name: cleanName,
              nameAr: cleanName,
              calories: calories,
            ),
          ]
        : null;

    _mutateCurrentMember(
      (m) => m.copyWith(
        dailyMealTemplates: nextTemplates,
        logs: [entry, ...m.logs],
      ),
    );
    _commitMutation(
      SyncOpKind.meal,
      'Custom meal: $cleanName ($calories kcal)',
      'وجبة مخصصة: $cleanName ($calories سعرة)',
    );
  }

  /// One-tap checkbox toggle: deducts calories when checked, refunds when unchecked.
  /// Returns `true` if checked (deducted), `false` if unchecked (refunded).
  bool toggleDailyMealTemplate(DailyMealTemplate template) {
    final member = currentMember;
    if (member == null) return false;
    final alreadyChecked = member.logs.any(
      (l) =>
          l.type == LogEntryType.meal &&
          l.date == _todayIso &&
          l.templateId == template.id,
    );

    if (alreadyChecked) {
      _mutateCurrentMember(
        (m) => m.copyWith(
          logs: m.logs
              .where(
                (l) =>
                    !(l.type == LogEntryType.meal &&
                        l.date == _todayIso &&
                        l.templateId == template.id),
              )
              .toList(),
        ),
      );
      _commitMutation(
        SyncOpKind.undo,
        'Unchecked daily meal: ${template.name}',
        'إلغاء وجبة يومية: ${template.nameAr ?? template.name}',
      );
      return false;
    } else {
      final entry = LogEntry(
        id: 'dmeal_${DateTime.now().microsecondsSinceEpoch}',
        type: LogEntryType.meal,
        date: _todayIso,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        templateId: template.id,
        recipeName: template.name,
        recipeNameAr: template.nameAr ?? template.name,
        calories: template.calories,
      );
      _mutateCurrentMember((m) => m.copyWith(logs: [entry, ...m.logs]));
      _commitMutation(
        SyncOpKind.meal,
        'Daily meal: ${template.name} (${template.calories} kcal)',
        'وجبة يومية: ${template.nameAr ?? template.name} (${template.calories} سعرة)',
      );
      return true;
    }
  }

  void saveDailyMealTemplates(List<DailyMealTemplate> templates) {
    final bounded = templates
        .take(StatsCalculator.maxDailyMealTemplates)
        .toList();
    _mutateCurrentMember((m) => m.copyWith(dailyMealTemplates: bounded));
    _commitMutation(
      SyncOpKind.profile,
      'Updated daily meal checklist',
      'تحديث قائمة الوجبات اليومية',
    );
  }

  void logExercise(int burnedCalories, {String? note}) {
    if (burnedCalories <= 0) return;
    final entry = LogEntry(
      id: 'ex_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.exercise,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      burnedCalories: burnedCalories,
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : null,
    );
    _mutateCurrentMember((m) => m.copyWith(logs: [entry, ...m.logs]));
    _commitMutation(
      SyncOpKind.exercise,
      'Workout: +$burnedCalories kcal burned',
      'تمرين: +$burnedCalories سعرة محروقة',
    );
  }

  /// Crowns the current #1 member as exclusive Monthly Champion:
  /// 1. Increments winner's `monthlyWinsCount` & awards +1 Bonus Free Day.
  /// 2. Strictly revokes `isMonthlyChampion` from ALL previous holders first.
  /// 3. Recomputes exclusive `Record Holder` title for highest `monthlyWinsCount`.
  MemberProfile? awardMonthlyWinner() {
    if (currentMember?.isAdmin != true) return null;
    final ranked = getRankedMembers();
    if (ranked.isEmpty) return null;
    final winner = ranked.first;

    final bonusEntry = LogEntry(
      id: 'bonus_${DateTime.now().microsecondsSinceEpoch}',
      type: LogEntryType.bonusDay,
      date: _todayIso,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      note: _locale == AppLocale.ar
          ? 'بطل ${_group.currentCycleMonth}'
          : 'Champion ${_group.currentCycleMonth}',
    );

    final awardRecord = MonthlyAwardRecord(
      id: 'aw_${DateTime.now().microsecondsSinceEpoch}',
      monthLabel: _group.currentCycleMonth,
      winnerId: winner.member.id,
      winnerName: winner.member.displayName,
      winnerNameAr: winner.member.displayNameAr,
      points: winner.stats.totalPoints,
      goalPercent: winner.stats.goalPercent,
      awardedAt: _todayIso,
    );

    final updatedMembers = _group.members.map((m) {
      if (m.id != winner.member.id) return m;
      return StatsCalculator.recomputeMemberDerivedFields(
        m.copyWith(
          monthlyWinsCount: m.monthlyWinsCount + 1,
          bonusDaysWon: m.bonusDaysWon + 1,
          logs: [bonusEntry, ...m.logs],
        ),
        violationsPerFreeDay: _group.violationsPerFreeDay,
      );
    }).toList();

    final champPass = StatsCalculator.enforceSingleMonthlyChampion(
      updatedMembers,
      winner.member.id,
    );
    final recordPass = StatsCalculator.recomputeRecordHolder(
      champPass.members,
      _group.recordHolderId,
      preferredWinnerId: winner.member.id,
    );

    _group = _group.copyWith(
      currentCycleMonth: StatsCalculator.nextMonthYm(_group.currentCycleMonth),
      monthlyChampionId: champPass.monthlyChampionId,
      recordHolderId: recordPass.recordHolderId,
      members: recordPass.members,
      awardHistory: [awardRecord, ..._group.awardHistory],
    );

    _commitMutation(
      SyncOpKind.award,
      'Crowned Monthly Champion: ${winner.member.displayName} (+1 Free Day)',
      'تتويج بطل الشهر: ${winner.member.displayNameAr} (+1 يوم مجاني)',
    );
    return winner.member;
  }

  void awardAnnualLegend(String memberId) {
    if (currentMember?.isAdmin != true) return;
    final target = _group.members.where((m) => m.id == memberId).firstOrNull;
    if (target == null) return;
    _group = _group.copyWith(annualLegendId: memberId);
    _commitMutation(
      SyncOpKind.admin,
      'Assigned Annual Legend to ${target.displayName}',
      'منح لقب أسطورة العام إلى ${target.displayNameAr}',
    );
  }

  void saveAdminEdit(AdminMemberUpdatePayload payload) {
    if (currentMember?.isAdmin != true) return;
    final target =
        _group.members.where((m) => m.id == payload.memberId).firstOrNull;
    if (target == null) return;

    final manualFreeUsed =
        target.logs.where((l) => l.type == LogEntryType.freeDay).length;
    final overCalDeduct = StatsCalculator.countOverCaloriePenaltyDays(
      logs: target.logs,
      weightKg: payload.targetWeightKg,
      profile: target.calorieProfile,
      todayDateIso: _todayIso,
      shieldedDates: target.shieldedDates,
    );
    final nextFreeAdj =
        payload.targetFreeDaysRemaining -
        (target.annualFreeDaysTotal - manualFreeUsed - overCalDeduct);

    final candidateNoPtsAdj = StatsCalculator.recomputeMemberDerivedFields(
      target.copyWith(
        adminWeightOverride: payload.targetWeightKg,
        adminFreeDaysAdjustment: nextFreeAdj,
        adminPointsAdjustment: 0,
      ),
      violationsPerFreeDay: _group.violationsPerFreeDay,
    );
    final baseStats = StatsCalculator.computeMemberStats(
      candidateNoPtsAdj,
      violationsPerFreeDay: _group.violationsPerFreeDay,
    );
    final nextPtsAdj = payload.targetNetPoints - baseStats.totalPoints;

    final cleanDisplayName =
        (payload.displayName != null && payload.displayName!.trim().isNotEmpty)
            ? payload.displayName!.trim()
            : null;
    final cleanUsername =
        (payload.username != null && payload.username!.trim().isNotEmpty)
            ? payload.username!.trim().toLowerCase()
            : null;
    final usernameConflict = cleanUsername != null &&
        _group.members.any(
          (m) =>
              m.id != payload.memberId &&
              m.username.toLowerCase() == cleanUsername,
        );
    final cleanPin =
        (payload.pin != null && payload.pin!.trim().length == 4)
            ? payload.pin!.trim()
            : null;

    final updatedTarget = StatsCalculator.recomputeMemberDerivedFields(
      candidateNoPtsAdj.copyWith(
        displayName: cleanDisplayName ?? target.displayName,
        displayNameAr: cleanDisplayName ?? target.displayNameAr,
        username: (!usernameConflict && cleanUsername != null)
            ? cleanUsername
            : target.username,
        pin: cleanPin ?? target.pin,
        adminPointsAdjustment: nextPtsAdj,
        monthlyWinsCount: math.max(0, payload.targetMonthlyWinsCount),
      ),
      violationsPerFreeDay: _group.violationsPerFreeDay,
    );

    String? desiredChampId = _group.monthlyChampionId;
    if (payload.isMonthlyChampion) {
      desiredChampId = payload.memberId;
    } else if (desiredChampId == payload.memberId) {
      desiredChampId = null;
    }

    String? desiredLegendId = _group.annualLegendId;
    if (payload.isAnnualLegend) {
      desiredLegendId = payload.memberId;
    } else if (desiredLegendId == payload.memberId) {
      desiredLegendId = null;
    }

    final replacedMembers = _group.members
        .map((m) => m.id == payload.memberId ? updatedTarget : m)
        .toList();
    final champPass = StatsCalculator.enforceSingleMonthlyChampion(
      replacedMembers,
      desiredChampId,
    );
    final recordPass = StatsCalculator.recomputeRecordHolder(
      champPass.members,
      _group.recordHolderId,
    );

    _group = _group.copyWith(
      monthlyChampionId: champPass.monthlyChampionId,
      clearMonthlyChampionId: champPass.monthlyChampionId == null,
      recordHolderId: recordPass.recordHolderId,
      clearRecordHolderId: recordPass.recordHolderId == null,
      annualLegendId: desiredLegendId,
      clearAnnualLegendId: desiredLegendId == null,
      members: recordPass.members,
    );

    _commitMutation(
      SyncOpKind.admin,
      'Admin updated ${target.displayName}',
      'تعديل بيانات ${target.displayNameAr} بواسطة المشرف',
    );
  }

  String exportBackupJson() => _repository.exportBackupJson(_group);

  String exportCompactSyncCode() => _repository.exportCompactSyncCode(_group);

  String exportShareMessage() =>
      _repository.exportShareMessage(_group, _locale);

  bool importBackupJson(String rawJson) {
    final parsed = _repository.parseBackupJson(rawJson);
    if (parsed == null) return false;
    _group = _repository.mergeGroupStates(_group, parsed);
    _refreshRankAlertForCurrentMember();
    notifyListeners();
    unawaited(_repository.saveGroupState(_group));
    return true;
  }

  // ===== LAN-Only Offline Queue & Sync =====

  void _commitMutation(SyncOpKind kind, String summary, String summaryAr) {
    final op = PendingSyncOp(
      id: 'op_${DateTime.now().microsecondsSinceEpoch}',
      kind: kind,
      summary: summary,
      summaryAr: summaryAr,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );

    _syncConfig = _syncConfig.copyWith(
      pendingOps: [op, ..._syncConfig.pendingOps].take(50).toList(),
    );

    notifyListeners();
    unawaited(_repository.saveGroupState(_group));
    unawaited(_repository.saveSyncConfig(_syncConfig));

    if (lanOnline) {
      unawaited(flushSyncQueue());
    }
  }

  Future<({bool ok, String? errorCode})> flushSyncQueue() async {
    if (_syncConfig.offlineSimulated) {
      return (ok: false, errorCode: 'offline_simulated');
    }
    if (_syncConfig.pendingOps.isEmpty &&
        _syncConfig.lanEndpoint.trim().isEmpty) {
      return (ok: true, errorCode: null);
    }

    _isSyncing = true;
    notifyListeners();

    final result = await _repository.pushQueueToLan(_group, _syncConfig);
    if (_isDisposed) return (ok: false, errorCode: 'disposed');
    _isSyncing = false;

    if (result.ok) {
      _lanReachable = true;
      if (result.mergedState != null) {
        _group = _repository.mergeGroupStates(_group, result.mergedState!);
        _refreshRankAlertForCurrentMember();
        await _repository.saveGroupState(_group);
      }
      _syncConfig = _syncConfig.copyWith(
        pendingOps: const [],
        lastSyncedAt: result.syncedAt ?? DateTime.now().millisecondsSinceEpoch,
      );
      await _repository.saveSyncConfig(_syncConfig);
      if (!_isDisposed) notifyListeners();
      return (ok: true, errorCode: null);
    } else {
      _lanReachable = false;
      if (!_isDisposed) notifyListeners();
      return (ok: false, errorCode: result.errorCode);
    }
  }

  Future<void> toggleSimulateOffline() async {
    final nextOffline = !_syncConfig.offlineSimulated;
    _syncConfig = _syncConfig.copyWith(offlineSimulated: nextOffline);
    await _repository.saveSyncConfig(_syncConfig);
    notifyListeners();

    if (!nextOffline) {
      _lanReachable = await _repository.checkLanReachable(_syncConfig);
      notifyListeners();
      if (_lanReachable && _syncConfig.pendingOps.isNotEmpty) {
        await flushSyncQueue();
      }
    }
  }

  /// Updates the optional LAN endpoint (accepts short IP like `192.168.1.10`).
  /// Rejects any external internet URL.
  Future<bool> setLanEndpoint(String rawUrl) async {
    final trimmed = rawUrl.trim();
    String normalized = '';
    if (trimmed.isNotEmpty) {
      final parsed = LanSyncService.parseAllowedLanUri(trimmed);
      if (parsed == null) return false;
      normalized = parsed.toString();
    }
    _syncConfig = _syncConfig.copyWith(lanEndpoint: normalized);
    await _repository.saveSyncConfig(_syncConfig);
    _lanReachable = await _repository.checkLanReachable(_syncConfig);
    notifyListeners();
    return true;
  }

  Future<List<String>> toggleLanHostServer({int? port}) async {
    if (isHostingLanServer) {
      await _repository.lanSyncService.stopHostServer();
      _hostedUrls = const [];
      notifyListeners();
      return const [];
    }
    final urls = await _repository.lanSyncService.startHostServer(
      port: port ?? _syncConfig.hostServerPort,
      stateProvider: () => _group,
      onIncomingState: (incoming) async {
        _group = _repository.mergeGroupStates(_group, incoming);
        _refreshRankAlertForCurrentMember();
        await _repository.saveGroupState(_group);
        await _repository.saveSyncConfig(_syncConfig);
        notifyListeners();
      },
    );
    _hostedUrls = urls;
    notifyListeners();
    return urls;
  }
}
