import 'package:flutter/material.dart';

import '../../../../domain/models/daily_meal_template.dart';
import '../../../../domain/models/enums.dart';
import '../../../../domain/services/stats_calculator.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';

class ManageDailyMealsModal extends StatefulWidget {
  const ManageDailyMealsModal({
    super.key,
    required this.templates,
    required this.locale,
    required this.onSave,
  });

  final List<DailyMealTemplate> templates;
  final AppLocale locale;
  final ValueChanged<List<DailyMealTemplate>> onSave;

  static Future<void> show(
    BuildContext context, {
    required List<DailyMealTemplate> templates,
    required AppLocale locale,
    required ValueChanged<List<DailyMealTemplate>> onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ManageDailyMealsModal(
        templates: templates,
        locale: locale,
        onSave: onSave,
      ),
    );
  }

  @override
  State<ManageDailyMealsModal> createState() => _ManageDailyMealsModalState();
}

class _EditableMealRow {
  _EditableMealRow({
    required this.id,
    required String name,
    required String calories,
  }) : nameCtrl = TextEditingController(text: name),
       calCtrl = TextEditingController(text: calories);

  final String id;
  final TextEditingController nameCtrl;
  final TextEditingController calCtrl;

  void dispose() {
    nameCtrl.dispose();
    calCtrl.dispose();
  }
}

class _ManageDailyMealsModalState extends State<ManageDailyMealsModal> {
  late final List<_EditableMealRow> _rows;

  @override
  void initState() {
    super.initState();
    _rows = widget.templates
        .map(
          (tpl) => _EditableMealRow(
            id: tpl.id,
            name: tpl.localizedName(widget.locale),
            calories: '${tpl.calories}',
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    if (_rows.length >= StatsCalculator.maxDailyMealTemplates) return;
    setState(() {
      _rows.add(
        _EditableMealRow(
          id: 'tpl_${DateTime.now().microsecondsSinceEpoch}',
          name: '',
          calories: '250',
        ),
      );
    });
  }

  void _removeRow(int idx) {
    setState(() {
      final removed = _rows.removeAt(idx);
      removed.dispose();
    });
  }

  void _save() {
    final s = AppStrings(widget.locale);
    final result = <DailyMealTemplate>[];
    for (final row in _rows) {
      final kcal = int.tryParse(row.calCtrl.text.trim()) ?? 0;
      if (kcal <= 0) continue;
      final label = row.nameCtrl.text.trim().isNotEmpty
          ? row.nameCtrl.text.trim()
          : s.customMealDefaultName;
      result.add(
        DailyMealTemplate(
          id: row.id,
          name: label,
          nameAr: label,
          calories: kcal,
        ),
      );
    }
    widget.onSave(result);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.locale);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.restaurant_menu_rounded, color: MizanColors.emeraldLight),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      s.manageDailyMealsTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (var i = 0; i < _rows.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _rows[i].nameCtrl,
                          decoration: InputDecoration(
                            hintText: s.mealNameOptionalHint,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _rows[i].calCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            suffixText: s.kcalUnit,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _removeRow(i),
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: MizanColors.rose,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_rows.length < StatsCalculator.maxDailyMealTemplates)
                OutlinedButton.icon(
                  onPressed: _addRow,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.addMealRowBtn),
                ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _save,
                child: Text(s.saveBtn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
