import 'package:flutter/material.dart';
import 'package:webinar/app/pages/textbook/textbook_login_page.dart';
import 'package:webinar/app/widgets/main_widget/main_widget.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class RoleSelectionPage extends StatelessWidget {
  static const String pageName = '/role-selection';
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (re) {
        MainWidget.showExitDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  Image.asset(
                    'assets/image/png/logo_clear.png',
                    height: 80,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Vertx Textbook',
                    style: style20Bold().copyWith(
                      color: bluePrimary(),
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Digital Learning Platform',
                    style: style14Regular().copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 60),

                  // I am a Student
                  _buildRoleCard(
                    context,
                    icon: Icons.school,
                    title: 'I am a Student',
                    subtitle: 'Browse textbooks, take quizzes, submit assignments',
                    color: bluePrimary(),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        TextbookLoginPage.pageName,
                        arguments: {'role': 'student'},
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // I am a Teacher
                  _buildRoleCard(
                    context,
                    icon: Icons.person,
                    title: 'I am a Teacher',
                    subtitle: 'Manage students, create quizzes & assignments',
                    color: const Color(0xFF2E7D32),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        TextbookLoginPage.pageName,
                        arguments: {'role': 'teacher'},
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  Text(
                    'Contact your institution for login credentials',
                    style: style12Regular().copyWith(color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: style16Bold().copyWith(color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: style12Regular().copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color.withOpacity(0.5), size: 18),
          ],
        ),
      ),
    );
  }
}
