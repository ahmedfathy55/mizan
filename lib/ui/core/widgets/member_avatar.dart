import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';
import '../theme/mizan_theme.dart';

class MemberAvatar extends StatelessWidget {
  const MemberAvatar({
    super.key,
    required this.name,
    required this.icon,
    required this.tone,
    this.size = 44,
    this.showCrown = false,
  });

  final String name;
  final AvatarIconKey icon;
  final AvatarTone tone;
  final double size;
  final bool showCrown;

  Color _toneColor() => switch (tone) {
    AvatarTone.emerald => MizanColors.emerald,
    AvatarTone.gold => MizanColors.goldLight,
    AvatarTone.teal => MizanColors.teal,
    AvatarTone.sky => MizanColors.sky,
    AvatarTone.amber => MizanColors.amber,
    AvatarTone.slate => MizanColors.textSecondary,
  };

  String _initials() {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  IconData? _iconData() => switch (icon) {
    AvatarIconKey.initials => null,
    AvatarIconKey.flame => Icons.local_fire_department_rounded,
    AvatarIconKey.shield => Icons.shield_rounded,
    AvatarIconKey.mountain => Icons.terrain_rounded,
    AvatarIconKey.zap => Icons.bolt_rounded,
    AvatarIconKey.compass => Icons.explore_rounded,
    AvatarIconKey.dumbbell => Icons.fitness_center_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final accent = _toneColor();
    final glyph = _iconData();

    return SizedBox(
      width: size,
      height: size + (showCrown ? 8 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(size * 0.32),
              border: Border.all(
                color: showCrown
                    ? MizanColors.goldLight
                    : accent.withValues(alpha: 0.42),
                width: showCrown ? 1.8 : 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: glyph != null
                ? Icon(glyph, color: accent, size: size * 0.46)
                : Text(
                    _initials(),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.34,
                    ),
                  ),
          ),
          if (showCrown)
            Positioned(
              top: -4,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: MizanColors.goldLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.workspace_premium_rounded,
                  size: 15,
                  color: MizanColors.canvas,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
