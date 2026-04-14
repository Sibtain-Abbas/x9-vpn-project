import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../helpers/config.dart';
import '../helpers/pref.dart';

class AppTranslations extends Translations {
  static final Map<String, Map<String, String>> _translations = {
    "en": {
      "refer_code": "Refer Code",
      "select_location": "Select Location",
      "fastest_server": "Fastest Server",
      "ip": "IP",
      "connecting_time": "Connecting Time",
      "setting": "Setting",
      "speed_test": "Speed Test",
      "notification": "Notification",
      "language": "Language",
      "protected_apps": "Add All Apps",
      "faqs": "FAQ & Help",
      "loading": "Loading...",
      "faq_not_found": "FAQ not found",
      "feed_back": "Feedback",
      "send_feedback": "Send Feedback",
      "feed_back_des": "Tell us what you love or what we can improve.",
      "feed_back_details": "Feedback Details",
      "feed_back_title": "Feedback Title",
      "feed_back_description": "Description",
      "enter_your_feedback": "Enter your feedback",
      "write_your_feedback": "Write your Message",
      "please_enter_your_feedback": "Please enter your feedback",
      "please_enter_title": "Please enter title",
      "submit": "Submit",
      "split_tunnel": "Split Tunnel",
      "connection_report": "Connection Report",
      "terms_&_policy": "Terms & Policy",
      "privacy_policy": "Privacy Policy",
      "share": "Share",
      "subscriptions": "Subscriptions",
      "my_account": "My Account",
      "contact_support": "Contact Support",
      "upgrade_to_premium": "Upgrade to Premium",
      "download": "Download",
      "upload": "Upload",
      "locations": "Locations",
      "free": "Free",
      "premium": "Premium",
      "loading_vpns": "Loading VPNs... 😌",
      "loading_apps": "Loading Installed Apps... 😌",
      "vpn_not_found": "VPNs Not Found! 😔",
      "selecting_server": "Selecting Server...",
      "progress": "Progress",
      "time": "Time",
      "save": "Save",
      "no_ads": "No Ads",
      "enjoy_ads": "Enjoy surfing without annoying ads",
      "fast": "Fast",
      "increase_connection_speed": "Increase connection speed",
      "all_servers": "All Servers",
      "access_all_server_worldwide": "Access all server worldwide",
      "subscription_des":
          "Subscriptions are not available right now. Please try again later",
      "restore_purchase": "Restore Purchase",
      "terms_of_use": "Terms of Use (EULA)",
      "buy_now": "Buy Now",
      "welcome_back": "Welcome Back",
      "login_to_continue": "Login to continue",
      "email": "Email",
      "enter_your_valid_email": "enter your valid email",
      "password": "Password",
      "enter_your_password": "enter your password",
      "enter_confirm_password": "Enter your confirm password",
      "forgot_password?": "Forgot password?",
      "forgot_password": "Forgot\nPassword",
      "forgot_password_des":
          "Enter your email address to receive a password reset link",
      "new_password": "New Password",
      "confirm_password": "Confirm Password",
      "otp": "OTP",
      "enter_your_otp": "Enter your OTP",
      "get_otp": "Get OTP",
      "send_otp": "Send OTP",
      "sign_in": "Sign in",
      "sign_up": "Sign up",
      "or_sign_in_with": "or sign in with",
      "register": "Register",
      "register_to_continue": "Register to continue",
      "phone": "Phone",
      "enter_your_phone_number": "enter your phone number",
      "name": "Name",
      "enter_your_name": "enter your name",
      "already_have_an_account? ": "Already have an account? ",
      "login": "Login",
      "report_des":
          "This is a summary of information from using ${Config.appName} while connected",
      "ip_address": "IP Address",
      "internet_provider": "Internet Provider",
      "location": "Location",
      "pin_code": "Pin code",
      "timezone": "Timezone",
      "logout": "Logout",
      "confirm_logout": "Confirm Exit",
      "logout_sure": "Are you sure you want to exit.? ",
      "yes": "Yes",
      "no": "No",
      "clear": "Clear",
      "profile_update": "Update Profile",
      "profile_update_des": "Update your profile information",
      'update': "Update",
      "delete_notification": "Delete Notification",
      "delete_notification_sure": "Are you sure to delete all notifications",
      "notication_not_found": "Notification not found",
      "enter_key_des": "Enter license key to activate premium features",
      "licence_key": "LICENSE KEY",
      "enter_key": "Enter License Key",
      "activate": "Activate",
      "enter_code": "Enter 6 Digit Code",
      "otp_des": "Enter 6 digits code that you received on your phone",
      "dont_have_an_account?": "Don't have an account? ",
      "subscription_active": "Your Subscription plan is active now",
      "time_balance": "Time Balance",
      "recharge_time": "Recharge Time",
      "account_management": "Account Management",
      "no_premium": "No Premium",
      "subscription_not_active": "Subscription is not active",
      "user_id": "User ID",
      "devices": "Devices",
      "expiry_date": "Expiry Date",
      "buy_account": "Buy Account",
      "recharge": "Recharge",
      "trial_off": "Trial period is expired",
      "please_register": "Please register to continue",
      "add_dns_record": "Add DNS Record",
      "edit_dns_record": "Edit DNS Record",
      "enter_dns_server": "Enter DNS Server",
      "enable_dns": "Enable DNS",
      "dns_processed": "DNS processed by core DNS module",
      "vpn_dns": "VPN DNS (Only IPv4/v6)",
      "mode": "Mode",
      "vpn_mode": "VPN Mode",
      "proxy_mode": "Proxy Mode",
      "cancel": "Cancel",
      "add_vpn": "Add VPN",
      "dns": "DNS",
      "dns_management": "DNS Management",
      "protocol": "Protocol",
      "user_code": "User Code",
      "enter_user_code": "Enter User Code",
      "enter_your_valid_code": "Enter your valid code",
      "generate_code": "Generate Code",
      "please_generate_code": "Please generate code to continue",
      "save_code": "Please save this code for future use of login",
      "file_save": "File save successfully",
      "copy_code": "Copied to your code successfully",
      "fast_speed": "Fast Speed",
      "medium_speed": "Medium Speed",
      "slow_speed": "Slow Speed",
      "ping": "Ping",
      "start_test": "Start Test",
      "stop_test": "Stop Test",
      "continue": "Continue",
    },
  };
  static Map<String, String> get current {
    final languageCode = Get.locale?.languageCode ?? Pref.lan;
    final translations = _translations[languageCode];

    if (translations == null) {
      // Handle missing translations, e.g., log an error or provide default translations
      print('Missing translations for language: $languageCode');
      return {}; // Or provide default translations
    }

    return translations;
  }

  @override
  Map<String, Map<String, String>> get keys => _translations;
}

class LanguageController extends GetxController {
  Locale _locale = Locale(Pref.lan); // Default language
  final Map<String, String> languageMap = {'en': 'English'};
  Locale get locale => _locale;

  String translate(String key) {
    return AppTranslations.current[key] ?? key;
  }

  void changeLocale(String languageCode) {
    Get.updateLocale(Locale(languageCode));
    _locale = Locale(languageCode);
    Pref.lan = languageCode;
    update(); // Notify listeners
  }
}
