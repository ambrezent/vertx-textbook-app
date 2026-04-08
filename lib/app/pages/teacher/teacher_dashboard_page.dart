import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherDashboardPage extends StatefulWidget {
  const TeacherDashboardPage({super.key});

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  String teacherName = 'Teacher';
  bool isLoading = true;
  int textbookCount = 0;
  int studentCount = 0;
  int quizCount = 0;
  int assignmentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userData = await AppData.getTeacherUser();
    if (userData.isNotEmpty) {
      try {
        final userJson = jsonDecode(userData);
        setState(() {
          teacherName = userJson['name'] ?? userJson['full_name'] ?? 'Teacher';
        });
      } catch (e) {}
    }

    // Load counts
    try {
      final textbooks = await TeacherService.getTextbooks();
      final students = await TeacherService.getStudents();
      setState(() {
        textbookCount = textbooks.length;
        studentCount = students.length;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.menu, size: 28),
                      onPressed: () => drawerController.showDrawer(),
                    ),
                    const Spacer(),
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
                      child: const Icon(Icons.person, color: Color(0xFF2E7D32), size: 20),
                    ),
                  ],
                ),
              ),

              // Welcome banner
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF43A047)]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hi $teacherName!', style: style20Bold().copyWith(color: Colors.white)),
                          space(4),
                          Text('Welcome to your teaching dashboard', style: style12Regular().copyWith(color: Colors.white70)),
                        ],
                      ),
                    ),
                    const Icon(Icons.school, color: Colors.white24, size: 60),
                  ],
                ),
              ),

              // Stats
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _statCard('Textbooks', '$textbookCount', Icons.menu_book, bluePrimary())),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('Students', '$studentCount', Icons.people, const Color(0xFF2E7D32))),
                  ],
                ),
              ),
              space(12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _statCard('Quizzes', '$quizCount', Icons.quiz, Colors.orange)),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('Assignments', '$assignmentCount', Icons.assignment, Colors.purple)),
                  ],
                ),
              ),

              space(24),

              // Quick Actions
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('Quick Actions', style: style16Bold()),
              ),
              space(12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(child: _actionCard('View Textbooks', Icons.menu_book, bluePrimary(), () {})),
                    const SizedBox(width: 12),
                    Expanded(child: _actionCard('My Students', Icons.people, const Color(0xFF2E7D32), () {})),
                  ],
                ),
              ),

              space(40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          space(12),
          Text(value, style: style20Bold()),
          space(2),
          Text(label, style: style12Regular().copyWith(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _actionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            space(8),
            Text(title, style: style12Bold().copyWith(color: color), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
