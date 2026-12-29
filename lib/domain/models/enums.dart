enum AppLocale {
  ar,
  en;

  String get code => name;

  bool get isRtl => this == AppLocale.ar;

  static AppLocale fromCode(String? code) =>
      code == 'en' ? AppLocale.en : AppLocale.ar;
}

enum AppThemeMode {
  dark,
  light;

  String get code => name;

  bool get isDark => this == AppThemeMode.dark;

  static AppThemeMode fromCode(String? code) =>
      code == 'light' ? AppThemeMode.light : AppThemeMode.dark;
}

enum ScreenTab {
  leaderboard,
  tracker,
  meals,
  trophies,
}

enum AvatarIconKey {
  initials,
  flame,
  shield,
  mountain,
  zap,
  compass,
  dumbbell;

  static AvatarIconKey fromName(String? value) {
    return AvatarIconKey.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AvatarIconKey.initials,
    );
  }
}

enum AvatarTone {
  emerald,
  gold,
  slate,
  teal,
  amber,
  sky;

  static AvatarTone fromName(String? value) {
    return AvatarTone.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AvatarTone.emerald,
    );
  }
}

enum LogEntryType {
  weight('weight'),
  cheat('cheat'), // legacy JSON compatibility only (no longer used in UI/scoring)
  freeDay('free_day'),
  bonusDay('bonus_day'),
  meal('meal'),
  exercise('exercise');

  const LogEntryType(this.jsonValue);
  final String jsonValue;

  static LogEntryType fromJson(String? value) {
    return LogEntryType.values.firstWhere(
      (e) => e.jsonValue == value || e.name == value,
      orElse: () => LogEntryType.weight,
    );
  }
}

enum Sex {
  male,
  female;

  static Sex fromName(String? value) =>
      value == 'female' ? Sex.female : Sex.male;
}

enum ActivityLevel {
  sedentary(1.2),
  light(1.375),
  moderate(1.55),
  heavy(1.725);

  const ActivityLevel(this.factor);
  final double factor;

  static ActivityLevel fromName(String? value) {
    return ActivityLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ActivityLevel.light,
    );
  }
}

enum WeightLossPace {
  maintain(0),
  slow(250),
  moderate(500),
  fast(750),
  aggressive(1000);

  const WeightLossPace(this.dailyDeficit);
  final int dailyDeficit;

  static WeightLossPace fromName(String? value) {
    return WeightLossPace.values.firstWhere(
      (e) => e.name == value,
      orElse: () => WeightLossPace.moderate,
    );
  }
}

enum RecipeCategoryId {
  poultry('poultry'),
  meat('meat'),
  seafood('seafood'),
  egyptianVeg('egyptian_veg'),
  carbs('carbs'),
  eggsSalads('eggs_salads'),
  dessertsDrinks('desserts_drinks'),
  quickEgyptian('quick_egyptian');

  const RecipeCategoryId(this.jsonValue);
  final String jsonValue;

  static RecipeCategoryId fromJson(String? value) {
    return RecipeCategoryId.values.firstWhere(
      (e) => e.jsonValue == value || e.name == value,
      orElse: () => RecipeCategoryId.poultry,
    );
  }
}

enum WeightUnit {
  kg,
  lb;

  static WeightUnit fromName(String? value) =>
      value == 'lb' ? WeightUnit.lb : WeightUnit.kg;
}

enum BadgeTier {
  champion,
  gold,
  silver,
  bronze;
}

enum TrophyId {
  // ===== Champions Tier (Legendary & Exclusive) =====
  monthlyChampion('monthly_champion'),
  recordHolder('record_holder'),
  annualLegend('annual_legend'),
  perfectFinish('perfect_finish'),
  streak90('streak_90'),
  ironAthlete50('iron_athlete_50'),
  infernoBurn25k('inferno_burn_25k'),

  // ===== Gold Tier (Rare) =====
  goalCrusher('goal_crusher'),
  streak30('streak_30'),
  cleanMonth('clean_month'),
  freeSpirit('free_spirit'),
  centuryClub('century_club'),
  workoutMachine25('workout_machine_25'),
  burnTitan10k('burn_titan_10k'),
  beastSession600('beast_session_600'),

  // ===== Silver Tier (Uncommon) =====
  streak14('streak_14'),
  goal5('goal_5'),
  ironWill('iron_will'),
  workoutWarrior10('workout_warrior_10'),
  burnMaster2500('burn_master_2500'),
  workoutDays5('workout_days_5'),

  // ===== Bronze Tier (Starter) =====
  firstDrop('first_drop'),
  streak3('streak_3'),
  workoutStarter('workout_starter'),
  calorieBurner500('calorie_burner_500'),
  singleSession300('single_session_300');

  const TrophyId(this.jsonValue);
  final String jsonValue;
}

enum SyncOpKind {
  weight('weight'),
  meal('meal'),
  exercise('exercise'),
  freeDay('free_day'),
  reward('reward'),
  shield('shield'),
  undo('undo'),
  profile('profile'),
  member('member'),
  settings('settings'),
  award('award'),
  admin('admin');

  const SyncOpKind(this.jsonValue);
  final String jsonValue;

  static SyncOpKind fromJson(String? value) {
    return SyncOpKind.values.firstWhere(
      (e) => e.jsonValue == value || e.name == value,
      orElse: () => SyncOpKind.profile,
    );
  }
}
