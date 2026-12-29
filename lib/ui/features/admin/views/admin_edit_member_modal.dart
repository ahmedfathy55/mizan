import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/models/group_state.dart';
import '../../../../domain/models/member_profile.dart';
import '../../../../domain/models/member_stats.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../app_shell/view_models/mizan_view_model.dart';

class AdminEditMemberModal extends StatefulWidget {
  const AdminEditMemberModal({
    super.key,
    required this.member,
    required this.stats,
    required this.group,
    required this.locale,
    required this.onSave,
    this.onDelete,
  });

  final MemberProfile member;
  final MemberStats stats;
  final GroupState group;
  final AppLocale locale;
  final ValueChanged<AdminMemberUpdatePayload> onSave;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context, {
    required MemberProfile member,
    required MemberStats stats,
    required GroupState group,
    required AppLocale locale,
    required ValueChanged<AdminMemberUpdatePayload> onSave,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AdminEditMemberModal(
        member: member,
        stats: stats,
        group: group,
        locale: locale,
        onSave: onSave,
        onDelete: onDelete,
      ),
    );
  }

  @override
  State<AdminEditMemberModal> createState() => _AdminEditMemberModalState();
}

class _AdminEditMemberModalState extends State<AdminEditMemberModal> {
  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _pointsCtrl;
  late final TextEditingController _freeDaysCtrl;
  late final TextEditingController _winsCountCtrl;
  late bool _isMonthlyChampion;
  late bool _isAnnualLegend;

  @override
  void initState() {
    super.initState();
    _displayNameCtrl = TextEditingController(
      text: widget.member.localizedName(widget.locale),
    );
    _usernameCtrl = TextEditingController(text: widget.member.username);
    _pinCtrl = TextEditingController(text: widget.member.pin);
    _weightCtrl = TextEditingController(
      text: widget.member.currentWeight.toStringAsFixed(1),
    );
    _pointsCtrl = TextEditingController(text: '${widget.stats.totalPoints}');
    _freeDaysCtrl =
        TextEditingController(text: '${widget.stats.freeDaysRemaining}');
    _winsCountCtrl =
        TextEditingController(text: '${widget.member.monthlyWinsCount}');
    _isMonthlyChampion = widget.member.isMonthlyChampion &&
        widget.group.monthlyChampionId == widget.member.id;
    _isAnnualLegend = widget.group.annualLegendId == widget.member.id;
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _usernameCtrl.dispose();
    _pinCtrl.dispose();
    _weightCtrl.dispose();
    _pointsCtrl.dispose();
    _freeDaysCtrl.dispose();
    _winsCountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final w = double.tryParse(_weightCtrl.text) ?? widget.member.currentWeight;
    final p = int.tryParse(_pointsCtrl.text) ?? widget.stats.totalPoints;
    final f =
        int.tryParse(_freeDaysCtrl.text) ?? widget.stats.freeDaysRemaining;
    final wins =
        int.tryParse(_winsCountCtrl.text) ?? widget.member.monthlyWinsCount;

    widget.onSave(
      AdminMemberUpdatePayload(
        memberId: widget.member.id,
        displayName: _displayNameCtrl.text.trim(),
        username: _usernameCtrl.text.trim(),
        pin: _pinCtrl.text.trim(),
        targetWeightKg: w.clamp(30.0, 300.0),
        targetNetPoints: p < 0 ? 0 : p,
        targetFreeDaysRemaining: f.clamp(0, 100),
        targetMonthlyWinsCount: wins.clamp(0, 999),
        isMonthlyChampion: _isMonthlyChampion,
        isAnnualLegend: _isAnnualLegend,
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(AppStrings s) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteMemberConfirmTitle),
        content: Text(
          s.deleteMemberConfirmBody(widget.member.localizedName(widget.locale)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancelBtn),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: MizanColors.rose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.deleteMemberBtn),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
      widget.onDelete?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.locale);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final canDelete = !widget.member.isAdmin && widget.onDelete != null;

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
                  Icon(
                    Icons.admin_panel_settings_rounded,
                    color: MizanColors.emeraldLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${s.adminEditTitle} · ${widget.member.localizedName(widget.locale)}',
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
              Text(
                s.adminEditSubtitle,
                style: TextStyle(
                  color: MizanColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _displayNameCtrl,
                decoration: InputDecoration(labelText: s.displayNameLabel),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _usernameCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: s.usernameLabel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _pinCtrl,
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: s.pinLabel,
                        counterText: '',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: s.adminWeightField),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _pointsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: s.adminPointsField),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _freeDaysCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          InputDecoration(labelText: s.adminFreeDaysField),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _winsCountCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          InputDecoration(labelText: s.adminWinsCountField),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isMonthlyChampion,
                activeThumbColor: MizanColors.goldLight,
                title: Text(
                  s.adminMakeChampion,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onChanged: (val) => setState(() => _isMonthlyChampion = val),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _isAnnualLegend,
                activeThumbColor: MizanColors.championPurple,
                title: Text(
                  s.adminMakeLegend,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onChanged: (val) => setState(() => _isAnnualLegend = val),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _submit,
                child: Text(s.saveBtn),
              ),
              const SizedBox(height: 12),
              if (canDelete)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MizanColors.rose,
                    side: BorderSide(
                      color: MizanColors.rose.withValues(alpha: 0.55),
                    ),
                  ),
                  onPressed: () => _confirmDelete(s),
                  icon: const Icon(Icons.delete_forever_rounded, size: 18),
                  label: Text(s.deleteMemberBtn),
                )
              else if (widget.member.isAdmin)
                Text(
                  s.cannotDeleteAdminHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: MizanColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
