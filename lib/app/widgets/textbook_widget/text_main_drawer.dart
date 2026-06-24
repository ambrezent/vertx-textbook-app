import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/pages/authentication_page/login_page.dart';
import 'package:webinar/app/pages/authentication_page/landing_page.dart';
import 'package:webinar/app/pages/authentication_page/role_selection_page.dart';
import 'package:webinar/app/pages/main_page/home_page/certificates_page/certificates_page.dart';
import 'package:webinar/app/pages/main_page/home_page/assignments_page/assignments_page.dart';
import 'package:webinar/app/pages/main_page/home_page/financial_page/financial_page.dart';
import 'package:webinar/app/pages/main_page/home_page/meetings_page/meetings_page.dart';
import 'package:webinar/app/pages/main_page/home_page/setting_page/setting_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_home_page.dart';
import 'package:webinar/app/providers/app_language_provider.dart';
import 'package:webinar/app/providers/page_provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/providers/user_provider.dart';
import 'package:webinar/app/services/user_service/user_service.dart';
import 'package:webinar/app/services/textbook_service/textbook_auth_service.dart';
import 'package:webinar/app/widgets/main_widget/main_widget.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/data/api_public_data.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/data/app_language.dart';
import 'package:webinar/common/database/app_database.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/common/enums/page_name_enum.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/common/utils/currency_utils.dart';
import 'package:webinar/config/assets.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/locator.dart';

import '../../../common/utils/object_instance.dart';
import '../../pages/main_page/home_page/comments_page/comments_page.dart';
import '../../pages/main_page/home_page/dashboard_page/dashboard_page.dart';
import '../../pages/main_page/home_page/favorites_page/favorites_page.dart';
import '../../pages/main_page/home_page/quizzes_page/quizzes_page.dart';
import '../../pages/main_page/home_page/subscription_page/subscription_page.dart';
import '../../pages/main_page/home_page/support_message_page/support_message_page.dart';

class TextbookMainDrawer extends StatefulWidget {
  const TextbookMainDrawer({super.key});

  @override
  State<TextbookMainDrawer> createState() => _TextbookMainDrawerState();
}

class _TextbookMainDrawerState extends State<TextbookMainDrawer> {

  String token = '';
  String textbookToken = '';
  String studentName = '';

  @override
  void initState() {
    super.initState();

    getToken();
  }

  getToken() async {
    final lmsToken = await AppData.getAccessToken();
    final tbToken = await AppData.getTextbookToken();
    final userData = await AppData.getTextbookUser();
    
    String name = 'Textbook User';
    if (userData.isNotEmpty) {
      try {
        final userJson = jsonDecode(userData);
        name = userJson['name'] ?? 'Textbook User';
      } catch (e) {
        print('Error parsing student data: $e');
      }
    }
    
    setState(() {
      token = lmsToken;
      textbookToken = tbToken;
      studentName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppLanguageProvider>(
      builder: (context, provider, _) {

        getToken();

        return directionality(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Padding(
              padding: const EdgeInsetsDirectional.only(start: 21),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // user Profile
                  Consumer<UserProvider>(
                    builder: (context, userProiver,_) {
                      
                      return Container(
                        margin: EdgeInsetsDirectional.only(
                          top: getSize().height * .12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            

                            // user image
                            GestureDetector(
                              onTap: (){
                                if(hasAccess()){
                                  nextRoute(SettingPage.pageName);
                                }
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                            
                                  ClipRRect(
                                    borderRadius: borderRadius(radius: 15),
                                    child: (token.isEmpty && textbookToken.isEmpty)
                                  ? Container(
                                      width: 75,
                                      height: 75,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Image.asset(
                                        'assets/image/png/logo_clear.png',
                                        width: 75,
                                        height: 75,
                                    ),
                                  )
                                  : textbookToken.isNotEmpty
                                  ? Container(
                                      width: 75,
                                      height: 75,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Icon(
                                        Icons.person,
                                        size: 45,
                                        color: Colors.grey[600],
                                      ),
                                    )
                                  : Image.network(
                                      userProiver.profile?.avatar ?? '', 
                                      width: 65,
                                      height: 65,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Image.asset('assets/image/png/logo_clear.png', width: 75, height: 75, fit: BoxFit.cover);
                                      },
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                            
                                  if(token.isNotEmpty)...{

                                    PositionedDirectional(
                                      bottom: -3,
                                      end: -3,
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.black,
                                        ),
                              
                                        alignment: Alignment.center,
                                        child: SvgPicture.asset(AppAssets.settingSvg),
                                      ),
                                    )
                                  }
                            
                                ],  
                              ),
                            ),

                            space(12),


                            // name
                            Text(
                              textbookToken.isNotEmpty 
                                ? studentName 
                                : (userProiver.profile?.fullName ?? appText.webinar),
                              style: style14Bold().copyWith(color: Colors.black),
                            ),
                            
                            space(5),


                          ],
                        ),
                      );
                    }
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [

                          space(15),
                          
                          menuItem(appText.home, AppAssets.homeSvg, (){
                            locator<TextbookPageProvider>().goToDashboard();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                          menuItem('Textbooks', AppAssets.classesSvg, (){
                            locator<TextbookPageProvider>().goToTextbookList();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                          menuItem('Assignments', AppAssets.documentSvg, (){
                            locator<TextbookPageProvider>().goToAssignments();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                          menuItem('Quizzes', AppAssets.quizSvg, (){
                            locator<TextbookPageProvider>().goToQuizzes();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                          menuItem('Notices', AppAssets.notificationSvg, (){
                            locator<TextbookPageProvider>().goToNotices();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                          // Progress Report (mirrors the web student sidebar entry)
                          progressReportItem(() {
                            locator<TextbookPageProvider>().goToProgressReport();
                            drawerController.hideDrawer();
                          }),

                          space(10),

                        ],
                      ),
                    )
                  ),

                  space(10),
                  

                  // Logout button - visible and clear
                  GestureDetector(
                    onTap: () async {
                      drawerController.hideDrawer();

                      // Clear ALL tokens and data
                      await TextbookAuthService.logout();
                      await AppData.saveTextbookUser('');
                      await AppData.saveAccessToken('');
                      await AppData.saveTeacherToken('');
                      await AppData.saveTeacherUser('');
                      await AppData.saveCurrency('');
                      AppDataBase.clearBox();
                      locator<UserProvider>().clearAll();

                      await Future.delayed(const Duration(milliseconds: 200));

                      // Always go to role selection
                      nextRoute(RoleSelectionPage.pageName, isClearBackRoutes: true);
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
                  )
            
                ],
              ),
            )
          )
        );
      }
    );
  }

  bool hasAccess({bool canRedirect=false}){
    if(token.isEmpty){
      showSnackBar(ErrorEnum.alert, appText.youHaveNotAccess);
      if(canRedirect){
        nextRoute(LoginPage.pageName,isClearBackRoutes: true);
      }
      return false;
    }else{
      return true;
    }
  }

  Widget progressReportItem(Function onTap) {
    return Container(
      width: getSize().width,
      margin: const EdgeInsets.only(bottom: 20),
      child: GestureDetector(
        onTap: () => onTap(),
        child: Row(
          children: [
            const Icon(Icons.analytics_outlined, color: Colors.black, size: 22),
            space(0, width: 8),
            Text('Progress Report',
                style: style16Regular().copyWith(color: Colors.black)),
          ],
        ),
      ),
    );
  }

  Widget menuItem(String name,String iconPath,Function onTap){
    return Container(
      width: getSize().width,
      margin: const EdgeInsets.only(bottom: 20),

      child: GestureDetector(
        onTap: (){
          onTap();
        },
        child: Row(
          children: [
            
            SvgPicture.asset(
              iconPath,
              color: Colors.black,
            ),
      
            space(0,width: 8),
      
            Text(
              name,
              style: style16Regular().copyWith(color: Colors.black),
            )
      
          ],
        ),
      ),

    );
  }
}