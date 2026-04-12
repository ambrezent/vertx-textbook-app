import 'dart:convert';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/common/utils/constants.dart';
import 'package:webinar/utils/util.dart';

class TeacherService {
  /// Get teacher dashboard data (textbooks, students)
  static Future<Map<String, dynamic>?> getDashboard() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final url = '${Constants.baseUrl}textbook/teacher/dashboard';
      final response = await getRawJson(url, headers: headers);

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

  /// Get students in teacher's class/division, optionally filtered by subject
  static Future<List<dynamic>> getStudents({int? subjectId}) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      String url = '${Constants.baseUrl}textbook/teacher/students';
      if (subjectId != null) {
        url += '?subject_id=$subjectId';
      }
      final response = await getRawJson(url, headers: headers);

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

  /// Get student engagement data, optionally filtered by subject
  static Future<List<dynamic>> getStudentEngagement({int? subjectId}) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      String url = '${Constants.baseUrl}textbook/teacher/student-engagement';
      if (subjectId != null) {
        url += '?subject_id=$subjectId';
      }
      final response = await getRawJson(url, headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['students'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching student engagement: $e');
      return [];
    }
  }

  /// Get quiz results by quiz ID
  static Future<Map<String, dynamic>?> getQuizResults(int quizId) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/quizzes/$quizId/results', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching quiz results: $e');
      return null;
    }
  }

  /// Get assignment submissions by assignment ID
  static Future<Map<String, dynamic>?> getAssignmentSubmissions(int assignmentId) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/assignments/$assignmentId/submissions', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching assignment submissions: $e');
      return null;
    }
  }

  /// Grade a submission
  static Future<bool> gradeSubmission(int submissionId, {required double grade, String? feedback, String status = 'graded'}) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson(
        '${Constants.baseUrl}textbook/teacher/assignment-submissions/$submissionId/grade',
        {'grade': grade, 'feedback': feedback, 'status': status},
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error grading submission: $e');
      return false;
    }
  }

  /// Get teacher profile
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/profile', headers: headers);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching teacher profile: $e');
      return null;
    }
  }

  /// Update teacher password
  static Future<Map<String, dynamic>> updatePassword({required String currentPassword, required String newPassword, required String confirmPassword}) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson(
        '${Constants.baseUrl}textbook/teacher/profile/password',
        {'current_password': currentPassword, 'new_password': newPassword, 'new_password_confirmation': confirmPassword},
        headers: headers,
      );

      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? ''};
    } catch (e) {
      print('Error updating password: $e');
      return {'success': false, 'message': 'An error occurred while updating password'};
    }
  }

  /// Get textbooks with chapters for dropdown selection
  static Future<List<dynamic>> getTextbooksWithChapters() async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/teacher/textbooks-chapters', headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data']['textbooks'] ?? [];
        }
      }
      return [];
    } catch (e) {
      print('Error fetching textbooks with chapters: $e');
      return [];
    }
  }

  /// Create a new assignment
  static Future<Map<String, dynamic>> createAssignment(Map<String, dynamic> body) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson('${Constants.baseUrl}textbook/teacher/assignments', body, headers: headers);
      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? '', 'data': data['data']};
    } catch (e) {
      print('Error creating assignment: $e');
      return {'success': false, 'message': 'An error occurred'};
    }
  }

  /// Create a new quiz (with optional inline questions)
  static Future<Map<String, dynamic>> createQuiz(Map<String, dynamic> body) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson('${Constants.baseUrl}textbook/teacher/quizzes', body, headers: headers);
      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? '', 'data': data['data']};
    } catch (e) {
      print('Error creating quiz: $e');
      return {'success': false, 'message': 'An error occurred'};
    }
  }

  /// Create a new notice
  static Future<Map<String, dynamic>> createNotice(Map<String, dynamic> body) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson('${Constants.baseUrl}textbook/teacher/noticeboards', body, headers: headers);
      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? '', 'data': data['data']};
    } catch (e) {
      print('Error creating notice: $e');
      return {'success': false, 'message': 'An error occurred'};
    }
  }

  /// Delete a notice
  static Future<bool> deleteNotice(int noticeId) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await deleteRawJson('${Constants.baseUrl}textbook/teacher/noticeboards/$noticeId', headers: headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error deleting notice: $e');
      return false;
    }
  }

  /// Add a question to a quiz
  static Future<Map<String, dynamic>> addQuizQuestion(int quizId, Map<String, dynamic> body) async {
    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await postRawJson('${Constants.baseUrl}textbook/teacher/quizzes/$quizId/questions', body, headers: headers);
      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? '', 'data': data['data']};
    } catch (e) {
      print('Error adding quiz question: $e');
      return {'success': false, 'message': 'An error occurred'};
    }
  }
}
