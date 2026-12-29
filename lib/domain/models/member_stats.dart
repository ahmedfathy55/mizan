class MemberStats {
  const MemberStats({
    required this.goalProgressPoints,
    required this.calorieDisciplinePoints,
    required this.compliantDaysCount,
    required this.achievementRewardPoints,
    required this.progressPoints,
    required this.adminPointsAdjustment,
    required this.totalPoints,
    required this.weightLost,
    required this.totalToLose,
    required this.goalPercent,
    required this.overCalorieFreeDaysDeducted,
    required this.manualFreeDaysUsed,
    required this.freeDaysRemaining,
    required this.loggingStreakDays,
    required this.weightLogCount,
    required this.workoutCount,
    required this.totalBurnedCalories,
    required this.maxSingleWorkoutBurn,
    required this.uniqueWorkoutDays,
    required this.hasActiveDoubleBoost,
    required this.hasLegendaryAura,
    this.latestWeightDelta,
  });

  final int goalProgressPoints;
  final int calorieDisciplinePoints;
  final int compliantDaysCount;
  final int achievementRewardPoints;
  final int progressPoints;
  final int adminPointsAdjustment;
  final int totalPoints;
  final double weightLost;
  final double totalToLose;
  final int goalPercent;
  final int overCalorieFreeDaysDeducted;
  final int manualFreeDaysUsed;
  final int freeDaysRemaining;
  final int loggingStreakDays;
  final int weightLogCount;
  final int workoutCount;
  final int totalBurnedCalories;
  final int maxSingleWorkoutBurn;
  final int uniqueWorkoutDays;
  final bool hasActiveDoubleBoost;
  final bool hasLegendaryAura;
  final double? latestWeightDelta;
}
