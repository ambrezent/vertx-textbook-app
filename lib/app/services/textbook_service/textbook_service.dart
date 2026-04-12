import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/services/textbook_service/textbook_auth_service.dart';

import '../../../common/data/app_data.dart';
import '../../../common/utils/constants.dart';
import '../../../utils/util.dart';

class TextbookService {

  static Future<List<TextbookModel>> getTextbooks({int? subjectId}) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      print('base url: ${Constants.baseUrl}');
      String url = '${Constants.baseUrl}textbook/students';
      print(url);
      if (subjectId != null) {
        url += '?subject_id=$subjectId';
      }

      final response = await getRawJson(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final textbooksJson = responseData['data']['textbooks'] as List;
          return textbooksJson.map((json) => TextbookModel.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error fetching textbooks: $e');
      return [];
    }
  }

  static Future<TextbookDetailModel?> getTextbookChapters(int textbookId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/chapters?textbook_id=$textbookId', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return TextbookDetailModel.fromJson(responseData['data']);
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching textbook chapters: $e');
      return null;
    }
  }

  static Future<List<SubjectModel>> getSubjects() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      print('GET URL: ${Constants.baseUrl}textbook/students/subjects');
      print('Headers: $headers');
      final response = await getRawJson('${Constants.baseUrl}textbook/students/subjects', headers: headers);

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final subjectsJson = responseData['data']['subjects'] as List;
          return subjectsJson.map((json) => SubjectModel.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error fetching subjects: $e');
      return [];
    }
  }

  static Future<List<TextbookModel>> getTopTextbooks() async {
    try {
      print('base url: ${Constants.baseUrl}');
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/top-textbooks', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          final textbooksJson = responseData['data']['textbooks'] as List;
          return textbooksJson.map((json) => TextbookModel.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error fetching top textbooks: $e');
      return [];
    }
  }

  // 4.1 Get All Textbooks with Progress
  static Future<List<TextbookModel>> getTextbooksWithProgress() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      print('GET URL: ${Constants.baseUrl}textbook/students/textbooks');
      print('Headers: $headers');
      final response = await getRawJson('${Constants.baseUrl}textbook/students/textbooks', headers: headers);

      print('Textbooks Response status: ${response.statusCode}');
      print('Textbooks Response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          // Save student details
          if (responseData['data']['student'] != null) {
            await AppData.saveTextbookUser(jsonEncode(responseData['data']['student']));
          }
          
          final textbooksJson = responseData['data']['textbooks'] as List;
          print('Found ${textbooksJson.length} textbooks');
          return textbooksJson.map((json) => TextbookModel.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error fetching textbooks with progress: $e');
      return [];
    }
  }

  // 4.2 Get Textbook Details with Chapters (with progress)
  static Future<Map<String, dynamic>?> getTextbookDetails(int textbookId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/textbooks/$textbookId', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return responseData['data'];
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching textbook details: $e');
      return null;
    }
  }

  // 4.3 Get Chapter Content (Media, Quizzes, Assignments)
  static Future<ChapterContentModel?> getChapterContent(int textbookId, int chapterId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      print(headers);
      final response = await getRawJson(
        '${Constants.baseUrl}textbook/students/textbooks/$textbookId/chapters/$chapterId',
        headers: headers
      );
      print(response.body);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return ChapterContentModel.fromJson(responseData['data']);
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching chapter content: $e');
      return null;
    }
  }

  // 4.4 Update Chapter Progress
  static Future<bool> updateChapterProgress(int textbookId, int chapterId, double percentage, String status) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final body = {
        'percentage': percentage,
        'status': status,
      };

      final response = await postRawJson(
        '${Constants.baseUrl}textbook/students/textbooks/$textbookId/chapters/$chapterId/progress',
        body,
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['success'] == true;
      }
      
      return false;
    } catch (e) {
      print('Error updating chapter progress: $e');
      return false;
    }
  }

  // 4.5 Get Progress Report
  static Future<Map<String, dynamic>?> getProgressReport() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/progress-report', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        
        if (responseData['success'] == true && responseData['data'] != null) {
          return responseData['data'];
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching progress report: $e');
      return null;
    }
  }

  // 4.6 Get Assignment Details
  static Future<Map<String, dynamic>?> getAssignmentDetails(int assignmentId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/assignments/$assignmentId', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      }
      
      return null;
    } catch (e) {
      print('Error fetching assignment details: $e');
      return null;
    }
  }

  // 4.7 Submit Assignment
  static Future<Map<String, dynamic>?> submitAssignment(int assignmentId, List<String> filePaths, String? comments) async {
    try {
      final headers = await TextbookAuthService.getHeaders();

      final uri = Uri.parse('${Constants.baseUrl}textbook/students/assignments/$assignmentId/submit');
      final request = http.MultipartRequest('POST', uri);

      // Add auth headers (exclude Content-Type, MultipartRequest sets it automatically)
      request.headers['Accept'] = headers['Accept'] ?? 'application/json';
      request.headers['Authorization'] = headers['Authorization'] ?? '';
      request.headers['x-api-key'] = headers['x-api-key'] ?? '';

      // Add files
      for (final path in filePaths) {
        request.files.add(await http.MultipartFile.fromPath('files[]', path));
      }

      // Add comments if provided
      if (comments != null && comments.isNotEmpty) {
        request.fields['comments'] = comments;
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Submit assignment response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      } else {
        final responseData = jsonDecode(response.body);
        return responseData;
      }
    } catch (e) {
      print('Error submitting assignment: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // 4.8 Get Student Assignments
  static Future<Map<String, dynamic>?> getStudentAssignments() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/assignments', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          return responseData['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching assignments: $e');
      return null;
    }
  }

  // 4.9 Get Quiz Details
  static Future<Map<String, dynamic>?> getQuizDetails(int quizId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/quizzes/$quizId/details', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData;
      }
      
      return null;
    } catch (e) {
      print('Error fetching quiz details: $e');
      return null;
    }
  }

  // 4.9 Start Quiz
  static Future<Map<String, dynamic>?> startQuiz(int quizId) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await postRawJson(
        '${Constants.baseUrl}textbook/students/quizzes/$quizId/start',
        {},
        headers: headers,
      );

      print('Start quiz response: ${response.statusCode} ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        return responseData;
      }

      // Return the error response so the UI can show the actual message
      return responseData;
    } catch (e) {
      print('Error starting quiz: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // 4.10 Submit Quiz
  static Future<Map<String, dynamic>?> submitQuiz(int quizId, int resultId, Map<String, List<int>> answers, int timeTaken) async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final body = {
        'result_id': resultId,
        'answers': answers,
        'time_taken': timeTaken,
      };

      final response = await postRawJson(
        '${Constants.baseUrl}textbook/students/quizzes/$quizId/submit',
        body,
        headers: headers,
      );

      print('Submit quiz response: ${response.statusCode} ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        return responseData;
      }

      return responseData;
    } catch (e) {
      print('Error submitting quiz: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // 4.11 Get Student Notices
  static Future<Map<String, dynamic>?> getStudentNotices() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/notices', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          return responseData['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching student notices: $e');
      return null;
    }
  }

  // 4.12 Get Student Quizzes (all quizzes across all subjects)
  static Future<Map<String, dynamic>?> getStudentQuizzes() async {
    try {
      final headers = await TextbookAuthService.getHeaders();
      final response = await getRawJson('${Constants.baseUrl}textbook/students/quizzes', headers: headers);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          return responseData['data'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching student quizzes: $e');
      return null;
    }
  }
}