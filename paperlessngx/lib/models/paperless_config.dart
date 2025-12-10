class PaperlessConfig {
  final String serverUrl;
  final String username;
  final String password;
  final String? token;

  PaperlessConfig({
    required this.serverUrl,
    required this.username,
    required this.password,
    this.token,
  });

  Map<String, dynamic> toJson() {
    return {
      'serverUrl': serverUrl,
      'username': username,
      'password': password,
      'token': token,
    };
  }

  factory PaperlessConfig.fromJson(Map<String, dynamic> json) {
    return PaperlessConfig(
      serverUrl: json['serverUrl'] ?? '',
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      token: json['token'],
    );
  }

  PaperlessConfig copyWith({
    String? serverUrl,
    String? username,
    String? password,
    String? token,
  }) {
    return PaperlessConfig(
      serverUrl: serverUrl ?? this.serverUrl,
      username: username ?? this.username,
      password: password ?? this.password,
      token: token ?? this.token,
    );
  }
}
