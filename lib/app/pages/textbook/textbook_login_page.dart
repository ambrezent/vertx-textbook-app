import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/locator.dart';
import 'package:webinar/app/pages/textbook/textbook_main_page.dart';
import 'package:webinar/app/pages/teacher/teacher_main_page.dart';
import 'package:webinar/app/providers/page_provider.dart';
import 'package:webinar/common/enums/page_name_enum.dart';
import 'package:webinar/app/services/textbook_service/textbook_auth_service.dart';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/app/pages/authentication_page/role_selection_page.dart';

class TextbookLoginPage extends StatefulWidget {
  static const String pageName = '/textbook_login';
  const TextbookLoginPage({super.key});

  @override
  State<TextbookLoginPage> createState() => _TextbookLoginPageState();
}

class _TextbookLoginPageState extends State<TextbookLoginPage> {
  TextEditingController emailController = TextEditingController();
  FocusNode emailNode = FocusNode();
  TextEditingController passwordController = TextEditingController();
  FocusNode passwordNode = FocusNode();

  bool isEmptyInputs = true;
  bool isSendingData = false;
  bool passwordVisible = false;

  @override
  void initState() {
    super.initState();

    emailController.addListener(() {
      if ((emailController.text.trim().isNotEmpty) && passwordController.text.trim().isNotEmpty) {
        if (isEmptyInputs) {
          isEmptyInputs = false;
          setState(() {});
        }
      } else {
        if (!isEmptyInputs) {
          isEmptyInputs = true;
          setState(() {});
        }
      }
    });

    passwordController.addListener(() {
      if ((emailController.text.trim().isNotEmpty) && passwordController.text.trim().isNotEmpty) {
        if (isEmptyInputs) {
          isEmptyInputs = false;
          setState(() {});
        }
      } else {
        if (!isEmptyInputs) {
          isEmptyInputs = true;
          setState(() {});
        }
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    emailNode.dispose();
    passwordNode.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (emailController.text.trim().isNotEmpty && passwordController.text.trim().isNotEmpty) {
      setState(() {
        isSendingData = true;
      });

      try {
        // Determine role from route arguments
        final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
        final role = args?['role'] ?? 'student';
        bool success;

        if (role == 'teacher') {
          success = await TeacherAuthService.login(
            emailController.text.trim(),
            passwordController.text.trim(),
          );
        } else {
          success = await TextbookAuthService.login(
            emailController.text.trim(),
            passwordController.text.trim(),
          );
        }

        if (success) {
          if (role == 'teacher') {
            nextRoute(TeacherMainPage.pageName, isClearBackRoutes: true);
          } else {
            nextRoute(TextBookMainPage.pageName, isClearBackRoutes: true);
          }
        } else {
          // Show error message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Login failed. Please check your credentials.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('An error occurred. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            isSendingData = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) {
          nextRoute(RoleSelectionPage.pageName, isClearBackRoutes: true);
        }
      },
      child: directionality(
        child: Scaffold(
          backgroundColor: purpleLight(),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: padding(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  space(getSize().height * .1),

                  // Title
                  Text(
                    'Textbook Login',
                    style: style24Bold().copyWith(color: Colors.black),
                  ),
                  space(8),

                  // Subtitle
                  Text(
                    'Access your digital textbooks',
                    style: style14Regular().copyWith(color: Colors.black54),
                  ),

                  space(50),

                  // Login Form Container
                  Container(
                    width: getSize().width,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: borderRadius(radius: 20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Email/Username Field
                        Text(
                          'Email/Username',
                          style: style14Medium().copyWith(color: greyText()),
                        ),
                        space(8),
                        input(
                          emailController,
                          emailNode,
                          'Enter your email or username',
                          iconPathLeft: 'assets/image/svg/mail.svg',
                          leftIconSize: 14,
                        ),

                        space(20),

                        // Password Field
                        Text(
                          'Password',
                          style: style14Medium().copyWith(color: greyText()),
                        ),
                        space(8),
                        input(
                          passwordController,
                          passwordNode,
                          'Enter your password',
                          iconPathLeft: 'assets/image/svg/password.svg',
                          leftIconSize: 14,
                          isPassword: !passwordVisible,
                          rightIconPath: passwordVisible ? 'assets/image/svg/visibility.svg' : 'assets/image/svg/visibility_off.svg',
                          onTapRightIcon: () {
                            setState(() {
                              passwordVisible = !passwordVisible;
                            });
                          },
                        ),

                        space(30),

                        // Login Button
                        Center(
                          child: button(
                            onTap: _login,
                            width: getSize().width,
                            height: 52,
                            text: 'Login',
                            bgColor: isEmptyInputs ? greyCF : purplePrimary(),
                            raduis: 12,
                            textColor: Colors.white,
                            borderColor: Colors.transparent,
                            isLoading: isSendingData,
                          ),
                        ),

                        space(20),

                        // Back to Main Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                nextRoute(RoleSelectionPage.pageName, isClearBackRoutes: true);
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Text(
                                'Back to Main Screen',
                                style: style14Regular().copyWith(
                                  color: purplePrimary(),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  space(30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}