import 'enums.dart';

class CalorieProfile {
  const CalorieProfile({
    required this.sex,
    required this.heightCm,
    required this.age,
    required this.activityLevel,
    this.lossPace = WeightLossPace.moderate,
  });

  static const CalorieProfile defaultProfile = CalorieProfile(
    sex: Sex.male,
    heightCm: 175,
    age: 29,
    activityLevel: ActivityLevel.light,
    lossPace: WeightLossPace.moderate,
  );

  final Sex sex;
  final double heightCm;
  final int age;
  final ActivityLevel activityLevel;
  final WeightLossPace lossPace;

  CalorieProfile copyWith({
    Sex? sex,
    double? heightCm,
    int? age,
    ActivityLevel? activityLevel,
    WeightLossPace? lossPace,
  }) {
    return CalorieProfile(
      sex: sex ?? this.sex,
      heightCm: heightCm ?? this.heightCm,
      age: age ?? this.age,
      activityLevel: activityLevel ?? this.activityLevel,
      lossPace: lossPace ?? this.lossPace,
    );
  }

  factory CalorieProfile.fromJson(Map<String, dynamic> json) {
    return CalorieProfile(
      sex: Sex.fromName(json['sex'] as String?),
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 175,
      age: (json['age'] as num?)?.toInt() ?? 29,
      activityLevel: ActivityLevel.fromName(json['activityLevel'] as String?),
      lossPace: WeightLossPace.fromName(json['lossPace'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sex': sex.name,
      'heightCm': heightCm,
      'age': age,
      'activityLevel': activityLevel.name,
      'lossPace': lossPace.name,
    };
  }
}
