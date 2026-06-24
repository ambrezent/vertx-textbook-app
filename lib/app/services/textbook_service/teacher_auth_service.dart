import 'dart:convert';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/constants.dart';
import 'package:webinar/utils/util.dart';

class TeacherAuthService {
  static Future<bool> login(String email, String password) async {
    try {
      final url = '${Constants.baseUrl}login';
      print('Teacher login URL: $url');
      print('Teacher login email: $email');

      final response = await postRawJson(
        url,
        headers: {
          'Accept': 'application/json',
          'x-api-key': Constants.apiKey,
          'Content-Type': 'application/json',
        },
        {
          'username': email,
          'password': password,
        },
      );

      print('Teacher login status: ${response.statusCode}');
      print('Teacher login response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final token = responseData['data']['token'];
          await AppData.saveTeacherToken(token);
          if (responseData['data']['user'] != null) {
            await AppData.saveTeacherUser(jsonEncode(responseData['data']['user']));
          }
          return true;
        }
      }

      return false;
    } catch (e) {
      print('Teacher login error: $e');
      return false;
    }
  }

  static Future<bool> isLoggedIn() async {
    try {
      final token = await AppData.getTeacherToken();
      return token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static Future<String> getToken() async {
    return await AppData.getTeacherToken();
  }

  static Future<void> logout() async {
    await AppData.saveTeacherToken('');
    await AppData.saveTeacherUser('');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'x-api-key': Constants.apiKey,
      'Content-Type': 'application/json',
    };
  }
}
