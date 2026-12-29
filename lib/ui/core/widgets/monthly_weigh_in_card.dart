import 'package:flutter/material.dart';

import '../../features/app_shell/view_models/mizan_view_model.dart';
import '../l10n/app_strings.dart';
import '../theme/mizan_theme.dart';

class MonthlyWeighInCard extends StatelessWidget {
  const MonthlyWeighInCard({
    super.key,
    required this.viewModel,
    this.onLogWeightNow,
  });

  final MizanViewModel viewModel;
  final VoidCallback? onLogWeightNow;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(viewModel.locale);
    final member = viewModel.currentMember;
    final status = viewModel.currentWeighInStatus;
    if (member == null || status == null) return const SizedBox.shrink();

    final bool urgent = status.needsAction;
    final bool done = status.completedThisCycle;
    final bool soon = status.isUpcomingSoon;

    final Color accent = urgent
        ? MizanColors.rose
        : (done
              ? MizanColors.emeraldLight
              : (soon ? MizanColors.goldLight : MizanColors.sky));

    final IconData icon = urgent
        ? Icons.notifications_active_rounded
        : (done
              ? Icons.check_circle_rounded
              : Icons.calendar_month_rounded);

    final String title = status.isDueToday && !done
        ? s.weighInDueTodayTitle
        : (status.isOverdue
              ? s.weighInOverdueTitle
              : (done ? s.weighInDoneTitle : s.weighInReminderTitle));

    final String subtitle = urgent
        ? s.weighInDueBody(status.weighInDay)
        : s.weighInCountdownText(status.daysUntilNext, status.weighInDay);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: urgent ? MizanColors.roseSoft : MizanColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: accent.withValues(alpha: urgent ? 0.6 : 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: urgent ? MizanColors.rose : MizanColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            s.weighInDayBadge(status.weighInDay),
                            style: TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              fontFeatures: MizanTheme.tabularNumbers,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: MizanColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (urgent && onLogWeightNow != null) ...[
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: MizanColors.gold,
                foregroundColor: MizanColors.onAccent,
                minimumSize: const Size(0, 42),
              ),
              onPressed: onLogWeightNow,
              icon: const Icon(Icons.scale_rounded, size: 18),
              label: Text(s.weighInNowBtn),
            ),
          ],
          if (member.isAdmin) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.weighInDaySettingLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: MizanColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DropdownButton<int>(
                  value: viewModel.group.monthlyWeighInDay.clamp(1, 28),
                  dropdownColor: MizanColors.surfaceRaised,
                  underline: const SizedBox.shrink(),
                  style: TextStyle(
                    color: MizanColors.goldLight,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    fontFeatures: MizanTheme.tabularNumbers,
                  ),
                  items: [
                    for (var d = 1; d <= 28; d++)
                      DropdownMenuItem<int>(
                        value: d,
                        child: Text(s.weighInDayBadge(d)),
                      ),
                  ],
                  onChanged: (val) {
                    if (val == null) return;
                    viewModel.updateMonthlyWeighInDay(val);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.weighInDaySavedToast)),
                    );
                  },
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
