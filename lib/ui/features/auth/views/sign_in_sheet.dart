import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/mizan_theme.dart';
import '../../../core/widgets/member_avatar.dart';
import '../../app_shell/view_models/mizan_view_model.dart';

class SignInSheet extends StatefulWidget {
  const SignInSheet({
    super.key,
    required this.viewModel,
    required this.onRequestJoin,
    required this.onRequestCreate,
  });

  final MizanViewModel viewModel;
  final VoidCallback onRequestJoin;
  final VoidCallback onRequestCreate;

  static Future<void> show(
    BuildContext context, {
    required MizanViewModel viewModel,
    required VoidCallback onRequestJoin,
    required VoidCallback onRequestCreate,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SignInSheet(
        viewModel: viewModel,
        onRequestJoin: onRequestJoin,
        onRequestCreate: onRequestCreate,
      ),
    );
  }

  @override
  State<SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<SignInSheet> {
  late final TextEditingController _usernameCtrl;
  final TextEditingController _pinCtrl = TextEditingController();
  final FocusNode _pinFocus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    final first = widget.viewModel.group.members.firstOrNull;
    _usernameCtrl = TextEditingController(text: first?.username ?? '');
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _pinCtrl.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  void _submit(AppStrings s) {
    final user = _usernameCtrl.text.trim();
    final pin = _pinCtrl.text.trim();
    if (user.isEmpty || pin.length != 4) {
      setState(() => _error = s.errorFillFields);
      return;
    }
    final ok = widget.viewModel.signIn(user, pin);
    if (!ok) {
      setState(() => _error = s.errorInvalidCreds);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final members = vm.group.members;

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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: MizanColors.emeraldSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MizanColors.emerald.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Icon(
                      Icons.lock_open_rounded,
                      color: MizanColors.emeraldLight,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.welcomeSignInTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          members.isEmpty
                              ? s.brand
                              : s.groupMembersCountBadge(
                                  vm.group.localizedName(vm.locale),
                                  members.length,
                                ),
                          style: TextStyle(
                            fontSize: 12,
                            color: MizanColors.textSecondary,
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
              if (members.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: MizanColors.surfaceInset,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: MizanColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.person_search_rounded,
                        size: 36,
                        color: MizanColors.goldLight,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.noLocalGroupYetHint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: MizanColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onRequestJoin();
                        },
                        icon: const Icon(Icons.group_add_rounded, size: 18),
                        label: Text(s.welcomeJoinTitle),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onRequestCreate();
                        },
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 18,
                        ),
                        label: Text(s.welcomeCreateTitle),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Text(
                  s.quickSwitchRealHint,
                  style: TextStyle(
                    fontSize: 12,
                    color: MizanColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final member in members)
                      ActionChip(
                        avatar: MemberAvatar(
                          name: member.localizedName(vm.locale),
                          icon: member.avatarIcon,
                          tone: member.avatarTone,
                          size: 26,
                          showCrown:
                              member.isMonthlyChampion &&
                              vm.group.monthlyChampionId == member.id,
                        ),
                        label: Text(
                          '${member.localizedName(vm.locale)}${member.isAdmin ? ' ★' : ''}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _usernameCtrl.text = member.username;
                            _pinCtrl.clear();
                            _error = null;
                          });
                          _pinFocus.requestFocus();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _usernameCtrl,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: s.usernameLabel,
                    prefixIcon: const Icon(
                      Icons.alternate_email_rounded,
                      size: 18,
                    ),
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _pinCtrl,
                  focusNode: _pinFocus,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: s.pinLabel,
                    counterText: '',
                    prefixIcon: const Icon(Icons.pin_outlined, size: 18),
                  ),
                  onChanged: (_) => setState(() => _error = null),
                  onSubmitted: (_) => _submit(s),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: MizanColors.rose,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _submit(s),
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: Text(s.signInBtn),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
