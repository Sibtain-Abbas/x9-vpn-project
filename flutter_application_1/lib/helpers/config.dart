class Config {
  // App Info
  static const String appName = "X9";
  static const String appPackageName = "com.example.vpn_app";

  // Backend (Laravel) – HTTP because no SSL is installed
  static const String hostUrl = "http://138.124.55.166:8080";

  // API Base URL (no trailing slash)
  static const String apiUrl = "$hostUrl/api";

  // Static Pages
  static const String privacyPolicy = "$hostUrl/privacy-policy";
  static const String termsCondition = "$hostUrl/terms-and-condition";

  // API Endpoints
  static String get allServers => "$apiUrl/server/all";
  static String get freeServers => "$apiUrl/server/free";
  static String get proServers => "$apiUrl/server/pro";
  static String serverDetails(int id) => "$apiUrl/server/details/$id";

  // Other API endpoints (if needed)
  static String get login => "$apiUrl/login";
  static String get register => "$apiUrl/register";
  static String get banners => "$apiUrl/get-banner";
  static String get faq => "$apiUrl/get-faq";
  static String get settings => "$apiUrl/setting-data";
}
