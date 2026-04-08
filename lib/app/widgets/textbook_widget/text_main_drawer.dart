import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/pages/authentication_page/login_page.dart';
import 'package:webinar/app/pages/authentication_page/landing_page.dart';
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

                        ],
                      ),
                    )
                  ),

                  space(10),
                  

                  Container(
                    width: getSize().width,
                    margin: const EdgeInsets.only(bottom: 40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // login + language
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [

                            // language
                            GestureDetector(
                              onTap: () async {
                                MainWidget.showLanguageDialog();
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                            
                                  ClipRRect(
                                    borderRadius: borderRadius(),
                                    child: Image.asset(
                                      '${AppAssets.flags}${locator<AppLanguage>().currentLanguage}.png',
                                      width: 21,
                                      height: 20,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                            
                                  space(0,width: 6),
                            
                                  Text(
                                    locator<AppLanguage>().appLanguagesData[locator<AppLanguage>().appLanguagesData.indexWhere((element) => element.code!.toLowerCase() == locator<AppLanguage>().currentLanguage.toLowerCase())].name ?? '',
                                    style: style12Regular().copyWith(color: Colors.white),
                                  ),
                            
                                  space(0,width: 6),
                                  
                                  Icon(Icons.keyboard_arrow_down_rounded,color: Colors.white.withOpacity(.6),)
                                ],
                              ),
                            ),


                            // line
                            Container(
                              margin: padding(horizontal: 8),
                              width: 1.5,
                              height: 18,
                              color: Colors.white.withOpacity(.5),
                            ),
                            

                            GestureDetector(
                              onTap: () async {

                                if(textbookToken.isNotEmpty){
                                  // Textbook user logout
                                  drawerController.hideDrawer();
                                  
                                  await TextbookAuthService.logout();
                                  await Future.delayed(const Duration(milliseconds: 200));
                                  
                                  // Navigate back to landing page
                                  nextRoute(LandingPage.pageName, isClearBackRoutes: true);
                                  
                                }else if(token.isNotEmpty){
                                  // LMS user logout
                                  drawerController.hideDrawer();
                                  
                                  UserService.logout();
                                  await Future.delayed(const Duration(milliseconds: 200));

                                  await AppData.saveCurrency('');
                                  AppData.saveAccessToken('');
                                  AppDataBase.clearBox();

                                  
                                  locator<UserProvider>().clearAll();
                                  locator<AppLanguageProvider>().changeState();

                                }else{
                                  AppData.saveAccessToken('');
                                  nextRoute(LoginPage.pageName, isClearBackRoutes: true);
                                }
                              },
                              behavior: HitTestBehavior.opaque,
                              child: SizedBox(
                                
                                height: 35,
                                width: 45,
                                child: Center(
                                  child: Text(
                                    (token.isNotEmpty || textbookToken.isNotEmpty)
                                      ? appText.logOut
                                      : appText.login,
                                    style: style12Regular().copyWith(color: Colors.white, height: .8),
                                  ),
                                ),
                              ),
                            )

                          ],
                        ),

                        space(12),

                        if(token.isNotEmpty && (PublicData.apiConfigData?['multi_currency'] ?? false))...{

                          // currency
                          GestureDetector(
                            onTap: (){
                              MainWidget.showCurrencyDialog();
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                          
                                Container(
                                  width: 21,
                                  height: 21,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(.2),
                                    borderRadius: borderRadius(radius: 5)
                                  ),
                                  alignment: Alignment.center,

                                  child: Text(
                                    CurrencyUtils.getSymbol(CurrencyUtils.userCurrency),
                                    style: style12Regular().copyWith(color: Colors.white,height: 1),
                                  ),
                                ),
                          
                                space(0,width: 6),
                          
                                Text(
                                  CurrencyUtils.userCurrency,
                                  style: style12Regular().copyWith(color: Colors.white),
                                ),
                          
                                space(0,width: 6),
                                
                                Icon(Icons.keyboard_arrow_down_rounded,color: Colors.white.withOpacity(.6),)
                              ],
                            ),
                          ),
                        }

                      ],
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