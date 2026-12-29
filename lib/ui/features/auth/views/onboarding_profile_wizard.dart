import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/calorie_profile.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/services/calorie_calculator.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../app_shell/view_models/mizan_view_model.dart';

enum OnboardingMode { joinGroup, createGroup }

class OnboardingProfileWizard extends StatefulWidget {
  const OnboardingProfileWizard({
    super.key,
    required this.viewModel,
    required this.mode,
  });

  final MizanViewModel viewModel;
  final OnboardingMode mode;

  static Future<void> open(
    BuildContext context, {
    required MizanViewModel viewModel,
    required OnboardingMode mode,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            OnboardingProfileWizard(viewModel: viewModel, mode: mode),
      ),
    );
  }

  @override
  State<OnboardingProfileWizard> createState() =>
      _OnboardingProfileWizardState();
}

class _OnboardingProfileWizardState extends State<OnboardingProfileWizard> {
  int _step = 0; // 0 = Group & Account, 1 = Body Metrics & Smart Goal

  // Step 1 controllers
  final TextEditingController _groupNameCtrl = TextEditingController(
    text: 'مجموعة ميزان',
  );
  final TextEditingController _lanIpCtrl = TextEditingController();
  final TextEditingController _displayNameCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _pinCtrl = TextEditingController();
  int _weighInDay = 1;
  bool _showLanPullBox = false;
  bool _isPullingLan = false;
  String? _lanStatusMsg;
  bool _lanStatusSuccess = false;

  // Step 2 body metrics & goal
  Sex _sex = Sex.male;
  final TextEditingController _ageCtrl = TextEditingController(text: '28');
  final TextEditingController _heightCtrl = TextEditingController(text: '175');
  final TextEditingController _currentWeightCtrl = TextEditingController(
    text: '85',
  );
  final TextEditingController _targetWeightCtrl = TextEditingController();
  ActivityLevel _activity = ActivityLevel.light;
  WeightLossPace _pace = WeightLossPace.moderate;
  bool _userEditedTarget = false;
  bool _userEditedPace = false;

  String? _error;

  bool get _isCreate => widget.mode == OnboardingMode.createGroup;

  @override
  void initState() {
    super.initState();
    _showLanPullBox = !_isCreate && widget.viewModel.group.members.isEmpty;
    _syncSuggestionIntoInputs(force: true);
  }

  @override
  void dispose() {
    _groupNameCtrl.dispose();
    _lanIpCtrl.dispose();
    _displayNameCtrl.dispose();
    _usernameCtrl.dispose();
    _pinCtrl.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _currentWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    super.dispose();
  }

  HealthyGoalSuggestion _computeSuggestion() {
    final weight = double.tryParse(_currentWeightCtrl.text.trim()) ?? 85.0;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? 175.0;
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 28;
    return CalorieCalculator.suggestHealthyGoal(
      currentWeightKg: weight,
      sex: _sex,
      heightCm: height,
      age: age,
      activityLevel: _activity,
    );
  }

  void _syncSuggestionIntoInputs({bool force = false}) {
    final sug = _computeSuggestion();
    if (force || !_userEditedTarget) {
      _targetWeightCtrl.text = sug.suggestedTargetWeightKg.toStringAsFixed(1);
    }
    if (force || !_userEditedPace) {
      _pace = sug.suggestedPace;
    }
  }

  Future<void> _pullGroupOverLan(AppStrings s) async {
    final raw = _lanIpCtrl.text.trim();
    if (raw.isEmpty) return;
    setState(() {
      _isPullingLan = true;
      _lanStatusMsg = null;
      _error = null;
    });
    final res = await widget.viewModel.joinGroupOverLan(raw);
    if (!mounted) return;
    setState(() {
      _isPullingLan = false;
      _lanStatusSuccess = res.ok;
      _lanStatusMsg = res.ok
          ? s.joinLanSuccessToast
          : (res.errorCode == 'external_url_blocked'
                ? s.lanExternalBlockedToast
                : s.joinLanFailedToast);
    });
  }

  void _goToStep2(AppStrings s) {
    final display = _displayNameCtrl.text.trim();
    final user = _usernameCtrl.text.trim().toLowerCase();
    final pin = _pinCtrl.text.trim();

    if (display.isEmpty || user.isEmpty || pin.length != 4) {
      setState(() => _error = s.errorFillFields);
      return;
    }

    if (!_isCreate &&
        widget.viewModel.group.members.any(
          (m) => m.username.toLowerCase() == user,
        )) {
      setState(() => _error = s.errorUsernameTaken);
      return;
    }

    setState(() {
      _error = null;
      _step = 1;
    });
  }

  void _submit(AppStrings s) {
    final display = _displayNameCtrl.text.trim();
    final user = _usernameCtrl.text.trim().toLowerCase();
    final pin = _pinCtrl.text.trim();

    final age = int.tryParse(_ageCtrl.text.trim());
    final height = double.tryParse(_heightCtrl.text.trim());
    final startWeight = double.tryParse(_currentWeightCtrl.text.trim());
    final targetWeight = double.tryParse(_targetWeightCtrl.text.trim());

    if (age == null ||
        age < 14 ||
        age > 90 ||
        height == null ||
        height < 120 ||
        height > 230) {
      setState(() => _error = s.errorInvalidBodyMetrics);
      return;
    }
    if (startWeight == null ||
        targetWeight == null ||
        startWeight < 30 ||
        startWeight > 300 ||
        targetWeight < 30 ||
        targetWeight > 300) {
      setState(() => _error = s.errorInvalidWeights);
      return;
    }
    if (targetWeight >= startWeight) {
      setState(() => _error = s.errorWeightGoal);
      return;
    }

    final profile = CalorieProfile(
      sex: _sex,
      heightCm: height,
      age: age,
      activityLevel: _activity,
      lossPace: _pace,
    );

    if (_isCreate) {
      widget.viewModel.resetGroupForRealUsers(
        groupName: _groupNameCtrl.text,
        adminDisplayName: display,
        adminUsername: user,
        adminPin: pin,
        startWeight: startWeight,
        targetWeight: targetWeight,
        monthlyWeighInDay: _weighInDay,
        calorieProfile: profile,
      );
      Navigator.of(context).pop();
      return;
    }

    final res = widget.viewModel.createMember(
      username: user,
      displayName: display,
      pin: pin,
      startWeight: startWeight,
      targetWeight: targetWeight,
      calorieProfile: profile,
    );
    if (!res.ok) {
      setState(() {
        _step = 0;
        _error = s.errorUsernameTaken;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final accent = _isCreate ? MizanColors.goldLight : MizanColors.emeraldLight;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (_step == 1) {
              setState(() {
                _step = 0;
                _error = null;
              });
            } else {
              Navigator.of(context).pop();
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isCreate ? s.welcomeCreateTitle : s.welcomeJoinTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              _step == 0 ? s.onboardingStep1Of2 : s.onboardingStep2Of2,
              style: TextStyle(
                fontSize: 11.5,
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _step == 0 ? 0.5 : 1.0,
                      minHeight: 7,
                      backgroundColor: MizanColors.surfaceInset,
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_step == 0) _buildStep1(s) else _buildStep2(s),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(AppStrings s) {
    final vm = widget.viewModel;
    final hasLocalGroup = vm.group.members.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.onboardingStep1AccountTitle,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),

        // Group section
        if (_isCreate) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MizanColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: MizanColors.gold.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _groupNameCtrl,
                  decoration: InputDecoration(
                    labelText: s.groupNameLabel,
                    prefixIcon: const Icon(Icons.groups_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 18,
                      color: MizanColors.goldLight,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.weighInReminderTitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: MizanColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DropdownButton<int>(
                      value: _weighInDay,
                      dropdownColor: MizanColors.surfaceRaised,
                      items: [
                        for (var d = 1; d <= 28; d++)
                          DropdownMenuItem<int>(
                            value: d,
                            child: Text(s.weighInDayBadge(d)),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _weighInDay = v);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ] else ...[
          if (hasLocalGroup)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: MizanColors.emeraldSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: MizanColors.emerald.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    color: MizanColors.emeraldLight,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.lanGroupReadyLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: MizanColors.emeraldLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          s.groupMembersCountBadge(
                            vm.group.localizedName(vm.locale),
                            vm.group.members.length,
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _showLanPullBox = !_showLanPullBox),
                    child: Text(
                      vm.locale == AppLocale.ar ? 'واي فاي LAN' : 'Wi-Fi LAN',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          if (_showLanPullBox)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: MizanColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: MizanColors.sky.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.wifi_tethering_rounded,
                        color: MizanColors.sky,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.lanPullOptionalTitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.lanPullOptionalSubtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: MizanColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _lanIpCtrl,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            hintText: s.joinLanIpHint,
                            prefixIcon: const Icon(
                              Icons.router_rounded,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isPullingLan
                            ? null
                            : () => _pullGroupOverLan(s),
                        child: _isPullingLan
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(vm.locale == AppLocale.ar ? 'اتصال' : 'Pull'),
                      ),
                    ],
                  ),
                  if (_lanStatusMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _lanStatusMsg!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _lanStatusSuccess
                            ? MizanColors.emeraldLight
                            : MizanColors.rose,
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],

        // Account fields card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MizanColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _displayNameCtrl,
                decoration: InputDecoration(
                  labelText: s.displayNameLabel,
                  prefixIcon: const Icon(Icons.badge_outlined, size: 19),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _usernameCtrl,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: s.usernameLabel,
                  prefixIcon: const Icon(
                    Icons.alternate_email_rounded,
                    size: 19,
                  ),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _pinCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                obscureText: true,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: s.pinLabel,
                  counterText: '',
                  prefixIcon: const Icon(Icons.pin_outlined, size: 19),
                ),
                onChanged: (_) => setState(() => _error = null),
              ),
            ],
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(
              color: MizanColors.rose,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => _goToStep2(s),
          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
          label: Text(s.onboardingNextBtn),
        ),
      ],
    );
  }

  Widget _buildStep2(AppStrings s) {
    final suggestion = _computeSuggestion();
    final curWeight = double.tryParse(_currentWeightCtrl.text.trim()) ?? 85.0;
    final height = double.tryParse(_heightCtrl.text.trim()) ?? 175.0;
    final age = int.tryParse(_ageCtrl.text.trim()) ?? 28;
    final chosenProfile = CalorieProfile(
      sex: _sex,
      heightCm: height.clamp(120.0, 230.0),
      age: age.clamp(14, 90),
      activityLevel: _activity,
      lossPace: _pace,
    );
    final chosenDailyCals = CalorieCalculator.calculateDailyCalories(
      curWeight.clamp(35.0, 300.0),
      chosenProfile,
    );
    final bmr = CalorieCalculator.calculateBmr(
      curWeight.clamp(35.0, 300.0),
      chosenProfile,
    );
    final safeMin = CalorieCalculator.getSafeMinimumCalories(_sex);
    final showSafetyWarn =
        _pace != WeightLossPace.maintain &&
        (chosenDailyCals < safeMin || chosenDailyCals < bmr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.onboardingStep2BodyTitle,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),

        // Body Metrics Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MizanColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<Sex>(
                segments: [
                  ButtonSegment<Sex>(
                    value: Sex.male,
                    label: Text(s.maleLabel),
                    icon: const Icon(Icons.male_rounded, size: 17),
                  ),
                  ButtonSegment<Sex>(
                    value: Sex.female,
                    label: Text(s.femaleLabel),
                    icon: const Icon(Icons.female_rounded, size: 17),
                  ),
                ],
                selected: {_sex},
                onSelectionChanged: (v) {
                  setState(() {
                    _sex = v.first;
                    _error = null;
                    _syncSuggestionIntoInputs();
                  });
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ageCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(labelText: s.ageLabel),
                      onChanged: (_) => setState(() {
                        _error = null;
                        _syncSuggestionIntoInputs();
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _heightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(labelText: s.heightLabel),
                      onChanged: (_) => setState(() {
                        _error = null;
                        _syncSuggestionIntoInputs();
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _currentWeightCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: s.startWeightLabel,
                      ),
                      onChanged: (_) => setState(() {
                        _error = null;
                        _syncSuggestionIntoInputs();
                      }),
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
                      label: Text(
                        s.activityName(level),
                        style: const TextStyle(fontSize: 12),
                      ),
                      selected: _activity == level,
                      onSelected: (_) {
                        setState(() {
                          _activity = level;
                          _syncSuggestionIntoInputs();
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Smart Healthy Goal Suggestion Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: MizanColors.isDark
                  ? const [Color(0xFF0E342A), Color(0xFF132238)]
                  : const [Color(0xFFE2F7EE), Color(0xFFFFF8E1)],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: MizanColors.emerald.withValues(alpha: 0.55),
              width: 1.4,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: MizanColors.goldLight,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.smartSuggestionTitle,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SuggestionMetricPill(
                    label: s.smartSuggestionHealthyRange,
                    value:
                        '${suggestion.healthyMinWeightKg.toStringAsFixed(0)}–${suggestion.healthyMaxWeightKg.toStringAsFixed(0)} kg',
                    color: MizanColors.sky,
                  ),
                  _SuggestionMetricPill(
                    label: s.smartSuggestionTarget,
                    value:
                        '${suggestion.suggestedTargetWeightKg.toStringAsFixed(1)} kg',
                    color: MizanColors.emeraldLight,
                  ),
                  _SuggestionMetricPill(
                    label: s.smartSuggestionCalories,
                    value: '${suggestion.dailyCalories} ${s.kcalUnit}',
                    color: MizanColors.goldLight,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${s.smartSuggestionPace}: ${s.paceTitle(suggestion.suggestedPace)}'
                '${suggestion.estimatedWeeks > 0 ? ' · ${s.smartSuggestionWeeks(suggestion.estimatedWeeks)}' : ''}',
                style: TextStyle(
                  fontSize: 12.5,
                  color: MizanColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_userEditedTarget || _userEditedPace) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _userEditedTarget = false;
                        _userEditedPace = false;
                        _syncSuggestionIntoInputs(force: true);
                      });
                    },
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 15),
                    label: Text(s.applySmartSuggestionBtn),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // User Editable Goal Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MizanColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: MizanColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.customizeGoalHeader,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _targetWeightCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: s.targetWeightLabel,
                  prefixIcon: const Icon(Icons.flag_rounded, size: 19),
                ),
                onChanged: (_) => setState(() {
                  _userEditedTarget = true;
                  _error = null;
                }),
              ),
              const SizedBox(height: 12),
              Text(
                '${s.lossPaceLabel} (${s.dailyTargetLabel}: $chosenDailyCals ${s.kcalUnit})',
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
                  for (final pace in WeightLossPace.values)
                    ChoiceChip(
                      label: Text(
                        s.paceTitle(pace),
                        style: const TextStyle(fontSize: 11.5),
                      ),
                      selected: _pace == pace,
                      onSelected: (_) {
                        setState(() {
                          _userEditedPace = true;
                          _pace = pace;
                        });
                      },
                    ),
                ],
              ),
              if (showSafetyWarn) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: MizanColors.roseSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: MizanColors.rose.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: MizanColors.rose,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.safetyWarningBody(chosenDailyCals, safeMin, bmr),
                          style: TextStyle(
                            color: MizanColors.rose,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(
            _error!,
            style: TextStyle(
              color: MizanColors.rose,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: _isCreate
                ? MizanColors.gold
                : MizanColors.emerald,
            foregroundColor: MizanColors.onAccent,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: () => _submit(s),
          icon: const Icon(Icons.rocket_launch_rounded, size: 19),
          label: Text(
            _isCreate
                ? s.onboardingFinishCreateBtn
                : s.onboardingFinishJoinBtn,
          ),
        ),
      ],
    );
  }
}

class _SuggestionMetricPill extends StatelessWidget {
  const _SuggestionMetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: MizanColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: MizanColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
