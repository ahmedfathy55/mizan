import 'enums.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.number,
    required this.category,
    required this.name,
    required this.nameAr,
    required this.servingLabel,
    required this.servingLabelAr,
    required this.calories,
    this.carbs,
    this.fat,
    this.protein,
    this.exactFromBook = false,
    required this.ingredients,
    required this.ingredientsAr,
    required this.steps,
    required this.stepsAr,
  });

  final String id;
  final int number;
  final RecipeCategoryId category;
  final String name;
  final String nameAr;
  final String servingLabel;
  final String servingLabelAr;
  final int calories;
  final double? carbs;
  final double? fat;
  final double? protein;
  final bool exactFromBook;
  final List<String> ingredients;
  final List<String> ingredientsAr;
  final List<String> steps;
  final List<String> stepsAr;

  String localizedName(AppLocale locale) =>
      locale == AppLocale.ar ? nameAr : name;

  String localizedServing(AppLocale locale) =>
      locale == AppLocale.ar ? servingLabelAr : servingLabel;

  List<String> localizedIngredients(AppLocale locale) =>
      locale == AppLocale.ar ? ingredientsAr : ingredients;

  List<String> localizedSteps(AppLocale locale) =>
      locale == AppLocale.ar ? stepsAr : steps;
}
