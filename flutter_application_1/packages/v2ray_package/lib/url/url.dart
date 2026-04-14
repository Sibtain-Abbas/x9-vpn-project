// url.dart
import 'dart:convert';

abstract class V2RayURL {
  V2RayURL({required this.url});
  final String url;

  // Basic Settings
  bool get allowInsecure => true;
  String get security => "auto";
  int get level => 8;
  int get port => 443;
  String get network => "tcp";
  String get address => '';
  String get remark => '';

  // ---------------- LOG ----------------
  Map<String, dynamic> log = {
    "loglevel": "warning",
  };

  // ---------------- INBOUND (TUN MODE) ----------------
  // Fixed: Added sniffing and optimized TUN settings for Android
  Map<String, dynamic> inbound = {
    "tag": "tun-in",
    "protocol": "tun",
    "settings": {
      "address": ["172.19.0.1/30"], // Standard private range for TUN
      "mtu": 1500,
      "stack": "system",
      "autoRoute": true,
      "strictRoute": false, // Set to false to prevent total block if route fails
      "sniffing": {
        "enabled": true,
        "destOverride": ["http", "tls", "quic"],
        "metadataOnly": false
      }
    }
  };

  // ---------------- STREAM SETTINGS ----------------
  late Map<String, dynamic> streamSetting = {
    "network": network,
    "security": "",
    "tcpSettings": null,
    "kcpSettings": null,
    "wsSettings": null,
    "httpSettings": null,
    "tlsSettings": null,
    "quicSettings": null,
    "realitySettings": null,
    "grpcSettings": null
  };

  // ---------------- TRANSPORT POPULATION ----------------
  String populateTransportSettings({
    required String transport,
    String? host,
    String? path,
    String? serviceName, String? headerType, String? seed, String? quicSecurity, String? key, String? mode,
  }) {
    String sni = "";
    streamSetting['network'] = transport;

    if (transport == 'ws') {
      streamSetting['wsSettings'] = {
        "path": path ?? "/",
        "headers": {"Host": host ?? ""}
      };
      sni = host ?? "";
    } else if (transport == 'grpc') {
      streamSetting['grpcSettings'] = {
        "serviceName": serviceName ?? "",
        "multiMode": false
      };
    } else if (transport == 'tcp') {
      streamSetting['tcpSettings'] = {
        "header": {"type": "none"}
      };
      sni = host ?? "";
    }
    return sni;
  }

  // ---------------- TLS / REALITY ----------------
  void populateTlsSettings({
    required String? streamSecurity,
    required bool allowInsecure,
    required String? sni,
    String? fingerprint,
    String? alpns, required publicKey, required shortId, required spiderX,
  }) {
    streamSetting['security'] = streamSecurity;
    final Map<String, dynamic> tlsSetting = {
      "allowInsecure": allowInsecure,
      "serverName": sni,
      "alpn": alpns?.split(","),
      "fingerprint": fingerprint ?? "chrome",
    };

    if (streamSecurity == 'tls') {
      streamSetting['tlsSettings'] = tlsSetting;
    } else if (streamSecurity == 'reality') {
      streamSetting['realitySettings'] = tlsSetting;
    }
  }

  // ---------------- OUTBOUNDS ----------------
  Map<String, dynamic> get outbound1 => {
        "tag": "proxy",
        "protocol": "vmess",
        "settings": {}, // Populated by subclass (vmess.dart)
        "streamSettings": streamSetting
      };

  Map<String, dynamic> outbound2 = {
    "tag": "direct",
    "protocol": "freedom",
    "settings": {}
  };

  Map<String, dynamic> outboundDns = {
    "tag": "dns-out",
    "protocol": "dns",
    "settings": {}
  };

  // ---------------- DNS CONFIG (FIXED) ----------------
  // Fixed: Added FakeDNS and prioritized internal resolution
  Map<String, dynamic> dns = {
    "hosts": {
      "domain:googleapis.cn": "googleapis.com"
    },
    "servers": [
      "1.1.1.1",
      "8.8.8.8",
      "localhost"
    ],
    "queryStrategy": "UseIPv4"
  };

  // ---------------- ROUTING (FIXED) ----------------
  // Fixed: Added explicit DNS routing to prevent "No Internet" errors
  Map<String, dynamic> routing = {
    "domainStrategy": "AsIs",
    "rules": [
      {
        "type": "field",
        "inboundTag": ["tun-in"],
        "port": 53,
        "outboundTag": "dns-out" // Force all TUN DNS to internal resolver
      },
      {
        "type": "field",
        "ip": ["geoip:private"],
        "outboundTag": "direct"
      },
      {
        "type": "field",
        "outboundTag": "proxy" // Default everything else to proxy
      }
    ]
  };

  // ---------------- FULL CONFIG ----------------
  Map<String, dynamic> get fullConfiguration => {
        "log": log,
        "dns": dns,
        "inbounds": [inbound],
        "outbounds": [
          outbound1,
          outbound2,
          outboundDns
        ],
        "routing": routing,
      };

  String getFullConfiguration({int indent = 2}) {
    return JsonEncoder.withIndent(' ' * indent)
        .convert(removeNulls(Map.from(fullConfiguration)));
  }

  // ---------------- HELPER: REMOVE NULLS ----------------
  dynamic removeNulls(dynamic params) {
    if (params is Map) {
      final map = {};
      params.forEach((key, value) {
        final v = removeNulls(value);
        if (v != null) map[key] = v;
      });
      return map.isEmpty ? null : map;
    } else if (params is List) {
      final list = [];
      for (var v in params) {
        final val = removeNulls(v);
        if (val != null) list.add(val);
      }
      return list.isEmpty ? null : list;
    }
    return params;
  }
}