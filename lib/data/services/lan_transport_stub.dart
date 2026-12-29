import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';
import 'lan_sync_service.dart';
import 'lan_transport.dart';

/// Web preview fallback: browsers cannot open raw `dart:io` TCP server sockets.
/// All offline queuing and local persistence work identically in standalone mode.
class _WebLanTransport implements LanTransport {
  @override
  bool get isHostingServer => false;

  @override
  int? get boundPort => null;

  @override
  Future<List<String>> startHostServer({
    required int port,
    required GroupState Function() stateProvider,
    required Future<void> Function(GroupState incoming) onIncomingState,
  }) async {
    return const ['LAN host server is available on Android/Desktop builds'];
  }

  @override
  Future<void> stopHostServer() async {}

  @override
  Future<bool> checkLanReachable(LanSyncConfig config, Duration timeout) async {
    if (config.offlineSimulated) return false;
    final raw = config.lanEndpoint.trim();
    if (raw.isEmpty) return true;
    return LanSyncService.parseAllowedLanUri(raw) != null;
  }

  @override
  Future<LanSyncResult> pushQueueToLan(
    GroupState group,
    LanSyncConfig config,
    Duration timeout,
  ) async {
    if (config.offlineSimulated) {
      return const LanSyncResult(ok: false, errorCode: 'offline_simulated');
    }
    final raw = config.lanEndpoint.trim();
    if (raw.isNotEmpty && LanSyncService.parseAllowedLanUri(raw) == null) {
      return const LanSyncResult(ok: false, errorCode: 'external_url_blocked');
    }
    return LanSyncResult(
      ok: true,
      syncedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<LanSyncResult> pullFromLan(String endpoint, Duration timeout) async {
    if (LanSyncService.parseAllowedLanUri(endpoint) == null) {
      return const LanSyncResult(ok: false, errorCode: 'external_url_blocked');
    }
    return const LanSyncResult(ok: false, errorCode: 'lan_unreachable');
  }
}

LanTransport createLanTransport() => _WebLanTransport();
