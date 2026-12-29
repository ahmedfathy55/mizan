import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/models/log_entry.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/celebration_overlay.dart';
import '../../../core/widgets/free_days_gauge.dart';
import '../../../core/widgets/monthly_weigh_in_card.dart';
import '../../../core/widgets/points_rules_modal.dart';
import '../../app_shell/view_models/mizan_view_model.dart';
import '../widgets/weight_progress_chart_card.dart';

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  late final TextEditingController _weightCtrl;
  final TextEditingController _weightNoteCtrl = TextEditingController();
  String _historyFilter = 'all';

  @override
  void initState() {
    super.initState();
    final w = widget.viewModel.currentMember?.currentWeight ?? 80.0;
    _weightCtrl = TextEditingController(text: w.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _weightNoteCtrl.dispose();
    super.dispose();
  }

  void _stepWeight(double delta) {
    final current =
        double.tryParse(_weightCtrl.text.trim()) ??
        widget.viewModel.currentMember?.currentWeight ??
        80.0;
    final next = StatsCalculator.roundOne((current + delta).clamp(30.0, 300.0));
    setState(() => _weightCtrl.text = next.toStringAsFixed(1));
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final member = vm.currentMember;
    final stats = vm.currentStats;
    if (member == null || stats == null) return const SizedBox.shrink();

    final filteredLogs = member.logs.where((l) {
      if (l.type == LogEntryType.cheat) return false;
      return switch (_historyFilter) {
        'weight' => l.type == LogEntryType.weight,
        'meal' => l.type == LogEntryType.meal,
        'exercise' => l.type == LogEntryType.exercise,
        'free_day' =>
          l.type == LogEntryType.freeDay || l.type == LogEntryType.bonusDay,
        _ => true,
      };
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.trackerTitle,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton.filledTonal(
              tooltip: s.pointsInfoTitle,
              onPressed: () => PointsRulesModal.show(
                context,
                locale: vm.locale,
                stats: stats,
              ),
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Monthly Weigh-In Reminder & Admin Day Picker
        MonthlyWeighInCard(viewModel: vm),
        const SizedBox(height: 12),
        // Weigh-in Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: MizanColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.scale_rounded,
                    color: MizanColors.emeraldLight,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s.logWeightTitle,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => _stepWeight(-0.1),
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        fontFeatures: MizanTheme.tabularNumbers,
                      ),
                      decoration: InputDecoration(
                        suffixText: vm.group.weightUnit.name,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: () => _stepWeight(0.1),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _weightNoteCtrl,
                decoration: InputDecoration(hintText: s.optionalNoteHint),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  final raw = double.tryParse(_weightCtrl.text.trim());
                  if (raw == null || raw < 30 || raw > 300) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.errorInvalidWeights)),
                    );
                    return;
                  }
                  final kg = vm.group.weightUnit == WeightUnit.lb
                      ? raw / 2.20462
                      : raw;
                  final outcome = vm.logWeight(kg, note: _weightNoteCtrl.text);
                  _weightNoteCtrl.clear();
                  if (outcome.lostWeight) {
                    CelebrationDialog.showWeightLossCelebration(
                      context,
                      locale: vm.locale,
                      sex: member.calorieProfile.sex,
                      lostKg: outcome.deltaKg.abs(),
                      newWeightKg: outcome.newWeightKg,
                      goalPercent: outcome.goalPercent,
                      messageIndex: outcome.messageIndex,
                      oldRank: outcome.oldRank,
                      newRank: outcome.newRank,
                      aheadRivalName: outcome.aheadRivalName,
                      aheadRivalRank: outcome.aheadRivalRank,
                      pointsGapToAhead: outcome.pointsGapToAhead,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.weightLoggedToast)),
                    );
                  }
                },
                child: Text(s.logWeightBtn),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Interactive Weight Progress Curve Chart (Me Only / All Championship)
        WeightProgressChartCard(viewModel: vm),
        const SizedBox(height: 14),
        // Annual Free Days Gauge Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: MizanColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.annualFreeDaysTitle,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: FreeDaysGauge(
                  remaining: stats.freeDaysRemaining,
                  total: member.annualFreeDaysTotal,
                  label: s.freeDaysRemainingLabel,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _miniInfo(
                      s.manualUsedLabel,
                      '${stats.manualFreeDaysUsed}',
                      MizanColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _miniInfo(
                      s.overCalorieDeductedLabel,
                      '${stats.overCalorieFreeDaysDeducted}',
                      MizanColors.goldLight,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _miniInfo(
                      s.shieldsAvailableLabel,
                      '🛡️ ${member.calorieShieldsCount}',
                      MizanColors.sky,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: stats.freeDaysRemaining <= 0
                    ? null
                    : () {
                        final ok = vm.useFreeDay();
                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.freeDayUsedToast)),
                          );
                        }
                      },
                icon: Icon(
                  Icons.event_available_rounded,
                  color: MizanColors.emeraldLight,
                ),
                label: Text(
                  stats.freeDaysRemaining > 0
                      ? s.useFreeDayBtn
                      : s.noFreeDaysLeft,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Activity History
        Text(
          s.historyTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in [
                ('all', s.filterAll),
                ('weight', s.filterWeight),
                ('meal', s.filterMeals),
                ('exercise', s.filterExercise),
                ('free_day', s.filterFreeDays),
              ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(filter.$2),
                    selected: _historyFilter == filter.$1,
                    onSelected: (_) => setState(() => _historyFilter = filter.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final entry in filteredLogs.take(25))
          _buildLogTile(context, vm, s, entry),
      ],
    );
  }

  Widget _miniInfo(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MizanColors.surfaceInset,
        borderRadius: BorderRadius.circular(12),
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
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: MizanTheme.tabularNumbers,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogTile(
    BuildContext context,
    MizanViewModel vm,
    AppStrings s,
    LogEntry entry,
  ) {
    final (IconData icon, Color color, String title) = switch (entry.type) {
      LogEntryType.weight => (
          Icons.scale_rounded,
          MizanColors.emeraldLight,
          '${StatsCalculator.formatWeight(entry.weight ?? 0, vm.group.weightUnit)}${entry.delta != null ? ' (${entry.delta! > 0 ? '+' : ''}${entry.delta!.toStringAsFixed(1)})' : ''}',
        ),
      LogEntryType.freeDay => (
          Icons.event_available_rounded,
          MizanColors.sky,
          s.filterFreeDays,
        ),
      LogEntryType.bonusDay => (
          Icons.workspace_premium_rounded,
          MizanColors.goldLight,
          '+1 ${s.filterFreeDays}',
        ),
      LogEntryType.meal => (
          Icons.restaurant_rounded,
          MizanColors.teal,
          '${vm.locale == AppLocale.ar ? (entry.recipeNameAr ?? entry.recipeName ?? s.customMealDefaultName) : (entry.recipeName ?? s.customMealDefaultName)} · ${entry.calories ?? 0} ${s.kcalUnit}',
        ),
      LogEntryType.exercise => (
          Icons.local_fire_department_rounded,
          MizanColors.goldLight,
          '+${entry.burnedCalories ?? 0} ${s.kcalUnit}',
        ),
      LogEntryType.cheat => (
          Icons.history_rounded,
          MizanColors.textMuted,
          entry.date,
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: MizanColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MizanColors.borderSubtle),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  entry.note != null ? '${entry.date} · ${entry.note}' : entry.date,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: MizanColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              vm.deleteLog(entry.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(s.entryRemovedToast)),
              );
            },
            icon: Icon(
              Icons.undo_rounded,
              size: 18,
              color: MizanColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
