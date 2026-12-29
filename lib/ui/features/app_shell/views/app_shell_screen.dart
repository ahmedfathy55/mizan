import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/celebration_overlay.dart';
import '../../../core/widgets/lan_sync_modal.dart';
import '../../../core/widgets/screen_help_modal.dart';
import '../../../core/widgets/share_sync_sheet.dart';
import '../../leaderboard/views/leaderboard_screen.dart';
import '../../meals/views/meals_screen.dart';
import '../../tracker/views/tracker_screen.dart';
import '../../trophies/views/trophies_screen.dart';
import '../view_models/mizan_view_model.dart';

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  bool _popupOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWeighInAlert());
  }

  @override
  void didUpdateWidget(covariant AppShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowWeighInAlert());
  }

  Future<void> _maybeShowWeighInAlert() async {
    if (!mounted || _popupOpen) return;
    final vm = widget.viewModel;

    // 1. Show Welcome-to-Championship celebration for newly joined/created members
    if (vm.hasPendingWelcomeBanner) {
      final banner = vm.consumePendingWelcomeBanner();
      if (banner != null) {
        _popupOpen = true;
        await CelebrationDialog.showWelcomeToChampionship(
          context,
          locale: vm.locale,
          sex: banner.sex,
          memberName: banner.memberName,
          groupName: banner.groupName,
          dailyCalories: banner.dailyCalories,
          targetWeightKg: banner.targetWeightKg,
        );
        _popupOpen = false;
        return;
      }
    }

    // 2. Show Monthly Weigh-In Reminder popup if due/overdue
    if (!vm.shouldShowWeighInPopup) return;
    final status = vm.currentWeighInStatus;
    if (status == null) return;

    _popupOpen = true;
    final s = AppStrings(vm.locale);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(
          Icons.notifications_active_rounded,
          color: MizanColors.goldLight,
          size: 36,
        ),
        title: Text(
          status.isDueToday ? s.weighInDueTodayTitle : s.weighInOverdueTitle,
          textAlign: TextAlign.center,
        ),
        content: Text(
          s.weighInDueBody(status.weighInDay),
          textAlign: TextAlign.center,
          style: TextStyle(color: MizanColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () {
              vm.dismissWeighInPopupForToday();
              Navigator.of(ctx).pop();
            },
            child: Text(s.weighInLaterBtn),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: MizanColors.gold,
              foregroundColor: MizanColors.onAccent,
            ),
            onPressed: () {
              vm.dismissWeighInPopupForToday();
              vm.selectTab(ScreenTab.tracker);
              Navigator.of(ctx).pop();
            },
            icon: const Icon(Icons.scale_rounded, size: 18),
            label: Text(s.weighInNowBtn),
          ),
        ],
      ),
    );
    _popupOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final s = AppStrings(viewModel.locale);
    final pendingCount = viewModel.syncConfig.pendingOps.length;
    final onlineSynced = viewModel.lanOnline && pendingCount == 0;

    final body = switch (viewModel.activeTab) {
      ScreenTab.leaderboard => LeaderboardScreen(viewModel: viewModel),
      ScreenTab.tracker => TrackerScreen(viewModel: viewModel),
      ScreenTab.meals => MealsScreen(viewModel: viewModel),
      ScreenTab.trophies => TrophiesScreen(viewModel: viewModel),
    };

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Text(
          s.brand,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
        actions: [
          // Compact LAN-only Sync status pill (zero overflow even on 320px phones)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => LanSyncModal.show(context, viewModel),
              child: Tooltip(
                message: viewModel.isSyncing
                    ? s.lanSyncing
                    : onlineSynced
                        ? s.lanSynced
                        : '${s.lanOffline}${pendingCount > 0 ? ' ($pendingCount)' : ''}',
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: onlineSynced
                        ? MizanColors.emeraldSoft
                        : MizanColors.goldSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: onlineSynced
                          ? MizanColors.emerald.withValues(alpha: 0.55)
                          : MizanColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        viewModel.lanOnline
                            ? Icons.wifi_rounded
                            : Icons.wifi_off_rounded,
                        size: 15,
                        color: onlineSynced
                            ? MizanColors.emeraldLight
                            : MizanColors.goldLight,
                      ),
                      if (pendingCount > 0) ...[
                        const SizedBox(width: 4),
                        Text(
                          '$pendingCount',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: MizanColors.goldLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            tooltip: s.shareSheetTitle,
            onPressed: () => ShareSyncSheet.show(context, viewModel),
            icon: Icon(
              Icons.share_rounded,
              size: 19,
              color: MizanColors.sky,
            ),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            constraints: const BoxConstraints(minWidth: 32, minHeight: 36),
            tooltip: viewModel.isDarkMode
                ? (viewModel.locale == AppLocale.ar
                      ? 'الوضع النهاري'
                      : 'Light Mode')
                : (viewModel.locale == AppLocale.ar
                      ? 'الوضع الليلي'
                      : 'Dark Mode'),
            onPressed: viewModel.toggleThemeMode,
            icon: Icon(
              viewModel.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 19,
              color: MizanColors.goldLight,
            ),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            tooltip: viewModel.locale == AppLocale.ar
                ? 'شرح الصفحة'
                : 'Screen Guide',
            onPressed: () => ScreenHelpModal.show(
              context,
              topic: ScreenHelpTopic.fromTab(viewModel.activeTab),
              locale: viewModel.locale,
            ),
            icon: Icon(
              Icons.help_outline_rounded,
              size: 19,
              color: MizanColors.emeraldLight,
            ),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            tooltip: s.switchLang,
            onPressed: viewModel.toggleLocale,
            icon: const Icon(Icons.language_rounded, size: 19),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            constraints: const BoxConstraints(minWidth: 34, minHeight: 36),
            tooltip: s.lockAccount,
            onPressed: viewModel.lockAccount,
            icon: const Icon(Icons.logout_rounded, size: 19),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: body,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: MizanColors.borderSubtle, width: 1.2),
          ),
        ),
        child: NavigationBar(
          selectedIndex: viewModel.activeTab.index,
          onDestinationSelected: (idx) =>
              viewModel.selectTab(ScreenTab.values[idx]),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.emoji_events_outlined),
              selectedIcon: const Icon(Icons.emoji_events_rounded),
              label: s.navLeaderboard,
            ),
            NavigationDestination(
              icon: const Icon(Icons.scale_outlined),
              selectedIcon: const Icon(Icons.scale_rounded),
              label: s.navTracker,
            ),
            NavigationDestination(
              icon: const Icon(Icons.restaurant_menu_outlined),
              selectedIcon: const Icon(Icons.restaurant_menu_rounded),
              label: s.navMeals,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: viewModel.unclaimedRewardsCount > 0,
                backgroundColor: MizanColors.gold,
                textColor: MizanColors.isDark
                    ? const Color(0xFF060A0F)
                    : Colors.white,
                label: Text('${viewModel.unclaimedRewardsCount}'),
                child: const Icon(Icons.military_tech_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: viewModel.unclaimedRewardsCount > 0,
                backgroundColor: MizanColors.gold,
                textColor: MizanColors.isDark
                    ? const Color(0xFF060A0F)
                    : Colors.white,
                label: Text('${viewModel.unclaimedRewardsCount}'),
                child: const Icon(Icons.military_tech_rounded),
              ),
              label: s.navTrophies,
            ),
          ],
        ),
      ),
    );
  }
}
