// vmess.dart
import 'dart:convert';
import 'package:flutter_v2ray/url/url.dart';

class VmessURL extends V2RayURL {
  late final Map<String, dynamic> rawConfig;

  VmessURL({required super.url}) {
    if (!url.startsWith('vmess://')) {
      throw ArgumentError('Invalid VMess URL');
    }

    // Remove vmess:// prefix
    String raw = url.substring(8);

    // Fix base64 padding
    raw = raw.padRight(raw.length + (4 - raw.length % 4) % 4, '=');

    try {
      rawConfig = jsonDecode(utf8.decode(base64Decode(raw)));
    } catch (e) {
      throw ArgumentError('Invalid VMess base64 config');
    }

    /*
      Standard VMess fields:
      add   -> server address
      port  -> server port
      id    -> UUID
      net   -> tcp / ws / grpc
      path  -> ws path OR grpc serviceName
      host  -> ws host / tls sni
      tls   -> "tls" or ""
      alpn  -> "h2,http/1.1"
      fp    -> fingerprint
      scy   -> auto / aes-128-gcm / chacha20-poly1305
    */

    final String transport = rawConfig['net'] ?? 'tcp';
    final String host = rawConfig['host'] ?? rawConfig['sni'] ?? "";
    final String path = rawConfig['path'] ?? "";

    // ---------------- Transport ----------------
    final String? sni = populateTransportSettings(
      transport: transport,
      host: host,
      path: transport == 'ws' ? path : null,
      serviceName: transport == 'grpc' ? path : null,
    );

    // ---------------- TLS ----------------
    populateTlsSettings(
      streamSecurity: rawConfig['tls'],
      allowInsecure: allowInsecure,
      sni: sni,
      fingerprint: rawConfig['fp'],
      alpns: rawConfig['alpn'],
      publicKey: null,
      shortId: null,
      spiderX: null,
    );
  }

  // ---------------- BASIC INFO ----------------

  @override
  String get remark => rawConfig['ps'] ?? '';

  @override
  String get address => rawConfig['add'] ?? '';

  @override
  int get port => int.tryParse(rawConfig['port'].toString()) ?? 443;

  @override
  String get network => rawConfig['net'] ?? 'tcp';

  @override
  String get security =>
      (rawConfig['scy'] != null && rawConfig['scy'].toString().isNotEmpty)
          ? rawConfig['scy']
          : "auto";

  // ---------------- OUTBOUND ----------------

  @override
  Map<String, dynamic> get outbound1 => {
        "tag": "proxy",
        "protocol": "vmess",
        "settings": {
          "vnext": [
            {
              "address": address,
              "port": port,
              "users": [
                {
                  "id": rawConfig['id'],
                  "alterId": 0,
                  "security": security,
                  "level": level,
                  "encryption": "",
                  "flow": ""
                }
              ]
            }
          ]
        },
        "streamSettings": streamSetting,
        "mux": {
          "enabled": false,
          "concurrency": 8
        }
      };
}
