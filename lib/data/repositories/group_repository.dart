import 'dart:convert';

import '../../domain/models/enums.dart';
import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';
import '../../domain/models/log_entry.dart';
import '../../domain/models/member_profile.dart';
import '../../domain/services/stats_calculator.dart';
import '../seed/initial_group_seed.dart';
import '../services/lan_sync_service.dart';
import '../services/local_storage_service.dart';

class GroupRepository {
  GroupRepository({
    required LocalStorageService storageService,
    required LanSyncService lanSyncService,
    bool seedDemoData = false,
  }) : _storageService = storageService,
       _lanSyncService = lanSyncService,
       _seedDemoData = seedDemoData;

  final LocalStorageService _storageService;
  final LanSyncService _lanSyncService;
  final bool _seedDemoData;

  LanSyncService get lanSyncService => _lanSyncService;

  Future<GroupState> loadGroupState() async {
    final stored = await _storageService.loadGroupState();
    if (stored == null) {
      final initial = _seedDemoData
          ? InitialGroupSeed.create()
          : InitialGroupSeed.createEmpty();
      await _storageService.saveGroupState(initial);
      return initial;
    }
    return normalizeGroupState(stored);
  }

  Future<void> saveGroupState(GroupState state) async {
    await _storageService.saveGroupState(state);
  }

  Future<AppLocale> loadLocale() => _storageService.loadLocale();

  Future<void> saveLocale(AppLocale locale) =>
      _storageService.saveLocale(locale);

  Future<AppThemeMode> loadThemeMode() => _storageService.loadThemeMode();

  Future<void> saveThemeMode(AppThemeMode mode) =>
      _storageService.saveThemeMode(mode);

  Future<LanSyncConfig> loadSyncConfig() => _storageService.loadSyncConfig();

  Future<void> saveSyncConfig(LanSyncConfig config) =>
      _storageService.saveSyncConfig(config);

  Future<Map<String, int>> loadLastSeenRanks() =>
      _storageService.loadLastSeenRanks();

  Future<void> saveLastSeenRanks(Map<String, int> ranks) =>
      _storageService.saveLastSeenRanks(ranks);

  /// Enforces all invariants on any loaded or imported state:
  /// - Strictly 1 designated Group Admin
  /// - Strictly max 1 active Monthly Champion
  /// - Strictly max 1 Record Holder (highest monthlyWinsCount > 0)
  /// - Recomputed derived weights, free days, and violation deductions
  GroupState normalizeGroupState(GroupState raw) {
    final threshold = raw.violationsPerFreeDay.clamp(1, 10);
    final singleAdminMembers = StatsCalculator.ensureSingleAdmin(
      raw.members
          .map(
            (m) => StatsCalculator.recomputeMemberDerivedFields(
              m,
              violationsPerFreeDay: threshold,
            ),
          )
          .toList(),
    );

    final ids = singleAdminMembers.map((m) => m.id).toSet();
    final seedChampId =
        (raw.monthlyChampionId != null && ids.contains(raw.monthlyChampionId))
            ? raw.monthlyChampionId
            : singleAdminMembers
                  .where((m) => m.isMonthlyChampion)
                  .map((m) => m.id)
                  .firstOrNull;

    final champPass = StatsCalculator.enforceSingleMonthlyChampion(
      singleAdminMembers,
      seedChampId,
    );
    final recordPass = StatsCalculator.recomputeRecordHolder(
      champPass.members,
      (raw.recordHolderId != null && ids.contains(raw.recordHolderId))
          ? raw.recordHolderId
          : null,
    );

    return raw.copyWith(
      violationsPerFreeDay: threshold,
      monthlyChampionId: champPass.monthlyChampionId,
      clearMonthlyChampionId: champPass.monthlyChampionId == null,
      recordHolderId: recordPass.recordHolderId,
      clearRecordHolderId: recordPass.recordHolderId == null,
      annualLegendId:
          (raw.annualLegendId != null && ids.contains(raw.annualLegendId))
              ? raw.annualLegendId
              : null,
      clearAnnualLegendId:
          raw.annualLegendId == null || !ids.contains(raw.annualLegendId),
      members: recordPass.members,
      activeMemberId:
          (raw.activeMemberId != null && ids.contains(raw.activeMemberId))
              ? raw.activeMemberId
              : null,
      clearActiveMemberId:
          raw.activeMemberId == null || !ids.contains(raw.activeMemberId),
    );
  }

  /// Deterministically merges two offline [GroupState] snapshots (for example,
  /// two friends' phones syncing over local Wi-Fi LAN or JSON backup) so logs
  /// and new members from BOTH devices are unified without overwriting each other.
  GroupState mergeGroupStates(GroupState local, GroupState incoming) {
    // If one side is an empty brand-new device, adopt the populated group directly.
    if (local.members.isEmpty && incoming.members.isNotEmpty) {
      return normalizeGroupState(incoming);
    }
    if (local.members.isNotEmpty && incoming.members.isEmpty) {
      return normalizeGroupState(local);
    }

    // If one side switched out of demo mode to a real group while the other is
    // still untouched demo mode, adopt the real group directly.
    if (local.isDemoMode && !incoming.isDemoMode) {
      return normalizeGroupState(incoming);
    }
    if (!local.isDemoMode && incoming.isDemoMode) {
      return normalizeGroupState(local);
    }

    final mergedMembersById = <String, MemberProfile>{
      for (final m in local.members) m.id: m,
    };

    for (final inc in incoming.members) {
      final existing = mergedMembersById[inc.id] ??
          mergedMembersById.values
              .where(
                (m) => m.username.toLowerCase() == inc.username.toLowerCase(),
              )
              .firstOrNull;
      if (existing == null) {
        mergedMembersById[inc.id] = inc;
      } else {
        // Merge logs by entry ID (union of both devices' logs)
        final mergedLogsById = <String, LogEntry>{
          for (final l in existing.logs) l.id: l,
          for (final l in inc.logs) l.id: l,
        };
        final mergedLogs = mergedLogsById.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final existingLatestTs =
            existing.logs.isNotEmpty ? existing.logs.first.createdAt : 0;
        final incLatestTs = inc.logs.isNotEmpty ? inc.logs.first.createdAt : 0;
        final preferIncomingProfile = incLatestTs > existingLatestTs;

        final mergedClaimed = {
          ...existing.claimedTrophyIds,
          ...inc.claimedTrophyIds,
        }.toList();
        final mergedShielded = {
          ...existing.shieldedDates,
          ...inc.shieldedDates,
        }.toList();

        mergedMembersById[existing.id] = existing.copyWith(
          displayName: preferIncomingProfile
              ? inc.displayName
              : existing.displayName,
          displayNameAr: preferIncomingProfile
              ? inc.displayNameAr
              : existing.displayNameAr,
          pin: preferIncomingProfile ? inc.pin : existing.pin,
          isAdmin: existing.isAdmin || inc.isAdmin,
          monthlyWinsCount: existing.monthlyWinsCount >= inc.monthlyWinsCount
              ? existing.monthlyWinsCount
              : inc.monthlyWinsCount,
          bonusDaysWon: existing.bonusDaysWon >= inc.bonusDaysWon
              ? existing.bonusDaysWon
              : inc.bonusDaysWon,
          claimedTrophyIds: mergedClaimed,
          rewardPointsEarned:
              existing.rewardPointsEarned >= inc.rewardPointsEarned
                  ? existing.rewardPointsEarned
                  : inc.rewardPointsEarned,
          rewardFreeDaysEarned:
              existing.rewardFreeDaysEarned >= inc.rewardFreeDaysEarned
                  ? existing.rewardFreeDaysEarned
                  : inc.rewardFreeDaysEarned,
          calorieShieldsCount: preferIncomingProfile
              ? inc.calorieShieldsCount
              : existing.calorieShieldsCount,
          shieldedDates: mergedShielded,
          doubleCalorieBoostUntil:
              (inc.doubleCalorieBoostUntil != null &&
                      (existing.doubleCalorieBoostUntil == null ||
                          inc.doubleCalorieBoostUntil!.compareTo(
                                existing.doubleCalorieBoostUntil!,
                              ) >
                              0))
                  ? inc.doubleCalorieBoostUntil
                  : existing.doubleCalorieBoostUntil,
          customTitle: preferIncomingProfile
              ? (inc.customTitle ?? existing.customTitle)
              : (existing.customTitle ?? inc.customTitle),
          calorieProfile: preferIncomingProfile
              ? inc.calorieProfile
              : existing.calorieProfile,
          dailyMealTemplates: preferIncomingProfile
              ? (inc.dailyMealTemplates ?? existing.dailyMealTemplates)
              : (existing.dailyMealTemplates ?? inc.dailyMealTemplates),
          logs: mergedLogs,
        );
      }
    }

    final mergedAwardsById = <String, MonthlyAwardRecord>{
      for (final a in local.awardHistory) a.id: a,
      for (final a in incoming.awardHistory) a.id: a,
    };

    return normalizeGroupState(
      local.copyWith(
        members: mergedMembersById.values.toList(),
        awardHistory: mergedAwardsById.values.toList(),
        isDemoMode: local.isDemoMode && incoming.isDemoMode,
      ),
    );
  }

  static const String compactSyncPrefix = 'MIZAN1:';

  String exportBackupJson(GroupState state) {
    return const JsonEncoder.withIndent('  ').convert(state.toJson());
  }

  /// Produces a single unbroken copy-pasteable sync token (`MIZAN1:...`) that
  /// works identically across Android, Mac Safari, iPhone, and WhatsApp/Telegram.
  String exportCompactSyncCode(GroupState state) {
    final compactJson = jsonEncode(state.toJson());
    final encoded = base64Url.encode(utf8.encode(compactJson));
    return '$compactSyncPrefix$encoded';
  }

  /// Wraps [exportCompactSyncCode] in a friendly ready-to-send WhatsApp/Telegram
  /// message. Recipients can copy the ENTIRE message and paste it directly.
  String exportShareMessage(GroupState state, AppLocale locale) {
    final code = exportCompactSyncCode(state);
    final name = state.localizedName(locale);
    final count = state.members.length;
    if (locale == AppLocale.en) {
      return '🏆 Mizan Group Sync — "$name" ($count members)\n'
          'Copy this entire message, open Mizan → Share/Sync → Paste & Merge:\n\n'
          '$code';
    }
    return '🏆 كود تحديث ومزامنة مجموعة «$name» ($count ${count == 1 ? 'عضو' : 'أعضاء'})\n'
        'انسخ هذه الرسالة بالكامل ثم افتح تطبيق ميزان ← أيقونة المشاركة ← لصق ودمج التحديث:\n\n'
        '$code';
  }

  /// Parses either a `MIZAN1:...` token (even when embedded inside a full
  /// WhatsApp/Telegram message) OR a legacy raw JSON backup string.
  GroupState? parseBackupJson(String rawInput) {
    try {
      final trimmed = rawInput.trim();
      if (trimmed.isEmpty) return null;

      String jsonPayload = trimmed;
      final tokenMatch = RegExp(
        r'MIZAN1:[A-Za-z0-9_\-=]+',
      ).firstMatch(trimmed);
      if (tokenMatch != null) {
        final b64 = tokenMatch.group(0)!.substring(compactSyncPrefix.length);
        final normalizedB64 = base64Url.normalize(b64);
        jsonPayload = utf8.decode(base64Url.decode(normalizedB64));
      }

      final decoded = jsonDecode(jsonPayload);
      if (decoded is! Map<String, dynamic>) return null;
      final parsed = GroupState.fromJson(decoded);
      if (parsed.members.isEmpty) return null;
      return normalizeGroupState(parsed);
    } catch (_) {
      return null;
    }
  }

  Future<bool> checkLanReachable(LanSyncConfig config) =>
      _lanSyncService.checkLanReachable(config);

  Future<LanSyncResult> pushQueueToLan(
    GroupState group,
    LanSyncConfig config,
  ) => _lanSyncService.pushQueueToLan(group, config);

  Future<LanSyncResult> pullFromLan(String endpoint) =>
      _lanSyncService.pullFromLan(endpoint);
}
