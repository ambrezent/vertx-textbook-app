import 'dart:convert';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/common/utils/constants.dart';
import 'package:webinar/utils/util.dart';

class TeacherService {
  /// Get teacher dashboard data (textbooks, students)
  static Future<Map<String, dynamic>?> getDashboard() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/dashboard', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching teacher dashboard: $e');
      return null;
    }
  }

  /// Get textbooks assigned to teacher's subject
  static Future<List<dynamic>> getTextbooks() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/textbooks', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['textbooks'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching teacher textbooks: $e');
      return [];
    }
  }

  /// Get students in teacher's class/division
  static Future<List<dynamic>> getStudents() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/students', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['students'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching students: $e');
      return [];
    }
  }

  /// Get teacher's quizzes
  static Future<List<dynamic>> getQuizzes() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/quizzes', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['quizzes'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching teacher quizzes: $e');
      return [];
    }
  }

  /// Get teacher's assignments
  static Future<List<dynamic>> getAssignments() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/assignments', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['assignments'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching teacher assignments: $e');
      return [];
    }
  }

  /// Get teacher's noticeboards
  static Future<List<dynamic>> getNoticeboards() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/noticeboards', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['noticeboards'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching noticeboards: $e');
      return [];
    }
  }
}
