import 'package:flutter/material.dart';

enum TextbookPageType {
  dashboard,
  textbookList,
  assignments,
  quizzes,
  notices,
  progressReport,
}

class TextbookPageProvider extends ChangeNotifier {
  TextbookPageType _currentPage = TextbookPageType.dashboard;

  TextbookPageType get currentPage => _currentPage;

  void setPage(TextbookPageType page) {
    _currentPage = page;
    notifyListeners();
  }

  void goToDashboard() {
    _currentPage = TextbookPageType.dashboard;
    notifyListeners();
  }

  void goToTextbookList() {
    _currentPage = TextbookPageType.textbookList;
    notifyListeners();
  }

  void goToAssignments() {
    _currentPage = TextbookPageType.assignments;
    notifyListeners();
  }

  void goToQuizzes() {
    _currentPage = TextbookPageType.quizzes;
    notifyListeners();
  }

  void goToNotices() {
    _currentPage = TextbookPageType.notices;
    notifyListeners();
  }

  void goToProgressReport() {
    _currentPage = TextbookPageType.progressReport;
    notifyListeners();
  }
}
