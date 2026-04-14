class Vpn {
  final String id;
  final String ip;
  final String protocol;
  final String countryLong;
  final String countryShort;
  final bool? status;
  final bool? provideTo;
  final String? serverAddress;
  final String city;
  final String username;
  final String password;
  final String remoteId;
  final String localId;
  final String? secretKey; // Optional field for remark
  final int ping; // Add ping field

  Vpn({
    required this.id,
    required this.ip,
    required this.protocol,
    required this.countryLong,
    required this.countryShort,
    required this.status,
    required this.provideTo,
    required this.city,
    required this.serverAddress,
    this.username = '', // Default empty string
    this.password = '', // Default empty string
    this.remoteId = '', // Default empty string
    this.localId = '', // Default empty string
    this.secretKey, // Optional field for remark
    this.ping = -1, // Default -1 (unknown)
  });

  factory Vpn.fromJson(Map<String, dynamic> json) {
    return Vpn(
      id: json['id'].toString(),
      ip: json['server_ip'].toString(),
      protocol: json['server_type'] ?? '',
      countryLong: json['country_names'] ?? '',
      countryShort: json['country_code'] ?? '',
      status: json['status'] == 1 ? true : false,
      provideTo: json['provide_to'] == "Pro User" ? true : false,
      city: json['city'] ?? '',
      ping: json['ping'] ?? -1, // Default to -1 if not provided
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      remoteId: json['remote_id'] ?? '',
      localId: json['local_id'] ?? '',
      serverAddress: json['server_address'] ?? '',
      secretKey: json['secret_key'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'server_ip': ip,
      'server_type': protocol,
      'country_names': countryLong,
      'country_code': countryShort,
      'status': status,
      'provide_to': provideTo,
      'city': city,
      'server_address': serverAddress,
      'username': username,
      'password': password,
      'remote_id': remoteId,
      'local_id': localId,
      'secret_key': secretKey,
      'ping': ping, // Add ping to JSON
    };
  }

  // Create a copy with updated ping
  Vpn copyWith({int? ping}) {
    return Vpn(
      id: id,
      ip: ip,
      protocol: protocol,
      countryLong: countryLong,
      countryShort: countryShort,
      status: status,
      provideTo: provideTo,
      city: city,
      serverAddress: serverAddress,
      username: username,
      password: password,
      remoteId: remoteId,
      localId: localId,
      secretKey: secretKey,
      ping: ping ?? this.ping,
    );
  }
}
