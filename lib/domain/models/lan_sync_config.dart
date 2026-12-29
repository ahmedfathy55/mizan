import 'enums.dart';

class PendingSyncOp {
  const PendingSyncOp({
    required this.id,
    required this.kind,
    required this.summary,
    required this.summaryAr,
    required this.createdAt,
  });

  final String id;
  final SyncOpKind kind;
  final String summary;
  final String summaryAr;
  final int createdAt;

  String localizedSummary(AppLocale locale) =>
      locale == AppLocale.ar ? summaryAr : summary;

  factory PendingSyncOp.fromJson(Map<String, dynamic> json) {
    return PendingSyncOp(
      id: json['id'] as String? ?? '',
      kind: SyncOpKind.fromJson(json['kind'] as String?),
      summary: json['summary'] as String? ?? '',
      summaryAr: json['summaryAr'] as String? ?? '',
      createdAt: (json['createdAt'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kind': kind.jsonValue,
      'summary': summary,
      'summaryAr': summaryAr,
      'createdAt': createdAt,
    };
  }
}

class LanSyncConfig {
  const LanSyncConfig({
    this.pendingOps = const [],
    this.lastSyncedAt,
    this.lanEndpoint = '',
    this.offlineSimulated = false,
    this.hostServerPort = 8787,
  });

  final List<PendingSyncOp> pendingOps;
  final int? lastSyncedAt;
  final String lanEndpoint;
  final bool offlineSimulated;
  final int hostServerPort;

  LanSyncConfig copyWith({
    List<PendingSyncOp>? pendingOps,
    int? lastSyncedAt,
    bool clearLastSyncedAt = false,
    String? lanEndpoint,
    bool? offlineSimulated,
    int? hostServerPort,
  }) {
    return LanSyncConfig(
      pendingOps: pendingOps ?? this.pendingOps,
      lastSyncedAt:
          clearLastSyncedAt ? null : (lastSyncedAt ?? this.lastSyncedAt),
      lanEndpoint: lanEndpoint ?? this.lanEndpoint,
      offlineSimulated: offlineSimulated ?? this.offlineSimulated,
      hostServerPort: hostServerPort ?? this.hostServerPort,
    );
  }

  factory LanSyncConfig.fromJson(Map<String, dynamic> json) {
    final ops = (json['pendingOps'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(PendingSyncOp.fromJson)
        .toList();

    return LanSyncConfig(
      pendingOps: ops,
      lastSyncedAt: (json['lastSyncedAt'] as num?)?.toInt(),
      lanEndpoint: json['lanEndpoint'] as String? ?? '',
      offlineSimulated: json['offlineSimulated'] as bool? ?? false,
      hostServerPort: (json['hostServerPort'] as num?)?.toInt() ?? 8787,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pendingOps': pendingOps.map((e) => e.toJson()).toList(),
      'lastSyncedAt': lastSyncedAt,
      'lanEndpoint': lanEndpoint,
      'offlineSimulated': offlineSimulated,
      'hostServerPort': hostServerPort,
    };
  }
}
