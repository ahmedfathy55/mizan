import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/enums.dart';
import '../../features/app_shell/view_models/mizan_view_model.dart';
import '../l10n/app_strings.dart';
import '../theme/mizan_theme.dart';

class ShareSyncSheet extends StatefulWidget {
  const ShareSyncSheet({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  static Future<void> show(BuildContext context, MizanViewModel viewModel) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ShareSyncSheet(viewModel: viewModel),
    );
  }

  @override
  State<ShareSyncSheet> createState() => _ShareSyncSheetState();
}

class _ShareSyncSheetState extends State<ShareSyncSheet> {
  final TextEditingController _pasteCtrl = TextEditingController();
  bool _showPasteBox = false;
  String? _statusMsg;
  bool _statusIsError = false;

  @override
  void dispose() {
    _pasteCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyShareMessage(AppStrings s) async {
    final vm = widget.viewModel;
    if (vm.group.members.isEmpty) {
      setState(() {
        _statusIsError = true;
        _statusMsg = s.shareEmptyGroupError;
      });
      return;
    }
    final msg = vm.exportShareMessage();
    await Clipboard.setData(ClipboardData(text: msg));
    if (!mounted) return;
    setState(() {
      _statusIsError = false;
      _statusMsg = s.shareCopiedGuideToast;
    });
  }

  Future<void> _pasteFromClipboardAndFill() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && text.trim().isNotEmpty && mounted) {
      setState(() {
        _pasteCtrl.text = text;
        _statusMsg = null;
      });
    }
  }

  void _importAndMerge(AppStrings s) {
    final raw = _pasteCtrl.text.trim();
    if (raw.isEmpty) {
      setState(() {
        _statusIsError = true;
        _statusMsg = s.sharePasteEmptyError;
      });
      return;
    }
    final ok = widget.viewModel.importBackupJson(raw);
    if (!ok) {
      setState(() {
        _statusIsError = true;
        _statusMsg = s.backupInvalid;
      });
      return;
    }
    final count = widget.viewModel.group.members.length;
    final name = widget.viewModel.group.localizedName(widget.viewModel.locale);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.shareMergedSuccessToast(name, count))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final s = AppStrings(vm.locale);
    final ar = vm.locale == AppLocale.ar;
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
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: MizanColors.emeraldSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: MizanColors.emerald.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Icon(
                      Icons.share_rounded,
                      color: MizanColors.emeraldLight,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.shareSheetTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          s.shareSheetSubtitle,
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
              const SizedBox(height: 14),

              // Clear 3-Step How-To Guide
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MizanColors.surfaceInset,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: MizanColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 17,
                          color: MizanColors.goldLight,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          s.shareHowItWorksTitle,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: MizanColors.goldLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _stepRow('1', s.shareStep1, MizanColors.emeraldLight),
                    const SizedBox(height: 8),
                    _stepRow('2', s.shareStep2, MizanColors.sky),
                    const SizedBox(height: 8),
                    _stepRow('3', s.shareStep3, MizanColors.goldLight),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Primary Action: Copy ready-to-send WhatsApp/Telegram message
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MizanColors.emerald,
                  foregroundColor: MizanColors.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => _copyShareMessage(s),
                icon: const Icon(Icons.copy_all_rounded, size: 19),
                label: Text(
                  s.shareCopyMsgBtn,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 10),

              // Secondary Action: Paste & Merge from friend
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: MizanColors.sky,
                  side: BorderSide(
                    color: MizanColors.sky.withValues(alpha: 0.55),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: () async {
                  setState(() {
                    _showPasteBox = true;
                    _statusMsg = null;
                  });
                  await _pasteFromClipboardAndFill();
                },
                icon: const Icon(Icons.download_done_rounded, size: 19),
                label: Text(
                  s.sharePasteBtn,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),

              if (_showPasteBox) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MizanColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: MizanColors.sky.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.sharePasteInputLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: MizanColors.textSecondary,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _pasteFromClipboardAndFill,
                            icon: const Icon(
                              Icons.content_paste_rounded,
                              size: 15,
                            ),
                            label: Text(ar ? 'لصق تلقائي' : 'Paste'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _pasteCtrl,
                        maxLines: 4,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'MIZAN1:eyJ...  /  {"groupName": ...}',
                          isDense: true,
                        ),
                        onChanged: (_) => setState(() => _statusMsg = null),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MizanColors.sky,
                          foregroundColor: MizanColors.onAccent,
                        ),
                        onPressed: () => _importAndMerge(s),
                        icon: const Icon(Icons.merge_type_rounded, size: 19),
                        label: Text(s.shareMergeNowBtn),
                      ),
                    ],
                  ),
                ),
              ],

              if (_statusMsg != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _statusIsError
                        ? MizanColors.roseSoft
                        : MizanColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          (_statusIsError
                                  ? MizanColors.rose
                                  : MizanColors.emerald)
                              .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _statusIsError
                            ? Icons.error_outline_rounded
                            : Icons.check_circle_rounded,
                        color: _statusIsError
                            ? MizanColors.rose
                            : MizanColors.emeraldLight,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusMsg!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _statusIsError
                                ? MizanColors.rose
                                : MizanColors.emeraldLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepRow(String num, String text, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            shape: BoxShape.circle,
            border: Border.all(color: color.withValues(alpha: 0.55)),
          ),
          child: Text(
            num,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              color: MizanColors.textPrimary,
              height: 1.38,
            ),
          ),
        ),
      ],
    );
  }
}
