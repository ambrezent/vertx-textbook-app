import 'dart:convert';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/utils.dart';

import '../../../common/utils/constants.dart';
import '../../../utils/util.dart';

class TextbookAuthService {

  static Future<bool> login(String email, String password) async {
    try {
      final url = '${Constants.baseUrl}login';
      print('Student login URL: $url');
      print('Student login email: $email');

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

      print('Student login status: ${response.statusCode}');
      print('Student login response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        if (responseData['success'] == true && responseData['data'] != null) {
          final token = responseData['data']['token'];

          // Save the token for future requests
          await AppData.saveTextbookToken(token);

          // Save user data if available
          if (responseData['data']['user'] != null) {
            await AppData.saveTextbookUser(jsonEncode(responseData['data']['user']));
          }
          return true;
        }
      }

      return false;
    } catch (e) {
      print('Student login error: $e');
      return false;
    }
  }

  static Future<bool> isLoggedIn() async {
    try {
      final token = await AppData.getTextbookToken();
      return token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static Future<String> getToken() async {
    return await AppData.getTextbookToken();
  }

  static Future<void> logout() async {
    await AppData.saveTextbookToken('');
    await AppData.saveTextbookUser('');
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