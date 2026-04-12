import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/pages/teacher/teacher_dashboard_page.dart';
import 'package:webinar/app/pages/teacher/teacher_textbooks_page.dart';
import 'package:webinar/app/pages/teacher/teacher_students_page.dart';
import 'package:webinar/app/pages/teacher/teacher_quizzes_page.dart';
import 'package:webinar/app/pages/teacher/teacher_assignments_page.dart';
import 'package:webinar/app/pages/teacher/teacher_notices_page.dart';
import 'package:webinar/app/pages/teacher/teacher_student_engagement_page.dart';
import 'package:webinar/app/pages/teacher/teacher_profile_page.dart';
import 'package:webinar/app/providers/drawer_provider.dart';
import 'package:webinar/app/providers/app_language_provider.dart';
import 'package:webinar/app/widgets/main_widget/main_widget.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/data/app_language.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/locator.dart';
import 'package:webinar/app/pages/teacher/teacher_drawer.dart';
import 'package:webinar/app/pages/container_bg.dart';

class TeacherMainPage extends StatefulWidget {
  static const String pageName = '/teacher_main';
  const TeacherMainPage({super.key});

  @override
  State<TeacherMainPage> createState() => _TeacherMainPageState();
}

class _TeacherMainPageState extends State<TeacherMainPage> {
  int currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    FlutterNativeSplash.remove();
    locator<DrawerProvider>().isOpenDrawer = false;
  }

  void changePage(int index) {
    setState(() {
      currentPageIndex = index;
    });
  }

  Widget _buildPage() {
    switch (currentPageIndex) {
      case 0:
        return TeacherDashboardPage(onNavigate: changePage);
      case 1:
        return const TeacherTextbooksPage();
      case 2:
        return const TeacherStudentsPage();
      case 3:
        return const TeacherQuizzesPage();
      case 4:
        return const TeacherAssignmentsPage();
      case 5:
        return const TeacherNoticesPage();
      case 6:
        return const TeacherStudentEngagementPage();
      case 7:
        return const TeacherProfilePage();
      default:
        return TeacherDashboardPage(onNavigate: changePage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (currentPageIndex != 0) {
          setState(() => currentPageIndex = 0);
        } else {
          // On dashboard, show exit confirmation
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Exit'),
              content: const Text('Do you want to go back?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Yes'),
                ),
              ],
            ),
          );
        }
      },
      child: Consumer<AppLanguageProvider>(
        builder: (context, languageProvider, _) {
          drawerController = AdvancedDrawerController();

          return directionality(
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: purplePrimary(),
              body: AdvancedDrawer(
                key: UniqueKey(),
                backdropColor: Colors.transparent,
                drawer: TeacherDrawer(onPageChanged: changePage, currentPage: currentPageIndex),
                openRatio: .6,
                openScale: .75,
                animationDuration: const Duration(milliseconds: 150),
                animateChildDecoration: false,
                animationCurve: Curves.linear,
                controller: drawerController,
                childDecoration: BoxDecoration(
                  color: Colors.transparent,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.12),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                rtlOpening: locator<AppLanguage>().isRtl(),
                backdrop: glassContainerGB(child: Container()),
                child: SafeArea(
                  bottom: !kIsWeb && Platform.isAndroid,
                  top: false,
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    resizeToAvoidBottomInset: false,
                    extendBody: true,
                    body: _buildPage(),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
