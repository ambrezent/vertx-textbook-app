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

class TeacherMainPage extends StatefulWidget {
  static const String pageName = '/teacher_main';
  const TeacherMainPage({super.key});

  @override
  State<TeacherMainPage> createState() => _TeacherMainPageState();
}

class _TeacherMainPageState extends State<TeacherMainPage> {
  int currentPageIndex = 0;

  final List<Widget> pages = [
    const TeacherDashboardPage(),
    const TeacherTextbooksPage(),
    const TeacherStudentsPage(),
  ];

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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (v) {
        if (currentPageIndex != 0) {
          setState(() => currentPageIndex = 0);
        } else {
          MainWidget.showExitDialog();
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
                    body: IndexedStack(
                      index: currentPageIndex,
                      children: pages,
                    ),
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
