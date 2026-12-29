import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/services/trophy_engine.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/trophy_badge_icon.dart';
import '../../app_shell/view_models/mizan_view_model.dart';

class TrophiesScreen extends StatefulWidget {
  const TrophiesScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<TrophiesScreen> createState() => _TrophiesScreenState();
}

class _TrophiesScreenState extends State<TrophiesScreen> {
  String _selectedFilter = 'all'; // 'all' | 'workouts' | tier.name
  late final TextEditingController _customTitleCtrl;

  @override
  void initState() {
    super.initState();
    _customTitleCtrl = TextEditingController(
      text: widget.viewModel.currentMember?.customTitle ?? '',
    );
  }

  @override
  void dispose() {
    _customTitleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final member = vm.currentMember;
    final stats = vm.currentStats;
    if (member == null || stats == null) return const SizedBox.shrink();

    final evaluated =
        TrophyEngine.evaluateAll(member, stats, vm.group, vm.locale);
    final visible = evaluated.where((e) {
      if (_selectedFilter == 'all') return true;
      if (_selectedFilter == 'workouts') return e.definition.isWorkout;
      return e.definition.tier.name == _selectedFilter;
    }).toList();

    final monthlyChampion = vm.group.members
        .where((m) => m.isMonthlyChampion && m.id == vm.group.monthlyChampionId)
        .firstOrNull;
    final recordHolder = vm.group.members
        .where(
          (m) =>
              m.isRecordHolder &&
              m.id == vm.group.recordHolderId &&
              m.monthlyWinsCount > 0,
        )
        .firstOrNull;
    final annualLegend = vm.group.members
        .where((m) => m.id == vm.group.annualLegendId)
        .firstOrNull;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          s.trophiesTitle,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          s.trophiesSubtitle,
          style: TextStyle(
            color: MizanColors.textSecondary,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 14),

        // User's Rewards & Power-Ups Wallet
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: MizanColors.walletHeroGradient,
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: MizanColors.championPurple.withValues(alpha: 0.45),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.rewardsWalletTitle,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _walletChip(
                      '🎁',
                      '+${member.rewardPointsEarned} ${s.ptsUnit}',
                      MizanColors.goldLight,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _walletChip(
                      '🛡️',
                      '${member.calorieShieldsCount}',
                      MizanColors.sky,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _walletChip(
                      '🔥',
                      stats.hasActiveDoubleBoost ? '×2' : '×1',
                      stats.hasActiveDoubleBoost
                          ? MizanColors.emeraldLight
                          : MizanColors.textMuted,
                    ),
                  ),
                ],
              ),
              if (vm.hasUnlockedCustomTitle) ...[
                const SizedBox(height: 12),
                Text(
                  s.customTitleLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: MizanColors.championPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customTitleCtrl,
                        maxLength: 24,
                        decoration: InputDecoration(
                          hintText: s.customTitleHint,
                          counterText: '',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        vm.updateCustomTitle(_customTitleCtrl.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.customTitleSavedToast)),
                        );
                      },
                      child: Text(s.saveBtn),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Exclusive Single-Holder Titles
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.exclusiveSectionTitle,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            Text(
              s.exclusiveTag,
              style: TextStyle(
                color: MizanColors.championPurple,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _exclusiveCard(
          trophyId: TrophyId.monthlyChampion,
          title: s.trophyCopy(TrophyId.monthlyChampion).name,
          holderText: monthlyChampion != null
              ? '${monthlyChampion.localizedName(vm.locale)} · ×${monthlyChampion.monthlyWinsCount}'
              : s.noHolderYet,
          accentColor: MizanColors.goldLight,
          earned: monthlyChampion != null,
          exclusiveTag: s.exclusiveTag,
        ),
        const SizedBox(height: 8),
        _exclusiveCard(
          trophyId: TrophyId.recordHolder,
          title: s.trophyCopy(TrophyId.recordHolder).name,
          holderText: recordHolder != null
              ? '${recordHolder.localizedName(vm.locale)} · ×${recordHolder.monthlyWinsCount}'
              : s.noHolderYet,
          accentColor: MizanColors.championPurple,
          earned: recordHolder != null,
          exclusiveTag: s.exclusiveTag,
        ),
        const SizedBox(height: 8),
        _exclusiveCard(
          trophyId: TrophyId.annualLegend,
          title: s.trophyCopy(TrophyId.annualLegend).name,
          holderText: annualLegend != null
              ? annualLegend.localizedName(vm.locale)
              : s.noHolderYet,
          accentColor: MizanColors.emeraldLight,
          earned: annualLegend != null,
          exclusiveTag: s.exclusiveTag,
        ),

        // Admin-only Exclusive Title Controls
        if (member.isAdmin) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: MizanColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: MizanColors.gold.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings_rounded,
                      color: MizanColors.goldLight,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.adminBadge,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: MizanColors.goldLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MizanColors.gold,
                    foregroundColor: MizanColors.onAccent,
                  ),
                  onPressed: () {
                    final winner = vm.awardMonthlyWinner();
                    if (winner != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${winner.localizedName(vm.locale)} — ${s.cycleAwardedToast}',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.workspace_premium_rounded),
                  label: Text(s.awardMonthlyBtn),
                ),
                const SizedBox(height: 12),
                Text(
                  s.awardLegendTitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: MizanColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final m in vm.group.members)
                      ChoiceChip(
                        label: Text(m.localizedName(vm.locale)),
                        selected: vm.group.annualLegendId == m.id,
                        onSelected: (_) {
                          vm.awardAnnualLegend(m.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.legendAwardedToast)),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 18),
        // Filter Chips: All, Workouts, and the 4 Rarity Tiers
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(
                  label: Text('${s.filterAll} (${evaluated.length})'),
                  selected: _selectedFilter == 'all',
                  onSelected: (_) => setState(() => _selectedFilter = 'all'),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(
                  label: Text(s.filterWorkouts),
                  selected: _selectedFilter == 'workouts',
                  onSelected: (_) =>
                      setState(() => _selectedFilter = 'workouts'),
                ),
              ),
              for (final tier in TrophyEngine.tierOrder)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 6),
                  child: ChoiceChip(
                    label: Text(s.tierLabel(tier)),
                    selected: _selectedFilter == tier.name,
                    onSelected: (_) =>
                        setState(() => _selectedFilter = tier.name),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Trophies list with escalating tier rewards + Claim button
        for (final item in visible) ...[
          Builder(
            builder: (context) {
              final copy = s.trophyCopy(item.definition.id);
              final palette = TierPalette.forTier(item.definition.tier);
              final rewardSummary = s.tierRewardSummary(item.definition.tier);
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: item.earned ? palette.background : MizanColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: item.canClaim
                        ? MizanColors.goldLight
                        : (item.earned
                              ? palette.border
                              : MizanColors.borderSubtle),
                    width: item.canClaim ? 1.6 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrophyBadgeIcon(
                          trophyId: item.definition.id,
                          tier: item.definition.tier,
                          earned: item.earned,
                          size: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      copy.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.foreground
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      s.tierLabel(item.definition.tier),
                                      style: TextStyle(
                                        color: palette.foreground,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                copy.desc,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: MizanColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '🎁 $rewardSummary',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.foreground,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: item.progress / 100,
                                        minHeight: 6,
                                        backgroundColor: MizanColors.surfaceInset,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          palette.bar,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    item.progressText,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: item.earned
                                          ? palette.foreground
                                          : MizanColors.textMuted,
                                      fontFeatures: MizanTheme.tabularNumbers,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (item.canClaim) ...[
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MizanColors.gold,
                          foregroundColor: MizanColors.onAccent,
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: () {
                          final spec =
                              vm.claimTrophyReward(item.definition.id);
                          if (spec != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${copy.name} · 🎁 $rewardSummary',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                        label: Text('${s.claimRewardBtn} ($rewardSummary)'),
                      ),
                    ] else if (item.claimed) ...[
                      const SizedBox(height: 6),
                      Text(
                        s.rewardClaimedBadge,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: MizanColors.emeraldLight,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],

        if (vm.group.awardHistory.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            s.awardHistoryTitle,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (final record in vm.group.awardHistory)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: MizanColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: MizanColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: MizanColors.goldLight,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.localizedWinnerName(vm.locale),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${record.monthLabel} · ${record.awardedAt}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: MizanColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${record.points} ${s.ptsUnit}',
                    style: TextStyle(
                      color: MizanColors.emeraldLight,
                      fontWeight: FontWeight.w800,
                      fontFeatures: MizanTheme.tabularNumbers,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _walletChip(String emoji, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: MizanColors.surfaceInset,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 15)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 13,
                fontFeatures: MizanTheme.tabularNumbers,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _exclusiveCard({
    required TrophyId trophyId,
    required String title,
    required String holderText,
    required Color accentColor,
    required bool earned,
    required String exclusiveTag,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MizanColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          TrophyBadgeIcon(
            trophyId: trophyId,
            tier: BadgeTier.champion,
            earned: earned,
            size: 46,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exclusiveTag,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  holderText,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: earned ? accentColor : MizanColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
