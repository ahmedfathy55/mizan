import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../../domain/services/trophy_engine.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/l10n/motivation_messages.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../../core/widgets/monthly_weigh_in_card.dart';
import '../../../core/widgets/points_rules_modal.dart';
import '../../../core/widgets/trophy_badge_icon.dart';
import '../../admin/views/admin_edit_member_modal.dart';
import '../../app_shell/view_models/mizan_view_model.dart';
import 'member_badges_modal.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _sortByGoal = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final currentMember = vm.currentMember;
    final currentStats = vm.currentStats;
    if (currentMember == null || currentStats == null) {
      return const SizedBox.shrink();
    }

    final ranked = vm.getRankedMembers(sortByGoal: _sortByGoal);
    final pointsRanked = vm.getRankedMembers(sortByGoal: false);
    final leader = pointsRanked.firstOrNull;
    final myStanding =
        pointsRanked.where((r) => r.member.id == currentMember.id).firstOrNull;
    final daysLeft = StatsCalculator.daysLeftInCurrentMonth();
    final combinedLost = StatsCalculator.roundOne(
      ranked.fold<double>(0, (acc, r) => acc + r.stats.weightLost),
    );
    final combinedFreeLeft =
        ranked.fold<int>(0, (acc, r) => acc + r.stats.freeDaysRemaining);
    final gapToFirst = (leader != null && myStanding != null)
        ? math.max(0, leader.stats.totalPoints - myStanding.stats.totalPoints)
        : 0;

    final overtakenAlert = vm.activeOvertakenAlert;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overtaken Rival Motivation Banner (when someone passes the user!)
        if (overtakenAlert != null) ...[
          _buildOvertakenCard(vm, currentMember.calorieProfile.sex, overtakenAlert),
          const SizedBox(height: 12),
        ],
        // Monthly Weigh-In Reminder Banner
        MonthlyWeighInCard(
          viewModel: vm,
          onLogWeightNow: () => vm.selectTab(ScreenTab.tracker),
        ),
        const SizedBox(height: 12),
        // Monthly leader banner
        if (leader != null)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: MizanColors.leaderHeroGradient,
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: MizanColors.gold.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    MemberAvatar(
                      name: leader.member.localizedName(vm.locale),
                      icon: leader.member.avatarIcon,
                      tone: leader.member.avatarTone,
                      size: 56,
                      showCrown: leader.member.isMonthlyChampion &&
                          vm.group.monthlyChampionId == leader.member.id,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.workspace_premium_rounded,
                                size: 15,
                                color: MizanColors.goldLight,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${s.monthlyLeaderLabel} · ${vm.group.currentCycleMonth}',
                                  style: TextStyle(
                                    color: MizanColors.goldLight,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            leader.member.localizedName(vm.locale),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${leader.stats.totalPoints} ${s.ptsUnit} · ${leader.stats.goalPercent}% ${s.goalAchieved}',
                            style: TextStyle(
                              color: MizanColors.emeraldLight,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFeatures: MizanTheme.tabularNumbers,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: s.pointsInfoTitle,
                      onPressed: () => PointsRulesModal.show(
                        context,
                        locale: vm.locale,
                        stats: currentStats,
                      ),
                      icon: Icon(
                        Icons.info_outline_rounded,
                        color: MizanColors.goldLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        s.monthlyPrizeNote,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: MizanColors.textSecondary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: MizanColors.goldSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$daysLeft ${s.daysLeftSuffix}',
                        style: TextStyle(
                          color: MizanColors.goldLight,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          fontFeatures: MizanTheme.tabularNumbers,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        // Group summary metrics row
        Row(
          children: [
            Expanded(
              child: _metricTile(
                s.groupLostTotal,
                '-${StatsCalculator.formatWeight(combinedLost, vm.group.weightUnit)}',
                MizanColors.emeraldLight,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricTile(
                s.freeDaysPool,
                '$combinedFreeLeft',
                MizanColors.goldLight,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _metricTile(
                s.gapToFirst,
                gapToFirst == 0 ? s.youAreFirst : '-$gapToFirst ${s.ptsUnit}',
                gapToFirst == 0 ? MizanColors.goldLight : MizanColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Sort controls + Points Info (i) button
        Row(
          children: [
            Expanded(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(s.rankByPoints)),
                  ButtonSegment(value: true, label: Text(s.rankByGoal)),
                ],
                selected: {_sortByGoal},
                onSelectionChanged: (sel) =>
                    setState(() => _sortByGoal = sel.first),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: s.pointsInfoTitle,
              onPressed: () => PointsRulesModal.show(
                context,
                locale: vm.locale,
                stats: currentStats,
              ),
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Ranked members list with 4-tier badge icons & Admin Edit control
        for (final item in ranked) ...[
          _buildMemberRow(context, vm, s, item, currentMember.isAdmin),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _buildMemberRow(
    BuildContext context,
    MizanViewModel vm,
    AppStrings s,
    RankedMember item,
    bool viewerIsAdmin,
  ) {
    final m = item.member;
    final st = item.stats;
    final isMe = m.id == vm.currentMember?.id;
    final isChampion =
        m.isMonthlyChampion && vm.group.monthlyChampionId == m.id;
    final isRecordHolder =
        m.isRecordHolder &&
        vm.group.recordHolderId == m.id &&
        m.monthlyWinsCount > 0;
    final earnedBadges = TrophyEngine.getEarnedBadgesSorted(m, st, vm.group);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMe ? MizanColors.surfaceRaised : MizanColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isChampion
              ? MizanColors.gold.withValues(alpha: 0.65)
              : (st.hasLegendaryAura
                    ? MizanColors.championPurple.withValues(alpha: 0.6)
                    : (isMe
                          ? MizanColors.emerald.withValues(alpha: 0.45)
                          : MizanColors.borderSubtle)),
          width: (isChampion || st.hasLegendaryAura) ? 1.5 : 1,
        ),
        boxShadow: st.hasLegendaryAura
            ? [
                BoxShadow(
                  color: MizanColors.championPurple.withValues(alpha: 0.16),
                  blurRadius: 14,
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '#${item.rank}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: item.rank == 1
                        ? MizanColors.goldLight
                        : MizanColors.textSecondary,
                    fontFeatures: MizanTheme.tabularNumbers,
                  ),
                ),
              ),
              MemberAvatar(
                name: m.localizedName(vm.locale),
                icon: m.avatarIcon,
                tone: m.avatarTone,
                size: 40,
                showCrown: isChampion,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          m.localizedName(vm.locale),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (m.isAdmin)
                          Icon(
                            Icons.verified_user_rounded,
                            size: 14,
                            color: MizanColors.emeraldLight,
                          ),
                        if (isRecordHolder)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: MizanColors.championPurple
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '×${m.monthlyWinsCount}',
                              style: TextStyle(
                                color: MizanColors.championPurple,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    if (m.customTitle != null && m.customTitle!.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '✨ ${m.customTitle}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: MizanColors.championPurple,
                          ),
                        ),
                      ),
                    Text(
                      '${StatsCalculator.formatWeight(m.currentWeight, vm.group.weightUnit)} · -${st.weightLost.toStringAsFixed(1)} kg · ${st.freeDaysRemaining} ${s.freeDaysRemainingLabel}',
                      style: TextStyle(
                        fontSize: 12,
                        color: MizanColors.textSecondary,
                        fontFeatures: MizanTheme.tabularNumbers,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${st.totalPoints}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: MizanColors.emeraldLight,
                      fontFeatures: MizanTheme.tabularNumbers,
                    ),
                  ),
                  Text(
                    '${st.goalPercent}%',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: MizanColors.goldLight,
                      fontWeight: FontWeight.w700,
                      fontFeatures: MizanTheme.tabularNumbers,
                    ),
                  ),
                ],
              ),
              if (viewerIsAdmin)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  tooltip: s.adminEditTitle,
                  onPressed: () {
                    AdminEditMemberModal.show(
                      context,
                      member: m,
                      stats: st,
                      group: vm.group,
                      locale: vm.locale,
                      onSave: (payload) {
                        vm.saveAdminEdit(payload);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.adminSavedToast)),
                        );
                      },
                      onDelete: m.isAdmin
                          ? null
                          : () {
                              if (vm.deleteMember(m.id)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(s.memberDeletedToast),
                                  ),
                                );
                              }
                            },
                    );
                  },
                  icon: Icon(
                    Icons.edit_note_rounded,
                    color: MizanColors.goldLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: st.goalPercent / 100,
              minHeight: 6,
              backgroundColor: MizanColors.surfaceInset,
              valueColor: AlwaysStoppedAnimation<Color>(
                isChampion ? MizanColors.goldLight : MizanColors.emerald,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // 4-tier badge icons row (tappable to view full badges modal)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => MemberBadgesModal.show(
              context,
              member: m,
              stats: st,
              group: vm.group,
              locale: vm.locale,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  if (earnedBadges.isEmpty)
                    Text(
                      s.noBadgesYet,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: MizanColors.textMuted,
                      ),
                    )
                  else ...[
                    for (final badge in earnedBadges.take(6)) ...[
                      TrophyBadgeIcon(
                        trophyId: badge.id,
                        tier: badge.tier,
                        earned: true,
                        size: 28,
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (earnedBadges.length > 6)
                      Text(
                        '+${earnedBadges.length - 6}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: MizanColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: MizanColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOvertakenCard(
    MizanViewModel vm,
    Sex sex,
    OvertakenAlert alert,
  ) {
    final copy = MotivationMessages.overtakenMessage(
      locale: vm.locale,
      sex: sex,
      rivalName: alert.rivalName,
      rivalRank: alert.rivalRank,
      myNewRank: alert.myNewRank,
      pointsGap: alert.pointsGap,
      index: alert.messageIndex,
    );

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: MizanColors.isDark
              ? const [Color(0xFF3A1621), Color(0xFF281912)]
              : const [Color(0xFFFFEDF1), Color(0xFFFFF5E1)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: MizanColors.rose.withValues(alpha: 0.65),
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: MizanColors.rose.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  color: MizanColors.rose,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      copy.title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w900,
                        color: MizanColors.rose,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      copy.body,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: MizanColors.textPrimary,
                        height: 1.38,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: vm.dismissOvertakenAlert,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: MizanColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: MizanColors.rose,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () {
              vm.dismissOvertakenAlert();
              vm.selectTab(ScreenTab.tracker);
            },
            icon: const Icon(Icons.bolt_rounded, size: 18),
            label: Text(copy.button),
          ),
        ],
      ),
    );
  }

  Widget _metricTile(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MizanColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MizanColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: MizanColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: MizanTheme.tabularNumbers,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
