import 'package:flutter/material.dart';

import '../../../../data/seed/egyptian_recipes.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../app_shell/view_models/mizan_view_model.dart';
import 'manage_daily_meals_modal.dart';
import 'recipe_detail_sheet.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  bool _calcExpanded = true;
  final TextEditingController _customMealNameCtrl = TextEditingController();
  final TextEditingController _customMealKcalCtrl = TextEditingController();
  bool _saveCustomToChecklist = false;
  final TextEditingController _exerciseKcalCtrl = TextEditingController();
  final TextEditingController _exerciseNoteCtrl = TextEditingController();
  final TextEditingController _recipeSearchCtrl = TextEditingController();
  RecipeCategoryId? _selectedCategory;

  @override
  void dispose() {
    _customMealNameCtrl.dispose();
    _customMealKcalCtrl.dispose();
    _exerciseKcalCtrl.dispose();
    _exerciseNoteCtrl.dispose();
    _recipeSearchCtrl.dispose();
    super.dispose();
  }

  (Color color, IconData icon) _categoryStyle(RecipeCategoryId id) =>
      switch (id) {
        RecipeCategoryId.poultry => (MizanColors.amber, Icons.set_meal_rounded),
        RecipeCategoryId.meat => (MizanColors.rose, Icons.kebab_dining_rounded),
        RecipeCategoryId.seafood => (MizanColors.sky, Icons.water_rounded),
        RecipeCategoryId.egyptianVeg => (MizanColors.emerald, Icons.eco_rounded),
        RecipeCategoryId.carbs => (MizanColors.gold, Icons.grain_rounded),
        RecipeCategoryId.eggsSalads => (MizanColors.teal, Icons.egg_alt_rounded),
        RecipeCategoryId.dessertsDrinks => (
            MizanColors.championPurple,
            Icons.local_cafe_rounded,
          ),
        RecipeCategoryId.quickEgyptian => (
            MizanColors.amber,
            Icons.bolt_rounded,
          ),
      };

  Color _paceColor(WeightLossPace pace) => switch (pace) {
    WeightLossPace.maintain => MizanColors.sky,
    WeightLossPace.slow => MizanColors.teal,
    WeightLossPace.moderate => MizanColors.emerald,
    WeightLossPace.fast => MizanColors.amber,
    WeightLossPace.aggressive => MizanColors.rose,
  };

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final member = vm.currentMember;
    final summary = vm.todayMealsSummary;
    if (member == null || summary == null) return const SizedBox.shrink();

    final profile = member.calorieProfile;
    final templates = StatsCalculator.resolveMemberMealTemplates(member);
    final checkedIds = summary.todayMeals
        .map((m) => m.templateId)
        .whereType<String>()
        .toSet();
    final checkedCount =
        templates.where((tpl) => checkedIds.contains(tpl.id)).length;

    final search = _recipeSearchCtrl.text.trim().toLowerCase();
    final filteredRecipes = egyptianRecipes.where((r) {
      if (_selectedCategory != null && r.category != _selectedCategory) {
        return false;
      }
      if (search.isEmpty) return true;
      return r.name.toLowerCase().contains(search) ||
          r.nameAr.toLowerCase().contains(search);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Remaining Calories Hero Card (Vibrant Emerald / Rose)
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: summary.withinDailyTarget
                  ? MizanColors.caloriesHeroGradient
                  : (MizanColors.isDark
                        ? const [Color(0xFF2D121A), Color(0xFF131E29)]
                        : const [Color(0xFFFFE4E6), Color(0xFFFFF1F2)]),
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: summary.withinDailyTarget
                  ? MizanColors.emerald.withValues(alpha: 0.65)
                  : MizanColors.rose.withValues(alpha: 0.7),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (summary.withinDailyTarget
                              ? MizanColors.emerald
                              : MizanColors.rose)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      summary.withinDailyTarget
                          ? Icons.local_fire_department_rounded
                          : Icons.warning_amber_rounded,
                      color: summary.withinDailyTarget
                          ? MizanColors.emeraldLight
                          : MizanColors.rose,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.withinDailyTarget
                              ? s.remainingToday
                              : s.overTargetBy,
                          style: TextStyle(
                            color: MizanColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${summary.withinDailyTarget ? summary.remainingCalories : summary.overByCalories} ${s.kcalUnit}',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: summary.withinDailyTarget
                                ? MizanColors.emeraldLight
                                : MizanColors.rose,
                            fontFeatures: MizanTheme.tabularNumbers,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: MizanColors.goldSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MizanColors.gold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          s.adjustedTargetLabel,
                          style: TextStyle(
                            color: MizanColors.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${summary.adjustedTarget} ${s.kcalUnit}',
                          style: TextStyle(
                            color: MizanColors.goldLight,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontFeatures: MizanTheme.tabularNumbers,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: summary.adjustedTarget > 0
                      ? (summary.consumedCalories / summary.adjustedTarget)
                            .clamp(0.0, 1.0)
                      : 0,
                  minHeight: 9,
                  backgroundColor: MizanColors.surfaceInset,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    summary.withinDailyTarget
                        ? MizanColors.emerald
                        : MizanColors.rose,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _calStat(
                      s.dailyTargetLabel,
                      '${summary.dailyTarget}',
                      MizanColors.emeraldLight,
                      Icons.flag_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _calStat(
                      s.consumedLabel,
                      '-${summary.consumedCalories}',
                      MizanColors.sky,
                      Icons.restaurant_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _calStat(
                      s.burnedLabel,
                      '+${summary.burnedCalories}',
                      MizanColors.amber,
                      Icons.directions_run_rounded,
                    ),
                  ),
                ],
              ),
              if (vm.currentStats?.hasActiveDoubleBoost == true &&
                  member.doubleCalorieBoostUntil != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: MizanColors.goldSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MizanColors.gold.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Text(
                    s.doubleBoostActiveBadge(member.doubleCalorieBoostUntil!),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: MizanColors.goldLight,
                    ),
                  ),
                ),
              ],
              if (vm.isTodayShielded) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MizanColors.sky.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MizanColors.sky.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shield_rounded,
                        color: MizanColors.sky,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.todayShieldedBadge,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: MizanColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (summary.overByCalories > 0 &&
                  summary.burnedCalories == 0) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MizanColors.roseSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MizanColors.rose.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: MizanColors.rose,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.overCalorieRiskWarning,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: MizanColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (member.calorieShieldsCount > 0) ...[
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MizanColors.sky,
                            foregroundColor: MizanColors.onAccent,
                            minimumSize: const Size(0, 38),
                          ),
                          onPressed: () {
                            if (vm.activateCalorieShieldToday()) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.shieldActivatedToast)),
                              );
                            }
                          },
                          icon: const Icon(Icons.shield_rounded, size: 16),
                          label: Text(
                            '${s.activateShieldBtn} (${member.calorieShieldsCount})',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 1. Mifflin-St Jeor Calorie Calculator Card (Sky / Teal Accent)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MizanColors.sky.withValues(alpha: 0.45),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _calcExpanded = !_calcExpanded),
                child: Row(
                  children: [
                    _sectionIconBadge(Icons.calculate_rounded, MizanColors.sky),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.calculatorTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      _calcExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: MizanColors.sky,
                    ),
                  ],
                ),
              ),
              if (_calcExpanded) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _calStat(
                        s.bmrLabel,
                        '${summary.bmr} ${s.kcalUnit}',
                        MizanColors.sky,
                        Icons.monitor_heart_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _calStat(
                        s.tdeeLabel,
                        '${summary.tdee} ${s.kcalUnit}',
                        MizanColors.teal,
                        Icons.bolt_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<Sex>(
                  segments: [
                    ButtonSegment(value: Sex.male, label: Text(s.maleLabel)),
                    ButtonSegment(
                      value: Sex.female,
                      label: Text(s.femaleLabel),
                    ),
                  ],
                  selected: {profile.sex},
                  onSelectionChanged: (sel) => vm.updateCalorieProfile(
                    profile.copyWith(sex: sel.first),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _stepperBox(
                        label: s.heightLabel,
                        value: '${profile.heightCm.round()}',
                        accent: MizanColors.sky,
                        onMinus: () => vm.updateCalorieProfile(
                          profile.copyWith(
                            heightCm: (profile.heightCm - 1).clamp(120, 230),
                          ),
                        ),
                        onPlus: () => vm.updateCalorieProfile(
                          profile.copyWith(
                            heightCm: (profile.heightCm + 1).clamp(120, 230),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _stepperBox(
                        label: s.ageLabel,
                        value: '${profile.age}',
                        accent: MizanColors.teal,
                        onMinus: () => vm.updateCalorieProfile(
                          profile.copyWith(
                            age: (profile.age - 1).clamp(14, 90),
                          ),
                        ),
                        onPlus: () => vm.updateCalorieProfile(
                          profile.copyWith(
                            age: (profile.age + 1).clamp(14, 90),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.activityLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: MizanColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final level in ActivityLevel.values)
                      ChoiceChip(
                        label: Text(s.activityName(level)),
                        selected: profile.activityLevel == level,
                        selectedColor: MizanColors.sky.withValues(alpha: 0.22),
                        side: BorderSide(
                          color: profile.activityLevel == level
                              ? MizanColors.sky
                              : MizanColors.borderSubtle,
                        ),
                        onSelected: (_) => vm.updateCalorieProfile(
                          profile.copyWith(activityLevel: level),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  s.lossPaceLabel,
                  style: TextStyle(
                    fontSize: 12,
                    color: MizanColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final pace in WeightLossPace.values) ...[
                      Builder(
                        builder: (_) {
                          final paceAccent = _paceColor(pace);
                          final isSelected = profile.lossPace == pace;
                          return ChoiceChip(
                            label: Text(s.paceTitle(pace)),
                            selected: isSelected,
                            selectedColor: paceAccent.withValues(alpha: 0.22),
                            side: BorderSide(
                              color: isSelected
                                  ? paceAccent
                                  : MizanColors.borderSubtle,
                              width: isSelected ? 1.4 : 1,
                            ),
                            onSelected: (_) => vm.updateCalorieProfile(
                              profile.copyWith(lossPace: pace),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
                if (summary.showSafetyWarning) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MizanColors.roseSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: MizanColors.rose.withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.health_and_safety_rounded,
                          color: MizanColors.rose,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.safetyWarningTitle,
                                style: TextStyle(
                                  color: MizanColors.rose,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.safetyWarningBody(
                                  summary.dailyTarget,
                                  summary.safeMinimum,
                                  summary.bmr,
                                ),
                                style: TextStyle(
                                  color: MizanColors.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Personalized Daily Staple Meals Checklist (Warm Gold Accent)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MizanColors.gold.withValues(alpha: 0.5),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _sectionIconBadge(Icons.checklist_rounded, MizanColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.dailyChecklistTitle,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: MizanColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                '$checkedCount / ${templates.length}',
                                style: TextStyle(
                                  color: MizanColors.emeraldLight,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: MizanTheme.tabularNumbers,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          s.dailyChecklistHint,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: MizanColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final tpl in templates) ...[
                Builder(
                  builder: (_) {
                    final checked = checkedIds.contains(tpl.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Material(
                        color: checked
                            ? MizanColors.emeraldSoft
                            : MizanColors.surfaceInset,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: checked
                                ? MizanColors.emerald
                                : MizanColors.borderSubtle,
                            width: checked ? 1.4 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          value: checked,
                          activeColor: MizanColors.emerald,
                          title: Text(
                            tpl.localizedName(vm.locale),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: checked
                                  ? MizanColors.emeraldLight
                                  : MizanColors.textPrimary,
                              decoration:
                                  checked ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          secondary: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: MizanColors.goldSoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${tpl.calories} ${s.kcalUnit}',
                              style: TextStyle(
                                color: MizanColors.goldLight,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                fontFeatures: MizanTheme.tabularNumbers,
                              ),
                            ),
                          ),
                          onChanged: (_) => vm.toggleDailyMealTemplate(tpl),
                        ),
                      ),
                    );
                  },
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () {
                    ManageDailyMealsModal.show(
                      context,
                      templates: templates,
                      locale: vm.locale,
                      onSave: (next) {
                        vm.saveDailyMealTemplates(next);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.mealsSavedToast)),
                        );
                      },
                    );
                  },
                  icon: Icon(
                    Icons.edit_rounded,
                    size: 16,
                    color: MizanColors.goldLight,
                  ),
                  label: Text(
                    s.editDailyMealsBtn,
                    style: TextStyle(
                      color: MizanColors.goldLight,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3A. Quick Manual Meal Entry Card (Emerald / Teal Accent + Quick Chips)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MizanColors.teal.withValues(alpha: 0.5),
              width: 1.3,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _sectionIconBadge(Icons.fastfood_rounded, MizanColors.teal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.quickMealTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Quick preset calorie chips
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in [150, 250, 400, 600])
                    ActionChip(
                      backgroundColor: MizanColors.teal.withValues(alpha: 0.14),
                      side: BorderSide(
                        color: MizanColors.teal.withValues(alpha: 0.45),
                      ),
                      label: Text(
                        '+$preset ${s.kcalUnit}',
                        style: TextStyle(
                          color: MizanColors.teal,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          fontFeatures: MizanTheme.tabularNumbers,
                        ),
                      ),
                      onPressed: () {
                        setState(() => _customMealKcalCtrl.text = '$preset');
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _customMealNameCtrl,
                      decoration: InputDecoration(
                        hintText: s.mealNameOptionalHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _customMealKcalCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: s.caloriesRequiredHint,
                      ),
                    ),
                  ),
                ],
              ),
              if (templates.length < StatsCalculator.maxDailyMealTemplates)
                Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _saveCustomToChecklist,
                    activeColor: MizanColors.teal,
                    title: Text(
                      s.saveToChecklistLabel,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    onChanged: (v) =>
                        setState(() => _saveCustomToChecklist = v ?? false),
                  ),
                ),
              const SizedBox(height: 6),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MizanColors.teal,
                  foregroundColor: MizanColors.onAccent,
                ),
                onPressed: () {
                  final kcal =
                      int.tryParse(_customMealKcalCtrl.text.trim()) ?? 0;
                  if (kcal <= 0) return;
                  vm.logCustomMeal(
                    name: _customMealNameCtrl.text,
                    calories: kcal,
                    saveToChecklist: _saveCustomToChecklist,
                    defaultName: s.customMealDefaultName,
                  );
                  _customMealNameCtrl.clear();
                  _customMealKcalCtrl.clear();
                  setState(() => _saveCustomToChecklist = false);
                },
                icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                label: Text(s.logMealBtn),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 3B. Dedicated Workout / Exercise Burn Card (Vibrant Orange / Gold)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: MizanColors.isDark
                  ? const [Color(0xFF2B1C10), Color(0xFF131E29)]
                  : const [Color(0xFFFFEDD5), Color(0xFFFFF7ED)],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MizanColors.amber.withValues(alpha: 0.6),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _sectionIconBadge(
                    Icons.fitness_center_rounded,
                    MizanColors.amber,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      s.logExerciseTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Quick workout burn presets
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in [
                    (150, vm.locale == AppLocale.ar ? 'مشي 30 د' : '30m walk'),
                    (300, vm.locale == AppLocale.ar ? 'جري' : 'Run'),
                    (400, vm.locale == AppLocale.ar ? 'جيم' : 'Gym'),
                    (600, vm.locale == AppLocale.ar ? 'جلسة وحش 🔥' : 'HIIT 🔥'),
                  ])
                    ActionChip(
                      backgroundColor: MizanColors.amber.withValues(alpha: 0.16),
                      side: BorderSide(
                        color: MizanColors.amber.withValues(alpha: 0.55),
                      ),
                      label: Text(
                        '${preset.$2} (+${preset.$1})',
                        style: TextStyle(
                          color: MizanColors.amber,
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                        ),
                      ),
                      onPressed: () {
                        setState(() {
                          _exerciseKcalCtrl.text = '${preset.$1}';
                          _exerciseNoteCtrl.text = preset.$2;
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _exerciseKcalCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: s.burnedCaloriesHint,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _exerciseNoteCtrl,
                      decoration: InputDecoration(hintText: s.workoutNoteHint),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MizanColors.amber,
                  foregroundColor: MizanColors.onAccent,
                ),
                onPressed: () {
                  final burned =
                      int.tryParse(_exerciseKcalCtrl.text.trim()) ?? 0;
                  if (burned <= 0) return;
                  vm.logExercise(burned, note: _exerciseNoteCtrl.text);
                  _exerciseKcalCtrl.clear();
                  _exerciseNoteCtrl.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.exerciseLoggedToast)),
                  );
                },
                icon: const Icon(Icons.local_fire_department_rounded, size: 18),
                label: Text(s.logExerciseBtn),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 4. Offline Local Egyptian Healthy Recipes Database (Colorful Categories + Macros)
        Row(
          children: [
            _sectionIconBadge(
              Icons.menu_book_rounded,
              MizanColors.championPurple,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.recipesTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _recipeSearchCtrl,
          decoration: InputDecoration(
            hintText: s.searchRecipesHint,
            prefixIcon: Icon(Icons.search_rounded, color: MizanColors.emeraldLight),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: ChoiceChip(
                  label: Text('${s.filterAll} (${egyptianRecipes.length})'),
                  selected: _selectedCategory == null,
                  selectedColor: MizanColors.emeraldSoft,
                  side: BorderSide(
                    color: _selectedCategory == null
                        ? MizanColors.emerald
                        : MizanColors.borderSubtle,
                  ),
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
              ),
              for (final cat in recipeCategories) ...[
                Builder(
                  builder: (_) {
                    final style = _categoryStyle(cat);
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: ChoiceChip(
                        avatar: Icon(style.$2, size: 15, color: style.$1),
                        label: Text(s.recipeCategoryLabel(cat)),
                        selected: isSelected,
                        selectedColor: style.$1.withValues(alpha: 0.2),
                        side: BorderSide(
                          color: isSelected
                              ? style.$1
                              : MizanColors.borderSubtle,
                          width: isSelected ? 1.4 : 1,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final recipe in filteredRecipes) ...[
          Builder(
            builder: (_) {
              final style = _categoryStyle(recipe.category);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: MizanColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: style.$1.withValues(alpha: 0.42),
                      width: 1.2,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => RecipeDetailSheet.show(
                      context,
                      recipe: recipe,
                      locale: vm.locale,
                      onLogRecipe: () => vm.logRecipeMeal(recipe),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: style.$1.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: style.$1.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Icon(style.$2, color: style.$1, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  recipe.localizedName(vm.locale),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${recipe.localizedServing(vm.locale)} · ${s.recipeCategoryLabel(recipe.category)}',
                                  style: TextStyle(
                                    color: style.$1,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (recipe.protein != null ||
                                    recipe.carbs != null ||
                                    recipe.fat != null) ...[
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 5,
                                    runSpacing: 4,
                                    children: [
                                      if (recipe.protein != null)
                                        _macroPill(
                                          '${s.proteinShort} ${recipe.protein!.round()}g',
                                          MizanColors.emeraldLight,
                                        ),
                                      if (recipe.carbs != null)
                                        _macroPill(
                                          '${s.carbsShort} ${recipe.carbs!.round()}g',
                                          MizanColors.sky,
                                        ),
                                      if (recipe.fat != null)
                                        _macroPill(
                                          '${s.fatShort} ${recipe.fat!.round()}g',
                                          MizanColors.goldLight,
                                        ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: MizanColors.goldSoft,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  '${recipe.calories} ${s.kcalUnit}',
                                  style: TextStyle(
                                    color: MizanColors.goldLight,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                    fontFeatures: MizanTheme.tabularNumbers,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: s.logRecipeBtn,
                                onPressed: () => vm.logRecipeMeal(recipe),
                                icon: Icon(
                                  Icons.add_circle_rounded,
                                  color: MizanColors.emerald,
                                  size: 26,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _sectionIconBadge(IconData icon, Color color) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }

  Widget _macroPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          fontFeatures: MizanTheme.tabularNumbers,
        ),
      ),
    );
  }

  Widget _calStat(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: MizanColors.isDark ? 0.12 : 0.1),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: MizanColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: MizanTheme.tabularNumbers,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperBox({
    required String label,
    required String value,
    required Color accent,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: MizanColors.surfaceInset,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onMinus,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  fontFeatures: MizanTheme.tabularNumbers,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onPlus,
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
