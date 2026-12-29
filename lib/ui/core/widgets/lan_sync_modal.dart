import 'package:flutter/material.dart';

import '../../features/app_shell/view_models/mizan_view_model.dart';
import '../l10n/app_strings.dart';
import '../theme/mizan_theme.dart';
import 'share_sync_sheet.dart';

class LanSyncModal extends StatefulWidget {
  const LanSyncModal({super.key, required this.viewModel});

  final MizanViewModel viewModel;

  static Future<void> show(BuildContext context, MizanViewModel viewModel) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LanSyncModal(viewModel: viewModel),
    );
  }

  @override
  State<LanSyncModal> createState() => _LanSyncModalState();
}

class _LanSyncModalState extends State<LanSyncModal> {
  late final TextEditingController _endpointCtrl;
  String? _endpointError;

  @override
  void initState() {
    super.initState();
    _endpointCtrl = TextEditingController(
      text: widget.viewModel.syncConfig.lanEndpoint,
    );
  }

  @override
  void dispose() {
    _endpointCtrl.dispose();
    super.dispose();
  }

  String _formatTime(int? epochMs, AppStrings s) {
    if (epochMs == null) return s.lanNeverSynced;
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final s = AppStrings(vm.locale);
        final cfg = vm.syncConfig;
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
                      Icon(
                        vm.lanOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                        color: vm.lanOnline
                            ? MizanColors.emeraldLight
                            : MizanColors.goldLight,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.lanSheetTitle,
                          style: const TextStyle(
                            fontSize: 18,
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
                    s.lanSheetSubtitle,
                    style: TextStyle(
                      color: MizanColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MizanColors.sky,
                      side: BorderSide(
                        color: MizanColors.sky.withValues(alpha: 0.55),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      ShareSyncSheet.show(context, vm);
                    },
                    icon: const Icon(Icons.share_rounded, size: 17),
                    label: Text(
                      s.shareRemoteShortcutBtn,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          s.lanPendingLabel,
                          '${cfg.pendingOps.length}',
                          cfg.pendingOps.isEmpty
                              ? MizanColors.emeraldLight
                              : MizanColors.goldLight,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statBox(
                          s.lanLastSyncedLabel,
                          _formatTime(cfg.lastSyncedAt, s),
                          MizanColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.lanEndpointLabel,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: MizanColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _endpointCtrl,
                          textDirection: TextDirection.ltr,
                          decoration: InputDecoration(
                            hintText: '192.168.1.10',
                            errorText: _endpointError,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final ok = await vm.setLanEndpoint(_endpointCtrl.text);
                          if (!mounted) return;
                          setState(() {
                            _endpointError = ok ? null : s.lanExternalBlockedToast;
                          });
                        },
                        child: Text(s.saveBtn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.lanEndpointHint,
                    style: TextStyle(
                      fontSize: 11,
                      color: MizanColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Embedded LAN Host Server controls
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: MizanColors.surfaceInset,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: MizanColors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          s.lanHostServerTitle,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await vm.toggleLanHostServer();
                          },
                          icon: Icon(
                            vm.isHostingLanServer
                                ? Icons.stop_circle_outlined
                                : Icons.router_rounded,
                            color: vm.isHostingLanServer
                                ? MizanColors.rose
                                : MizanColors.emeraldLight,
                          ),
                          label: Text(
                            vm.isHostingLanServer
                                ? s.lanHostStopBtn
                                : s.lanHostStartBtn,
                          ),
                        ),
                        if (vm.hostedLanUrls.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          for (final url in vm.hostedLanUrls)
                            SelectableText(
                              url,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: MizanColors.emeraldLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: vm.isSyncing || !vm.lanOnline
                              ? null
                              : () async {
                                  final messenger = ScaffoldMessenger.of(context);
                                  final res = await vm.flushSyncQueue();
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        res.ok
                                            ? s.lanSyncedToast
                                            : (res.errorCode == 'external_url_blocked'
                                                  ? s.lanExternalBlockedToast
                                                  : s.lanQueuedToast),
                                      ),
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: Text(vm.isSyncing ? s.lanSyncing : s.lanSyncNowBtn),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await vm.toggleSimulateOffline();
                          },
                          icon: Icon(
                            cfg.offlineSimulated
                                ? Icons.wifi_rounded
                                : Icons.wifi_off_rounded,
                            size: 18,
                          ),
                          label: Text(
                            cfg.offlineSimulated
                                ? s.lanReconnectBtn
                                : s.lanSimulateOfflineBtn,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (cfg.pendingOps.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        s.lanEmptyQueue,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: MizanColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    )
                  else
                    Material(
                      color: MizanColors.surfaceInset,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: MizanColors.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 170),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: cfg.pendingOps.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final op = cfg.pendingOps[idx];
                            return ListTile(
                              dense: true,
                              leading: Icon(
                                Icons.schedule_rounded,
                                size: 16,
                                color: MizanColors.goldLight,
                              ),
                              title: Text(
                                op.localizedSummary(vm.locale),
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statBox(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MizanColors.surfaceInset,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MizanColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: MizanColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor,
              fontFeatures: MizanTheme.tabularNumbers,
            ),
          ),
        ],
      ),
    );
  }
}
