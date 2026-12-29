import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../../domain/models/group_state.dart';
import '../../../../domain/models/member_profile.dart';
import '../../../../domain/models/member_stats.dart';
import '../../../../domain/services/trophy_engine.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../../core/widgets/trophy_badge_icon.dart';

class MemberBadgesModal extends StatelessWidget {
  const MemberBadgesModal({
    super.key,
    required this.member,
    required this.stats,
    required this.group,
    required this.locale,
  });

  final MemberProfile member;
  final MemberStats stats;
  final GroupState group;
  final AppLocale locale;

  static Future<void> show(
    BuildContext context, {
    required MemberProfile member,
    required MemberStats stats,
    required GroupState group,
    required AppLocale locale,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MemberBadgesModal(
        member: member,
        stats: stats,
        group: group,
        locale: locale,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(locale);
    final earned = TrophyEngine.getEarnedBadgesSorted(member, stats, group);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
                  MemberAvatar(
                    name: member.localizedName(locale),
                    icon: member.avatarIcon,
                    tone: member.avatarTone,
                    showCrown: member.isMonthlyChampion &&
                        group.monthlyChampionId == member.id,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.localizedName(locale),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${s.badgesPopupTitle} · ${earned.length}',
                          style: TextStyle(
                            color: MizanColors.textSecondary,
                            fontSize: 12.5,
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
              const SizedBox(height: 16),
              if (earned.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    s.noBadgesYet,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: MizanColors.textSecondary),
                  ),
                )
              else
                for (final badge in earned) ...[
                  Builder(
                    builder: (context) {
                      final copy = s.trophyCopy(badge.id);
                      final palette = TierPalette.forTier(badge.tier);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          children: [
                            TrophyBadgeIcon(
                              trophyId: badge.id,
                              tier: badge.tier,
                              earned: true,
                              size: 40,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          copy.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.foreground
                                              .withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(99),
                                        ),
                                        child: Text(
                                          s.tierLabel(badge.tier),
                                          style: TextStyle(
                                            color: palette.foreground,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    copy.desc,
                                    style: TextStyle(
                                      color: MizanColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
