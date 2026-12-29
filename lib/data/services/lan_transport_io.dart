import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../domain/models/group_state.dart';
import '../../domain/models/lan_sync_config.dart';
import 'lan_sync_service.dart';
import 'lan_transport.dart';

class _IoLanTransport implements LanTransport {
  HttpServer? _hostServer;
  int? _boundPort;
  GroupState Function()? _stateProvider;
  Future<void> Function(GroupState incoming)? _onIncomingState;

  @override
  bool get isHostingServer => _hostServer != null;

  @override
  int? get boundPort => _boundPort;

  @override
  Future<List<String>> startHostServer({
    required int port,
    required GroupState Function() stateProvider,
    required Future<void> Function(GroupState incoming) onIncomingState,
  }) async {
    await stopHostServer();
    _stateProvider = stateProvider;
    _onIncomingState = onIncomingState;

    final server = await HttpServer.bind(
      InternetAddress.anyIPv4,
      port,
      shared: true,
    );
    _hostServer = server;
    _boundPort = server.port;

    unawaited(_serveRequests(server));
    return _getLocalLanAddresses(server.port);
  }

  @override
  Future<void> stopHostServer() async {
    final server = _hostServer;
    _hostServer = null;
    _boundPort = null;
    if (server != null) {
      await server.close(force: true);
    }
  }

  Future<List<String>> _getLocalLanAddresses(int port) async {
    final urls = <String>[];
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final uri = Uri.parse('http://${addr.address}:$port/sync');
          if (LanSyncService.isPrivateLanUri(uri)) {
            urls.add(uri.toString());
          }
        }
      }
    } catch (_) {
      // Fallback to loopback when network interface enumeration is unavailable.
    }
    if (urls.isEmpty) {
      urls.add('http://127.0.0.1:$port/sync');
    }
    return urls;
  }

  Future<void> _serveRequests(HttpServer server) async {
    await for (final request in server) {
      try {
        request.response.headers.contentType = ContentType.json;
        if (request.method == 'GET' && request.uri.path == '/health') {
          request.response
            ..statusCode = HttpStatus.ok
            ..write(jsonEncode({'ok': true, 'app': 'mizan-lan'}));
        } else if (request.method == 'GET' && request.uri.path == '/sync') {
          final state = _stateProvider?.call();
          request.response
            ..statusCode = HttpStatus.ok
            ..write(jsonEncode({'ok': true, 'group': state?.toJson()}));
        } else if (request.method == 'POST' && request.uri.path == '/sync') {
          final body = await utf8.decoder.bind(request).join();
          final decoded = jsonDecode(body);
          if (decoded is Map<String, dynamic> &&
              decoded['group'] is Map<String, dynamic>) {
            final incoming = GroupState.fromJson(
              decoded['group'] as Map<String, dynamic>,
            );
            await _onIncomingState?.call(incoming);
            final unifiedState = _stateProvider?.call();
            request.response
              ..statusCode = HttpStatus.ok
              ..write(
                jsonEncode({
                  'ok': true,
                  'syncedAt': DateTime.now().millisecondsSinceEpoch,
                  if (unifiedState != null) 'group': unifiedState.toJson(),
                }),
              );
          } else {
            request.response
              ..statusCode = HttpStatus.badRequest
              ..write(jsonEncode({'ok': false, 'error': 'invalid_payload'}));
          }
        } else {
          request.response
            ..statusCode = HttpStatus.notFound
            ..write(jsonEncode({'ok': false, 'error': 'not_found'}));
        }
      } catch (_) {
        request.response
          ..statusCode = HttpStatus.internalServerError
          ..write(jsonEncode({'ok': false, 'error': 'server_error'}));
      } finally {
        await request.response.close();
      }
    }
  }

  @override
  Future<bool> checkLanReachable(LanSyncConfig config, Duration timeout) async {
    if (config.offlineSimulated) return false;
    final raw = config.lanEndpoint.trim();
    if (raw.isEmpty) return true;

    final uri = LanSyncService.parseAllowedLanUri(raw);
    if (uri == null) return false;

    final healthUri = uri.replace(path: '/health');
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.getUrl(healthUri).timeout(timeout);
      final res = await req.close().timeout(timeout);
      await res.drain<void>();
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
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
    if (raw.isEmpty) {
      return LanSyncResult(
        ok: true,
        syncedAt: DateTime.now().millisecondsSinceEpoch,
      );
    }

    final uri = LanSyncService.parseAllowedLanUri(raw);
    if (uri == null) {
      return const LanSyncResult(ok: false, errorCode: 'external_url_blocked');
    }

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      request.headers.contentType = ContentType.json;
      final payload = jsonEncode({
        'source': 'mizan-flutter-client',
        'pushedAt': DateTime.now().millisecondsSinceEpoch,
        'ops': config.pendingOps.map((e) => e.toJson()).toList(),
        'group': group.toJson(),
      });
      request.add(utf8.encode(payload));

      final response = await request.close().timeout(timeout);
      final body = await utf8.decoder.bind(response).join().timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const LanSyncResult(ok: false, errorCode: 'http_error');
      }

      GroupState? merged;
      if (body.isNotEmpty) {
        try {
          final decoded = jsonDecode(body);
          if (decoded is Map<String, dynamic> &&
              decoded['group'] is Map<String, dynamic>) {
            merged = GroupState.fromJson(
              decoded['group'] as Map<String, dynamic>,
            );
          }
        } catch (_) {
          // Optional response body.
        }
      }

      return LanSyncResult(
        ok: true,
        syncedAt: DateTime.now().millisecondsSinceEpoch,
        mergedState: merged,
      );
    } catch (_) {
      return const LanSyncResult(ok: false, errorCode: 'lan_unreachable');
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<LanSyncResult> pullFromLan(String endpoint, Duration timeout) async {
    final uri = LanSyncService.parseAllowedLanUri(endpoint);
    if (uri == null) {
      return const LanSyncResult(ok: false, errorCode: 'external_url_blocked');
    }

    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(uri).timeout(timeout);
      final response = await request.close().timeout(timeout);
      final body = await utf8.decoder.bind(response).join().timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const LanSyncResult(ok: false, errorCode: 'http_error');
      }
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> &&
          decoded['group'] is Map<String, dynamic>) {
        return LanSyncResult(
          ok: true,
          syncedAt: DateTime.now().millisecondsSinceEpoch,
          mergedState: GroupState.fromJson(
            decoded['group'] as Map<String, dynamic>,
          ),
        );
      }
      return const LanSyncResult(ok: false, errorCode: 'invalid_payload');
    } catch (_) {
      return const LanSyncResult(ok: false, errorCode: 'lan_unreachable');
    } finally {
      client.close(force: true);
    }
  }
}

LanTransport createLanTransport() => _IoLanTransport();
