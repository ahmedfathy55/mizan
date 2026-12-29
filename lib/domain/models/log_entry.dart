import 'enums.dart';

class LogEntry {
  const LogEntry({
    required this.id,
    required this.type,
    required this.date,
    required this.createdAt,
    this.weight,
    this.delta,
    this.pointsDelta = 0,
    this.note,
    this.recipeId,
    this.templateId,
    this.recipeName,
    this.recipeNameAr,
    this.calories,
    this.carbs,
    this.fat,
    this.protein,
    this.burnedCalories,
    this.durationMin,
  });

  final String id;
  final LogEntryType type;
  final String date; // YYYY-MM-DD
  final int createdAt; // millisecondsSinceEpoch
  final double? weight;
  final double? delta;
  final int pointsDelta;
  final String? note;
  final String? recipeId;
  final String? templateId;
  final String? recipeName;
  final String? recipeNameAr;
  final int? calories;
  final double? carbs;
  final double? fat;
  final double? protein;
  final int? burnedCalories;
  final int? durationMin;

  LogEntry copyWith({
    String? id,
    LogEntryType? type,
    String? date,
    int? createdAt,
    double? weight,
    double? delta,
    int? pointsDelta,
    String? note,
    String? recipeId,
    String? templateId,
    String? recipeName,
    String? recipeNameAr,
    int? calories,
    double? carbs,
    double? fat,
    double? protein,
    int? burnedCalories,
    int? durationMin,
  }) {
    return LogEntry(
      id: id ?? this.id,
      type: type ?? this.type,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      weight: weight ?? this.weight,
      delta: delta ?? this.delta,
      pointsDelta: pointsDelta ?? this.pointsDelta,
      note: note ?? this.note,
      recipeId: recipeId ?? this.recipeId,
      templateId: templateId ?? this.templateId,
      recipeName: recipeName ?? this.recipeName,
      recipeNameAr: recipeNameAr ?? this.recipeNameAr,
      calories: calories ?? this.calories,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      protein: protein ?? this.protein,
      burnedCalories: burnedCalories ?? this.burnedCalories,
      durationMin: durationMin ?? this.durationMin,
    );
  }

  factory LogEntry.fromJson(Map<String, dynamic> json) {
    return LogEntry(
      id: json['id'] as String? ?? '',
      type: LogEntryType.fromJson(json['type'] as String?),
      date: json['date'] as String? ?? '',
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
      weight: (json['weight'] as num?)?.toDouble(),
      delta: (json['delta'] as num?)?.toDouble(),
      pointsDelta: (json['pointsDelta'] as num?)?.toInt() ?? 0,
      note: json['note'] as String?,
      recipeId: json['recipeId'] as String?,
      templateId: json['templateId'] as String?,
      recipeName: json['recipeName'] as String?,
      recipeNameAr: json['recipeNameAr'] as String?,
      calories: (json['calories'] as num?)?.toInt(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
      protein: (json['protein'] as num?)?.toDouble(),
      burnedCalories: (json['burnedCalories'] as num?)?.toInt(),
      durationMin: (json['durationMin'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.jsonValue,
      'date': date,
      'createdAt': createdAt,
      if (weight != null) 'weight': weight,
      if (delta != null) 'delta': delta,
      'pointsDelta': pointsDelta,
      if (note != null) 'note': note,
      if (recipeId != null) 'recipeId': recipeId,
      if (templateId != null) 'templateId': templateId,
      if (recipeName != null) 'recipeName': recipeName,
      if (recipeNameAr != null) 'recipeNameAr': recipeNameAr,
      if (calories != null) 'calories': calories,
      if (carbs != null) 'carbs': carbs,
      if (fat != null) 'fat': fat,
      if (protein != null) 'protein': protein,
      if (burnedCalories != null) 'burnedCalories': burnedCalories,
      if (durationMin != null) 'durationMin': durationMin,
    };
  }
}
