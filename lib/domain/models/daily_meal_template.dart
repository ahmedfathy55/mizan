import 'enums.dart';

class DailyMealTemplate {
  const DailyMealTemplate({
    required this.id,
    required this.name,
    this.nameAr,
    required this.calories,
  });

  final String id;
  final String name;
  final String? nameAr;
  final int calories;

  String localizedName(AppLocale locale) {
    if (locale == AppLocale.ar) {
      return (nameAr != null && nameAr!.trim().isNotEmpty) ? nameAr! : name;
    }
    return name;
  }

  DailyMealTemplate copyWith({
    String? id,
    String? name,
    String? nameAr,
    int? calories,
  }) {
    return DailyMealTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      calories: calories ?? this.calories,
    );
  }

  factory DailyMealTemplate.fromJson(Map<String, dynamic> json) {
    return DailyMealTemplate(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nameAr: json['nameAr'] as String?,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (nameAr != null) 'nameAr': nameAr,
      'calories': calories,
    };
  }
}
