import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';
import 'lan_sync_service.dart';

abstract interface class LanTransport {
  bool get isHostingServer;
  int? get boundPort;

  Future<List<String>> startHostServer({
    required int port,
    required GroupState Function() stateProvider,
    required Future<void> Function(GroupState incoming) onIncomingState,
  });

  Future<void> stopHostServer();

  Future<bool> checkLanReachable(LanSyncConfig config, Duration timeout);

  Future<LanSyncResult> pushQueueToLan(
    GroupState group,
    LanSyncConfig config,
    Duration timeout,
  );

  Future<LanSyncResult> pullFromLan(String endpoint, Duration timeout);
}
