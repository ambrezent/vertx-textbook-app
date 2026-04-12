import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webinar/app/pages/authentication_page/role_selection_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherDrawer extends StatefulWidget {
  final Function(int) onPageChanged;
  final int currentPage;
  const TeacherDrawer({super.key, required this.onPageChanged, required this.currentPage});

  @override
  State<TeacherDrawer> createState() => _TeacherDrawerState();
}

class _TeacherDrawerState extends State<TeacherDrawer> {
  String teacherName = 'Teacher';

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
  }

  Future<void> _loadTeacherData() async {
    final userData = await AppData.getTeacherUser();
    if (userData.isNotEmpty) {
      try {
        final userJson = jsonDecode(userData);
        setState(() {
          teacherName = userJson['name'] ?? userJson['full_name'] ?? 'Teacher';
        });
      } catch (e) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return directionality(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsetsDirectional.only(start: 21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: getSize().height * .12),

              // Avatar
              Container(
                width: 75,
                height: 75,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.person, size: 45, color: Color(0xFF2E7D32)),
              ),

              space(12),

              Text(
                teacherName,
                style: style14Bold().copyWith(color: Colors.black),
              ),
              space(4),
              Text(
                'Teacher',
                style: style12Regular().copyWith(color: Colors.grey[600]),
              ),

              space(30),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _menuItem('Dashboard', Icons.dashboard, 0),
                      space(10),
                      _menuItem('My Textbooks', Icons.menu_book, 1),
                      space(10),
                      _menuItem('My Students', Icons.people, 2),
                      space(10),
                      _menuItem('Student Progress', Icons.trending_up, 6),
                      space(10),
                      _menuItem('Quizzes', Icons.quiz, 3),
                      space(10),
                      _menuItem('Assignments', Icons.assignment, 4),
                      space(10),
                      _menuItem('Notices', Icons.campaign, 5),
                      space(10),
                      _menuItem('My Profile', Icons.person, 7),
                      space(10),
                    ],
                  ),
                ),
              ),

              // Logout
              GestureDetector(
                onTap: () async {
                  // Clear ALL tokens and data
                  await TeacherAuthService.logout();
                  await AppData.saveTextbookToken('');
                  await AppData.saveTextbookUser('');
                  await AppData.saveAccessToken('');
                  await AppData.saveCurrency('');
                  if (mounted) {
                    nextRoute(RoleSelectionPage.pageName, isClearBackRoutes: true);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red[400], size: 20),
                      space(0, width: 8),
                      Text(
                        'Log Out',
                        style: style14Regular().copyWith(color: Colors.red[400]),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuItem(String name, IconData icon, int pageIndex) {
    final isActive = widget.currentPage == pageIndex;
    return GestureDetector(
      onTap: () {
        widget.onPageChanged(pageIndex);
        drawerController.hideDrawer();
      },
      child: Container(
        width: getSize().width,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2E7D32).withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: isActive ? const Color(0xFF2E7D32) : Colors.black54, size: 22),
            space(0, width: 10),
            Text(
              name,
              style: (isActive ? style14Bold() : style14Regular()).copyWith(
                color: isActive ? const Color(0xFF2E7D32) : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
