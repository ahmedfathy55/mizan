import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';
import 'lan_transport.dart';
import 'lan_transport_stub.dart'
    if (dart.library.io) 'lan_transport_io.dart'
    as transport_impl;

class LanSyncResult {
  const LanSyncResult({
    required this.ok,
    this.syncedAt,
    this.errorCode,
    this.mergedState,
  });

  final bool ok;
  final int? syncedAt;
  final String? errorCode;
  final GroupState? mergedState;
}

/// Strictly local-LAN-only HTTP sync server + client stub.
///
/// Security & Privacy contract:
/// - Rejects every non-private / external internet URL via [isPrivateLanUri].
/// - Never contacts any public domain, cloud backend, or third-party API.
/// - Uses `dart:io` [HttpServer]/[HttpClient] on Android/Desktop and a clean
///   offline-first stub on Flutter Web.
class LanSyncService {
  LanSyncService({
    this.timeout = const Duration(seconds: 3),
    LanTransport? transport,
  }) : _transport = transport ?? transport_impl.createLanTransport();

  final Duration timeout;
  final LanTransport _transport;

  bool get isHostingServer => _transport.isHostingServer;
  int? get boundPort => _transport.boundPort;

  /// Enforces the strict LAN-only rule: only loopback, RFC1918 private IPv4
  /// ranges (`10.x.x.x`, `172.16-31.x.x`, `192.168.x.x`), link-local
  /// `169.254.x.x`, or `.local` mDNS hostnames over HTTP are allowed.
  static bool isPrivateLanUri(Uri uri) {
    if (uri.scheme != 'http') return false;
    final host = uri.host.trim().toLowerCase();
    if (host.isEmpty) return false;
    if (host == 'localhost' || host == '::1' || host.endsWith('.local')) {
      return true;
    }

    final parts = host.split('.');
    if (parts.length != 4) return false;
    final octets = parts.map(int.tryParse).toList();
    if (octets.any((o) => o == null || o < 0 || o > 255)) return false;

    final a = octets[0]!;
    final b = octets[1]!;

    if (a == 127) return true; // Loopback 127.0.0.0/8
    if (a == 10) return true; // Private 10.0.0.0/8
    if (a == 192 && b == 168) return true; // Private 192.168.0.0/16
    if (a == 172 && b >= 16 && b <= 31) return true; // Private 172.16.0.0/12
    if (a == 169 && b == 254) return true; // Link-local 169.254.0.0/16

    return false;
  }

  /// Normalizes short LAN inputs like `192.168.1.10` or `192.168.1.10:8787`
  /// into `http://192.168.1.10:8787/sync`, then strictly validates that it
  /// points ONLY to a private LAN host (rejecting every external internet URL).
  static Uri? parseAllowedLanUri(String rawEndpoint, {int defaultPort = 8787}) {
    var trimmed = rawEndpoint.trim();
    if (trimmed.isEmpty) return null;

    if (!trimmed.contains('://')) {
      trimmed = 'http://$trimmed';
    }
    var uri = Uri.tryParse(trimmed);
    if (uri == null || !isPrivateLanUri(uri)) return null;

    if (!uri.hasPort) {
      uri = uri.replace(port: defaultPort);
    }
    if (uri.path.isEmpty || uri.path == '/') {
      uri = uri.replace(path: '/sync');
    }
    return uri;
  }

  Future<List<String>> startHostServer({
    required int port,
    required GroupState Function() stateProvider,
    required Future<void> Function(GroupState incoming) onIncomingState,
  }) => _transport.startHostServer(
    port: port,
    stateProvider: stateProvider,
    onIncomingState: onIncomingState,
  );

  Future<void> stopHostServer() => _transport.stopHostServer();

  Future<bool> checkLanReachable(LanSyncConfig config) =>
      _transport.checkLanReachable(config, timeout);

  Future<LanSyncResult> pushQueueToLan(
    GroupState group,
    LanSyncConfig config,
  ) => _transport.pushQueueToLan(group, config, timeout);

  Future<LanSyncResult> pullFromLan(String endpoint) =>
      _transport.pullFromLan(endpoint, timeout);
}
