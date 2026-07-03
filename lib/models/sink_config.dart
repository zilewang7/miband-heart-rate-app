/// Sink configurations. One subclass per output protocol.
///
/// All fields are mutable so edit pages can bind directly to a working copy;
/// use [SinkConfig.clone] to create that copy.
library;

int _idCounter = DateTime.now().millisecondsSinceEpoch;

String newConfigId() => (_idCounter++).toRadixString(36);

/// Why a config cannot start yet. The UI maps each issue to a localized
/// message; the model layer stays free of user-facing strings.
enum SinkConfigIssue { missingHost, missingMappings, invalidUrl, missingBroker }

sealed class SinkConfig {
  String id;
  String label;
  bool enabled;

  SinkConfig({required this.id, required this.label, this.enabled = true});

  String get kind;

  /// The issue preventing this config from starting, or null when ready.
  SinkConfigIssue? validationIssue() => null;

  Map<String, dynamic> toJson();

  Map<String, dynamic> _baseJson() => {
        'kind': kind,
        'id': id,
        'label': label,
        'enabled': enabled,
      };

  static SinkConfig fromJson(Map<String, dynamic> json) {
    return switch (json['kind'] as String) {
      'osc' => OscSinkConfig.fromJson(json),
      'http-server' => HttpServerSinkConfig.fromJson(json),
      'ws-server' => WsServerSinkConfig.fromJson(json),
      'http-push' => HttpPushSinkConfig.fromJson(json),
      'mqtt' => MqttSinkConfig.fromJson(json),
      final other => throw FormatException('Unknown sink kind: $other'),
    };
  }

  SinkConfig clone() => SinkConfig.fromJson(toJson());
}

/// How one OSC parameter derives its value from bpm.
enum OscValueFormat {
  /// Send bpm as int32.
  intRaw,

  /// Send bpm as float32.
  floatRaw,

  /// (bpm - min) / (max - min), clamped to 0..1.
  floatNormalized,

  /// bpm / 127.5 - 1, the -1..1 convention used by VRChat heart rate avatars.
  floatCentered,

  /// Send true when bpm > threshold.
  boolAbove,
}

class OscParamMapping {
  String address;
  OscValueFormat format;
  double min;
  double max;
  int threshold;

  OscParamMapping({
    required this.address,
    required this.format,
    this.min = 40,
    this.max = 200,
    this.threshold = 100,
  });

  Map<String, dynamic> toJson() => {
        'address': address,
        'format': format.name,
        'min': min,
        'max': max,
        'threshold': threshold,
      };

  factory OscParamMapping.fromJson(Map<String, dynamic> json) => OscParamMapping(
        address: json['address'] as String,
        format: OscValueFormat.values.byName(json['format'] as String),
        min: (json['min'] as num?)?.toDouble() ?? 40,
        max: (json['max'] as num?)?.toDouble() ?? 200,
        threshold: (json['threshold'] as num?)?.toInt() ?? 100,
      );
}

class OscSinkConfig extends SinkConfig {
  String host;
  int port;
  List<OscParamMapping> mappings;

  /// Minimum interval between sends; 0 sends every sample.
  int throttleMs;

  OscSinkConfig({
    required super.id,
    super.label = 'OSC',
    super.enabled,
    this.host = '',
    this.port = 9000,
    List<OscParamMapping>? mappings,
    this.throttleMs = 0,
  }) : mappings = mappings ?? [OscParamMapping(address: '/avatar/parameters/HR', format: OscValueFormat.intRaw)];

  @override
  String get kind => 'osc';

  @override
  SinkConfigIssue? validationIssue() {
    if (host.trim().isEmpty) return SinkConfigIssue.missingHost;
    if (mappings.isEmpty) return SinkConfigIssue.missingMappings;
    return null;
  }

  @override
  Map<String, dynamic> toJson() => {
        ..._baseJson(),
        'host': host,
        'port': port,
        'mappings': mappings.map((m) => m.toJson()).toList(),
        'throttleMs': throttleMs,
      };

  factory OscSinkConfig.fromJson(Map<String, dynamic> json) => OscSinkConfig(
        id: json['id'] as String,
        label: json['label'] as String? ?? 'OSC',
        enabled: json['enabled'] as bool? ?? true,
        host: json['host'] as String? ?? '',
        port: (json['port'] as num?)?.toInt() ?? 9000,
        mappings: [
          for (final m in (json['mappings'] as List? ?? [])) OscParamMapping.fromJson(m as Map<String, dynamic>),
        ],
        throttleMs: (json['throttleMs'] as num?)?.toInt() ?? 0,
      );
}

class HttpServerSinkConfig extends SinkConfig {
  int port;

  HttpServerSinkConfig({
    required super.id,
    super.label = 'HTTP Server',
    super.enabled,
    this.port = 3030,
  });

  @override
  String get kind => 'http-server';

  @override
  Map<String, dynamic> toJson() => {..._baseJson(), 'port': port};

  factory HttpServerSinkConfig.fromJson(Map<String, dynamic> json) => HttpServerSinkConfig(
        id: json['id'] as String,
        label: json['label'] as String? ?? 'HTTP Server',
        enabled: json['enabled'] as bool? ?? true,
        port: (json['port'] as num?)?.toInt() ?? 3030,
      );
}

class WsServerSinkConfig extends SinkConfig {
  int port;
  String payloadTemplate;

  WsServerSinkConfig({
    required super.id,
    super.label = 'WebSocket Server',
    super.enabled,
    this.port = 3031,
    this.payloadTemplate = '{"bpm":{{bpm}},"timestamp":{{ts}}}',
  });

  @override
  String get kind => 'ws-server';

  @override
  Map<String, dynamic> toJson() => {..._baseJson(), 'port': port, 'payloadTemplate': payloadTemplate};

  factory WsServerSinkConfig.fromJson(Map<String, dynamic> json) => WsServerSinkConfig(
        id: json['id'] as String,
        label: json['label'] as String? ?? 'WebSocket Server',
        enabled: json['enabled'] as bool? ?? true,
        port: (json['port'] as num?)?.toInt() ?? 3031,
        payloadTemplate: json['payloadTemplate'] as String? ?? '{"bpm":{{bpm}},"timestamp":{{ts}}}',
      );
}

class HttpPushSinkConfig extends SinkConfig {
  String url;
  String method;
  String contentType;
  String bodyTemplate;

  /// 0 pushes on every sample; otherwise pushes the latest sample every interval.
  int intervalMs;

  /// When pushing per sample, skip if bpm did not change.
  bool onChangeOnly;

  HttpPushSinkConfig({
    required super.id,
    super.label = 'HTTP Push',
    super.enabled,
    this.url = '',
    this.method = 'POST',
    this.contentType = 'application/json',
    this.bodyTemplate = '{"bpm":{{bpm}},"measured_at":"{{iso}}"}',
    this.intervalMs = 0,
    this.onChangeOnly = false,
  });

  @override
  String get kind => 'http-push';

  @override
  SinkConfigIssue? validationIssue() {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return SinkConfigIssue.invalidUrl;
    return null;
  }

  @override
  Map<String, dynamic> toJson() => {
        ..._baseJson(),
        'url': url,
        'method': method,
        'contentType': contentType,
        'bodyTemplate': bodyTemplate,
        'intervalMs': intervalMs,
        'onChangeOnly': onChangeOnly,
      };

  factory HttpPushSinkConfig.fromJson(Map<String, dynamic> json) => HttpPushSinkConfig(
        id: json['id'] as String,
        label: json['label'] as String? ?? 'HTTP Push',
        enabled: json['enabled'] as bool? ?? true,
        url: json['url'] as String? ?? '',
        method: json['method'] as String? ?? 'POST',
        contentType: json['contentType'] as String? ?? 'application/json',
        bodyTemplate: json['bodyTemplate'] as String? ?? '{"bpm":{{bpm}},"measured_at":"{{iso}}"}',
        intervalMs: (json['intervalMs'] as num?)?.toInt() ?? 0,
        onChangeOnly: json['onChangeOnly'] as bool? ?? false,
      );
}

class MqttSinkConfig extends SinkConfig {
  String host;
  int port;
  String clientId;
  String username;
  String password;
  String topic;
  int qos;
  String payloadTemplate;

  MqttSinkConfig({
    required super.id,
    super.label = 'MQTT',
    super.enabled,
    this.host = '',
    this.port = 1883,
    this.clientId = 'miband-hr',
    this.username = '',
    this.password = '',
    this.topic = 'heartrate/bpm',
    this.qos = 0,
    this.payloadTemplate = '{{bpm}}',
  });

  @override
  String get kind => 'mqtt';

  @override
  SinkConfigIssue? validationIssue() {
    if (host.trim().isEmpty) return SinkConfigIssue.missingBroker;
    return null;
  }

  @override
  Map<String, dynamic> toJson() => {
        ..._baseJson(),
        'host': host,
        'port': port,
        'clientId': clientId,
        'username': username,
        'password': password,
        'topic': topic,
        'qos': qos,
        'payloadTemplate': payloadTemplate,
      };

  factory MqttSinkConfig.fromJson(Map<String, dynamic> json) => MqttSinkConfig(
        id: json['id'] as String,
        label: json['label'] as String? ?? 'MQTT',
        enabled: json['enabled'] as bool? ?? true,
        host: json['host'] as String? ?? '',
        port: (json['port'] as num?)?.toInt() ?? 1883,
        clientId: json['clientId'] as String? ?? 'miband-hr',
        username: json['username'] as String? ?? '',
        password: json['password'] as String? ?? '',
        topic: json['topic'] as String? ?? 'heartrate/bpm',
        qos: (json['qos'] as num?)?.toInt() ?? 0,
        payloadTemplate: json['payloadTemplate'] as String? ?? '{{bpm}}',
      );
}
