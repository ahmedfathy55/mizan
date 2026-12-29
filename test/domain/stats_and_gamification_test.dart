import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/repositories/group_repository.dart';
import 'package:mizan/data/seed/egyptian_recipes.dart';
import 'package:mizan/data/services/lan_sync_service.dart';
import 'package:mizan/data/services/local_storage_service.dart';
import 'package:mizan/domain/models/enums.dart';
import 'package:mizan/domain/models/log_entry.dart';
import 'package:mizan/domain/services/stats_calculator.dart';
import 'package:mizan/domain/services/trophy_engine.dart';
import 'package:mizan/ui/core/l10n/motivation_messages.dart';
import 'package:mizan/ui/features/app_shell/view_models/mizan_view_model.dart';

void main() {
  group('Achievements, Escalating Rewards, Workouts, Free Days & Admin', () {
    late MizanViewModel vm;

    setUp(() async {
      final repo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
        seedDemoData: true,
      );
      vm = MizanViewModel(repository: repo, enableTimers: false);
      await vm.initialize();
    });

    tearDown(() {
      vm.dispose();
    });

    test('contains all 46 offline Egyptian healthy recipes & 26 trophies (11 workout)', () {
      expect(egyptianRecipes.length, equals(46));
      expect(egyptianRecipes.map((r) => r.id).toSet().length, equals(46));
      expect(TrophyEngine.definitions.length, equals(26));
      expect(
        TrophyEngine.definitions.where((d) => d.isWorkout).length,
        equals(11),
      );
    });

    test('awards escalating tier rewards across Bronze, Silver, Gold, and Champions', () {
      vm.resetGroupForRealUsers(
        groupName: 'Fitness Squad',
        adminDisplayName: 'Ahmed',
        adminUsername: 'ahmed',
        adminPin: '1234',
        startWeight: 90,
        targetWeight: 80,
      );

      // Log 3 workouts totaling 1200 kcal (including a 650 kcal beast session!)
      vm.logExercise(350, note: 'Running');
      vm.logExercise(200, note: 'Cycling');
      vm.logExercise(650, note: 'HIIT Beast Session');

      final stats = vm.currentStats!;
      expect(stats.workoutCount, equals(3));
      expect(stats.totalBurnedCalories, equals(1200));
      expect(stats.maxSingleWorkoutBurn, equals(650));

      // Bronze workout trophy: workoutStarter (+50 pts)
      final ptsBefore = vm.currentStats!.totalPoints;
      final bronzeReward = vm.claimTrophyReward(TrophyId.workoutStarter);
      expect(bronzeReward, isNotNull);
      expect(bronzeReward!.bonusPoints, equals(50));
      expect(vm.currentStats!.totalPoints, equals(ptsBefore + 50));

      // Cannot claim the same trophy twice
      expect(vm.claimTrophyReward(TrophyId.workoutStarter), isNull);

      // Gold workout trophy: beastSession600 (+400 pts + 1 Free Day + 7-day ×2 boost)
      final freeBeforeGold = vm.currentStats!.freeDaysRemaining;
      final goldReward = vm.claimTrophyReward(TrophyId.beastSession600);
      expect(goldReward, isNotNull);
      expect(goldReward!.bonusPoints, equals(400));
      expect(goldReward.bonusFreeDays, equals(1));
      expect(goldReward.doubleBoostDays, equals(7));
      expect(vm.currentStats!.freeDaysRemaining, equals(freeBeforeGold + 1));
      expect(vm.currentStats!.hasActiveDoubleBoost, isTrue);

      // Silver trophy: goal5 (+150 pts + 1 Calorie Shield)
      vm.logWeight(89.0); // 10% of 10 kg goal -> earns goal5 (Silver)
      final silverReward = vm.claimTrophyReward(TrophyId.goal5);
      expect(silverReward, isNotNull);
      expect(silverReward!.bonusPoints, equals(150));
      expect(silverReward.calorieShields, equals(1));
      expect(vm.currentMember!.calorieShieldsCount, equals(1));

      // Activate Calorie Shield for today -> consumes 1 shield & protects today
      expect(vm.activateCalorieShieldToday(), isTrue);
      expect(vm.currentMember!.calorieShieldsCount, equals(0));
      expect(vm.isTodayShielded, isTrue);
    });

    test('strictly revokes Monthly Champion from previous holder & updates Record Holder', () {
      expect(vm.signIn('tariq', '1234'), isTrue);
      expect(vm.group.monthlyChampionId, equals('m_tariq'));
      expect(vm.group.recordHolderId, equals('m_tariq'));

      final lina = vm.group.members.firstWhere((m) => m.id == 'm_lina');
      final linaStats = StatsCalculator.computeMemberStats(lina);
      vm.saveAdminEdit(
        AdminMemberUpdatePayload(
          memberId: 'm_lina',
          targetWeightKg: lina.currentWeight,
          targetNetPoints: linaStats.totalPoints,
          targetFreeDaysRemaining: linaStats.freeDaysRemaining,
          targetMonthlyWinsCount: 2,
          isMonthlyChampion: true,
          isAnnualLegend: false,
        ),
      );

      final updatedTariq =
          vm.group.members.firstWhere((m) => m.id == 'm_tariq');
      final updatedLina = vm.group.members.firstWhere((m) => m.id == 'm_lina');

      final championCount =
          vm.group.members.where((m) => m.isMonthlyChampion).length;
      expect(championCount, equals(1));
      expect(updatedTariq.isMonthlyChampion, isFalse);
      expect(updatedLina.isMonthlyChampion, isTrue);
      expect(vm.group.monthlyChampionId, equals('m_lina'));

      final recordCount =
          vm.group.members.where((m) => m.isRecordHolder).length;
      expect(recordCount, equals(1));
      expect(updatedTariq.isRecordHolder, isFalse);
      expect(updatedLina.isRecordHolder, isTrue);
      expect(vm.group.recordHolderId, equals('m_lina'));
    });

    test('daily staple meal checklist toggles deduct and refund calories', () {
      expect(vm.signIn('tariq', '1234'), isTrue);
      final tpl = StatsCalculator.resolveMemberMealTemplates(
        vm.currentMember!,
      ).first;
      final beforeRemaining = vm.todayMealsSummary!.remainingCalories;

      expect(vm.toggleDailyMealTemplate(tpl), isTrue);
      expect(
        vm.todayMealsSummary!.remainingCalories,
        equals(beforeRemaining - tpl.calories),
      );

      expect(vm.toggleDailyMealTemplate(tpl), isFalse);
      expect(vm.todayMealsSummary!.remainingCalories, equals(beforeRemaining));
    });

    test('admin can delete non-admin member, cannot delete sole admin, and can reset to real group', () {
      expect(vm.signIn('tariq', '1234'), isTrue);
      final beforeCount = vm.group.members.length;

      expect(vm.deleteMember('m_tariq'), isFalse);
      expect(vm.group.members.length, equals(beforeCount));

      expect(vm.deleteMember('m_karim'), isTrue);
      expect(vm.group.members.length, equals(beforeCount - 1));
      expect(vm.group.members.any((m) => m.id == 'm_karim'), isFalse);

      vm.resetGroupForRealUsers(
        groupName: 'شلة الجيم',
        adminDisplayName: 'أحمد',
        adminUsername: 'ahmed',
        adminPin: '4321',
        startWeight: 90,
        targetWeight: 78,
        monthlyWeighInDay: 15,
      );
      expect(vm.group.isDemoMode, isFalse);
      expect(vm.group.members.length, equals(1));
      expect(vm.group.members.first.username, equals('ahmed'));
      expect(vm.group.members.first.isAdmin, isTrue);
      expect(vm.group.monthlyWeighInDay, equals(15));
    });

    test('deducts 1 Free Day when a finished past day exceeds calories with zero exercise unless shielded', () {
      vm.resetGroupForRealUsers(
        groupName: 'Test',
        adminDisplayName: 'Ahmed',
        adminUsername: 'ahmed',
        adminPin: '1234',
        startWeight: 85,
        targetWeight: 75,
      );
      final member = vm.currentMember!;

      // Day 1 (2026-12-20): ate 3500 kcal with NO exercise -> -1 Free Day
      // Day 2 (2026-12-21): ate 3500 kcal WITH 200 kcal exercise -> 0 deducted
      // Day 3 (2026-12-22): ate 3500 kcal on a manual Free Day -> 0 extra deducted
      // Day 4 (2026-12-23): ate 3500 kcal with NO exercise BUT shielded -> 0 deducted!
      // Day 5 (2026-12-27, today): ate 3500 kcal -> day not finished yet -> 0 deducted
      final withLogs = member.copyWith(
        shieldedDates: const ['2026-12-23'],
        logs: const [
          LogEntry(
            id: 'm1',
            type: LogEntryType.meal,
            date: '2026-12-20',
            createdAt: 1000,
            calories: 3500,
          ),
          LogEntry(
            id: 'm2',
            type: LogEntryType.meal,
            date: '2026-12-21',
            createdAt: 2000,
            calories: 3500,
          ),
          LogEntry(
            id: 'e2',
            type: LogEntryType.exercise,
            date: '2026-12-21',
            createdAt: 2100,
            burnedCalories: 200,
          ),
          LogEntry(
            id: 'm3',
            type: LogEntryType.meal,
            date: '2026-12-22',
            createdAt: 3000,
            calories: 3500,
          ),
          LogEntry(
            id: 'f3',
            type: LogEntryType.freeDay,
            date: '2026-12-22',
            createdAt: 3100,
          ),
          LogEntry(
            id: 'm4',
            type: LogEntryType.meal,
            date: '2026-12-23',
            createdAt: 3500,
            calories: 3500,
          ),
          LogEntry(
            id: 'm5',
            type: LogEntryType.meal,
            date: '2026-12-27',
            createdAt: 4000,
            calories: 3500,
          ),
        ],
      );

      final stats = StatsCalculator.computeMemberStats(
        withLogs,
        now: DateTime(2026, 12, 27, 15, 0),
      );
      expect(stats.overCalorieFreeDaysDeducted, equals(1));
      expect(stats.manualFreeDaysUsed, equals(1));
      expect(stats.freeDaysRemaining, equals(28));
    });

    test('default production repository starts completely clean with zero demo accounts', () async {
      final cleanRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );
      final cleanVm = MizanViewModel(repository: cleanRepo, enableTimers: false);
      await cleanVm.initialize();

      expect(cleanVm.group.isDemoMode, isFalse);
      expect(cleanVm.group.members, isEmpty);
      expect(cleanVm.currentMember, isNull);

      cleanVm.dispose();
    });

    test('rotates diverse gender-aware messages, detects rank-ups, and triggers overtaken alert', () {
      // 1. Verify gender-aware distinct rotating weight-loss messages
      final male0 = MotivationMessages.pickWeightLossMessage(
        locale: AppLocale.ar,
        sex: Sex.male,
        lostKg: 0.4,
        newWeightKg: 84.6,
        goalPercent: 10,
        index: 0,
      );
      final male1 = MotivationMessages.pickWeightLossMessage(
        locale: AppLocale.ar,
        sex: Sex.male,
        lostKg: 0.4,
        newWeightKg: 84.6,
        goalPercent: 10,
        index: 1,
      );
      final female0 = MotivationMessages.pickWeightLossMessage(
        locale: AppLocale.ar,
        sex: Sex.female,
        lostKg: 0.4,
        newWeightKg: 64.6,
        goalPercent: 10,
        index: 0,
      );
      expect(male0.title, isNot(equals(male1.title)));
      expect(male0.title, contains('يا بطل'));
      expect(female0.title, contains('يا بطلة'));

      // 2. Verify rank-up detection on weigh-in (Sara overtakes Tariq to #1!)
      expect(vm.signIn('tariq', '1234'), isTrue);
      final tariqInitialRank = vm
          .getRankedMembers()
          .firstWhere((r) => r.member.id == 'm_tariq')
          .rank;
      expect(vm.activeOvertakenAlert, isNull);

      // Switch to Sara (female, ranked lower) and drop weight to goal -> climbs to #1!
      expect(vm.signIn('sara', '4567'), isTrue);
      final saraOutcome = vm.logWeight(62.0, note: 'Reached goal!');
      expect(saraOutcome.lostWeight, isTrue);
      expect(saraOutcome.rankedUp, isTrue);
      expect(saraOutcome.newRank, equals(1));

      // 3. Tariq signs back in -> immediately receives OvertakenAlert!
      expect(vm.signIn('tariq', '1234'), isTrue);
      expect(vm.activeOvertakenAlert, isNotNull);
      expect(vm.activeOvertakenAlert!.myNewRank, greaterThan(tariqInitialRank));

      // Dismissing acknowledges new rank cleanly
      vm.dismissOvertakenAlert();
      expect(vm.activeOvertakenAlert, isNull);
    });
  });
}
