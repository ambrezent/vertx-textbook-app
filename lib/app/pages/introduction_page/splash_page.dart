import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_svg/svg.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:webinar/app/pages/introduction_page/intro_page.dart';
import 'package:webinar/app/pages/introduction_page/update_page.dart';
import 'package:webinar/app/pages/main_page/main_page.dart';
import 'package:webinar/app/pages/offline_page/internet_connection_page.dart';
import 'package:webinar/app/services/guest_service/guest_service.dart';
import 'package:webinar/app/services/textbook_service/textbook_auth_service.dart';
import 'package:webinar/app/pages/authentication_page/role_selection_page.dart';
import 'package:webinar/app/pages/teacher/teacher_main_page.dart';
import 'package:webinar/app/widgets/update_dialog.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/assets.dart';
import 'package:webinar/config/styles.dart';

import '../authentication_page/landing_page.dart';
import '../authentication_page/login_page.dart';
import '../textbook/textbook_main_page.dart';

class SplashPage extends StatefulWidget {
  static const String pageName = '/splash';
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin{

  late AnimationController animationController;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(vsync: this, duration: const Duration(seconds: 5));

    FlutterNativeSplash.remove();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      
      animationController.forward();
      
      Timer(const Duration(seconds: 3), () async {

        final List<ConnectivityResult> connectivityResult = await (Connectivity().checkConnectivity());

        if(connectivityResult.contains(ConnectivityResult.none)){
          nextRoute(InternetConnectionPage.pageName, isClearBackRoutes: true);
        }else{

          // App version check disabled — stores handle update prompts.

          // Check for student textbook login
          bool isTextbookLoggedIn = await TextbookAuthService.isLoggedIn();
          if (isTextbookLoggedIn) {
            nextRoute(TextBookMainPage.pageName, isClearBackRoutes: true);
            return;
          }

          // Check for teacher login
          String teacherToken = await AppData.getTeacherToken();
          if (teacherToken.isNotEmpty) {
            nextRoute(TeacherMainPage.pageName, isClearBackRoutes: true);
            return;
          }

          // Not logged in - go to role selection
          if (mounted) {
            nextRoute(RoleSelectionPage.pageName, isClearBackRoutes: true);
          }
        }


      });
    });

    GuestService.config();
  }


  /// Returns true if the app should continue loading, false if blocked by force update
  Future<bool> _checkForUpdate() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final versionCode = int.tryParse(packageInfo.buildNumber) ?? 0;

      final versionData = await GuestService.checkAppVersion(versionCode);
      if (versionData == null) return true; // skip if API fails

      final updateType = versionData['update_type'] ?? 'none';
      final latestVersion = versionData['latest_version'] ?? '';
      final releaseNotes = versionData['release_notes'] ?? '';
      final updateUrl = versionData['update_url'] ?? 'https://play.google.com/store/apps/details?id=com.vertxlearning.app';

      if (updateType == 'force') {
        // Force update - navigate to blocking page
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ForceUpdatePage(
                latestVersion: latestVersion,
                releaseNotes: releaseNotes,
                updateUrl: updateUrl,
              ),
            ),
          );
        }
        return false;
      }

      if (updateType == 'optional') {
        // Check if user already skipped this version
        final skippedVersion = await AppData.getSkippedVersion();
        if (skippedVersion == latestVersion) return true;

        // Show optional update dialog
        if (mounted) {
          await UpdateDialog.show(
            context,
            latestVersion: latestVersion,
            releaseNotes: releaseNotes,
            updateUrl: updateUrl,
          );
        }
      }

      return true;
    } catch (e) {
      // Don't block app loading if version check fails
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: getSize().width,
        height: getSize().height,
        decoration: const BoxDecoration(
          color: Colors.white
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Spacer(),const Spacer(),

            // Splash logo — new Vertx Textbook wordmark (horizontal lockup).
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SvgPicture.asset(
                  'assets/image/svg/textbook-logo.svg',
                  width: 320,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            space(40),

            const SizedBox(
              width: 35,
              child: LoadingIndicator(
                indicatorType: Indicator.ballBeat,
                colors: [Colors.white],
                strokeWidth: 100,
                backgroundColor: Colors.transparent,
                pathBackgroundColor: Colors.transparent,
            
              ),
            ),

            const Spacer(),


          ],
        ),
      ),
    );
  }


  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }
}