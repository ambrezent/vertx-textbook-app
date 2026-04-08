import 'package:shared_preferences/shared_preferences.dart';
import 'package:webinar/common/data/api_public_data.dart';

class AppData {

  static Future saveAccessToken(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('access_token', data);
  }

  static Future<String> getAccessToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('access_token') ?? '';
    return data;
  }


  static Future saveName(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('name', data);
  }

  static Future getName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('name') ?? '';
    return data;
  }


  static Future saveCurrency(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('currency', data);
  }

  static Future getCurrency() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('currency') ?? (PublicData.apiConfigData?['currency']?['name'] ?? 'USD');

    if(data.isEmpty){
      data = (PublicData.apiConfigData?['currency']?['name'] ?? 'USD');
    }
    return data;
  }




  static Future saveIsFirst(bool data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool('is_first', data);
  }

  static Future getIsFirst() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_first') ?? true;
  }


  static Future saveTextbookUser(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('textbook_user', data);
  }

  static Future<String> getTextbookUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('textbook_user') ?? '';
    return data;
  }

  static Future saveTextbookToken(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('textbook_token', data);
  }

  static Future<String> getTextbookToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('textbook_token') ?? '';
    return data;
  }
  // Teacher token storage
  static Future saveTeacherToken(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('teacher_token', data);
  }

  static Future<String> getTeacherToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('teacher_token') ?? '';
    return data;
  }

  static Future saveTeacherUser(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('teacher_user', data);
  }

  static Future<String> getTeacherUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('teacher_user') ?? '';
    return data;
  }

  // static String appName = 'Webinar';
  static bool canShowFinalizeSheet = true;

  static Future saveChildAccountOverride(bool data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool('child_account_override', data);
  }

  static Future<bool?> getChildAccountOverride() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('child_account_override');
  }

  static Future saveFamilySocialEnabled(bool data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool('family_social_enabled', data);
  }

  static Future<bool?> getFamilySocialEnabled() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('family_social_enabled');
  }

  static Future saveAdultPin(String data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('adult_pin', data);
  }

  static Future<String> getAdultPin() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String data = prefs.getString('adult_pin') ?? '';
    return data;
  }

  static Future saveAdultUnlockUntil(int data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setInt('adult_unlock_until', data);
  }

  static Future<int> getAdultUnlockUntil() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('adult_unlock_until') ?? 0;
  }

  static Future saveSafetyReminderSeenAt(int data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setInt('safety_reminder_seen_at', data);
  }

  static Future<int> getSafetyReminderSeenAt() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('safety_reminder_seen_at') ?? 0;
  }

  static Future saveSkippedVersion(String version) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setString('skipped_version', version);
  }

  static Future<String> getSkippedVersion() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('skipped_version') ?? '';
  }
}
