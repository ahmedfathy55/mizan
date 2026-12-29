import 'package:flutter/material.dart';

import '../../../../domain/models/enums.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/screen_help_modal.dart';
import '../../../core/widgets/share_sync_sheet.dart';
import '../../app_shell/view_models/mizan_view_model.dart';
import 'onboarding_profile_wizard.dart';
import 'sign_in_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  void _openShareSync() {
    ShareSyncSheet.show(context, widget.viewModel);
  }

  void _openSignIn() {
    SignInSheet.show(
      context,
      viewModel: widget.viewModel,
      onRequestJoin: () => _openWizard(OnboardingMode.joinGroup),
      onRequestCreate: () => _openWizard(OnboardingMode.createGroup),
    );
  }

  void _openWizard(OnboardingMode mode) {
    OnboardingProfileWizard.open(
      context,
      viewModel: widget.viewModel,
      mode: mode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final hasGroup = vm.group.members.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Quiet, uncluttered top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.shareSheetTitle,
                    onPressed: _openShareSync,
                    icon: Icon(
                      Icons.share_rounded,
                      color: MizanColors.sky,
                      size: 21,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: vm.isDarkMode
                        ? (vm.locale == AppLocale.ar
                              ? 'الوضع النهاري'
                              : 'Light Mode')
                        : (vm.locale == AppLocale.ar
                              ? 'الوضع الليلي'
                              : 'Dark Mode'),
                    onPressed: vm.toggleThemeMode,
                    icon: Icon(
                      vm.isDarkMode
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: MizanColors.goldLight,
                      size: 21,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: vm.locale == AppLocale.ar
                        ? 'شرح الصفحة'
                        : 'Screen Guide',
                    onPressed: () => ScreenHelpModal.show(
                      context,
                      topic: ScreenHelpTopic.login,
                      locale: vm.locale,
                    ),
                    icon: Icon(
                      Icons.help_outline_rounded,
                      color: MizanColors.emeraldLight,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 4),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: vm.toggleLocale,
                    icon: const Icon(Icons.language_rounded, size: 15),
                    label: Text(
                      s.switchLang,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),

            // Centered ultra-simple 3-button welcome experience
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        // Hero emblem
                        Center(
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topRight,
                                end: Alignment.bottomLeft,
                                colors: [
                                  MizanColors.emerald,
                                  MizanColors.gold,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: MizanColors.emerald.withValues(
                                    alpha: 0.28,
                                  ),
                                  blurRadius: 22,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.scale_rounded,
                              size: 42,
                              color: MizanColors.onAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          s.welcomeHeadline,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.welcomeSubtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: MizanColors.textSecondary,
                            height: 1.45,
                          ),
                        ),
                        if (hasGroup) ...[
                          const SizedBox(height: 14),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: MizanColors.emeraldSoft,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: MizanColors.emerald.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.groups_rounded,
                                    size: 16,
                                    color: MizanColors.emeraldLight,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      s.groupMembersCountBadge(
                                        vm.group.localizedName(vm.locale),
                                        vm.group.members.length,
                                      ),
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: MizanColors.emeraldLight,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),

                        // 1. Sign In
                        _WelcomeActionCard(
                          icon: Icons.lock_open_rounded,
                          title: s.welcomeSignInTitle,
                          subtitle: s.welcomeSignInDesc,
                          accentColor: MizanColors.emerald,
                          accentTextColor: MizanColors.emeraldLight,
                          isPrimary: true,
                          onTap: _openSignIn,
                        ),
                        const SizedBox(height: 14),

                        // 2. Join Group
                        _WelcomeActionCard(
                          icon: Icons.group_add_rounded,
                          title: s.welcomeJoinTitle,
                          subtitle: s.welcomeJoinDesc,
                          accentColor: MizanColors.sky,
                          accentTextColor: MizanColors.sky,
                          onTap: () => _openWizard(OnboardingMode.joinGroup),
                        ),
                        const SizedBox(height: 14),

                        // 3. Create New Group
                        _WelcomeActionCard(
                          icon: Icons.add_circle_outline_rounded,
                          title: s.welcomeCreateTitle,
                          subtitle: s.welcomeCreateDesc,
                          accentColor: MizanColors.gold,
                          accentTextColor: MizanColors.goldLight,
                          onTap: () => _openWizard(OnboardingMode.createGroup),
                        ),
                        const SizedBox(height: 22),

                        // Subtle offline reassurance footer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 15,
                              color: MizanColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                s.offlineBadge,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: MizanColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeActionCard extends StatelessWidget {
  const _WelcomeActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.accentTextColor,
    required this.onTap,
    this.isPrimary = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color accentTextColor;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final bgColor = isPrimary
        ? accentColor.withValues(alpha: MizanColors.isDark ? 0.18 : 0.12)
        : MizanColors.surface;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: accentColor.withValues(alpha: isPrimary ? 0.65 : 0.42),
              width: isPrimary ? 1.6 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: accentTextColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: MizanColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: accentTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
