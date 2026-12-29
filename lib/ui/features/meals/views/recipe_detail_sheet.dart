import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/models/recipe.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';

class RecipeDetailSheet extends StatelessWidget {
  const RecipeDetailSheet({
    super.key,
    required this.recipe,
    required this.locale,
    required this.onLogRecipe,
  });

  final Recipe recipe;
  final AppLocale locale;
  final VoidCallback onLogRecipe;

  static Future<void> show(
    BuildContext context, {
    required Recipe recipe,
    required AppLocale locale,
    required VoidCallback onLogRecipe,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RecipeDetailSheet(
        recipe: recipe,
        locale: locale,
        onLogRecipe: onLogRecipe,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(locale);
    final ingredients = recipe.localizedIngredients(locale);
    final steps = recipe.localizedSteps(locale);

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: MizanColors.borderMuted,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#${recipe.number} · ${s.recipeCategoryLabel(recipe.category)}',
                            style: TextStyle(
                              color: MizanColors.emeraldLight,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            recipe.localizedName(locale),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${recipe.localizedServing(locale)} · ${recipe.calories} ${s.kcalUnit}',
                            style: TextStyle(
                              color: MizanColors.goldLight,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              fontFeatures: MizanTheme.tabularNumbers,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (recipe.protein != null ||
                    recipe.carbs != null ||
                    recipe.fat != null)
                  Row(
                    children: [
                      if (recipe.protein != null)
                        Expanded(
                          child: _macroBox(
                            s.proteinShort,
                            '${recipe.protein!.toStringAsFixed(0)}g',
                            MizanColors.emeraldLight,
                          ),
                        ),
                      if (recipe.carbs != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _macroBox(
                            s.carbsShort,
                            '${recipe.carbs!.toStringAsFixed(0)}g',
                            MizanColors.sky,
                          ),
                        ),
                      ],
                      if (recipe.fat != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _macroBox(
                            s.fatShort,
                            '${recipe.fat!.toStringAsFixed(0)}g',
                            MizanColors.goldLight,
                          ),
                        ),
                      ],
                    ],
                  ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Text(
                        s.ingredientsTitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final item in ingredients)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '• ',
                                style: TextStyle(color: MizanColors.emeraldLight),
                              ),
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: MizanColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 14),
                      Text(
                        s.stepsTitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (var i = 0; i < steps.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: MizanColors.emeraldSoft,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: MizanColors.emeraldLight,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  steps[i],
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: MizanColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    onLogRecipe();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: Text('${s.logRecipeBtn} (-${recipe.calories} ${s.kcalUnit})'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _macroBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: MizanColors.surfaceInset,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MizanColors.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: MizanColors.textMuted),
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
}
