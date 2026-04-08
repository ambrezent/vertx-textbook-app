import 'package:webinar/app/widgets/main_widget/main_widget.dart';
import 'package:flutter/material.dart';
import 'package:webinar/app/pages/textbook/textbook_login_page.dart';
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:shimmer/shimmer.dart';

import '../main_page/home_page/notification_page.dart';
import '../main_page/main_page.dart';
import '../textbook/text_home_page/textbook_course_page.dart';

class LandingPage extends StatefulWidget {
  static const String pageName = '/landing';
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  bool isLoadingTextbooks = false;
  List<TextbookModel> featuredTextbooks = [];

  @override
  void initState() {
    super.initState();
    _loadFeaturedTextbooks();
  }

  Future<void> _loadFeaturedTextbooks() async {
    setState(() {
      isLoadingTextbooks = true;
    });

    try {
      final textbooks = await TextbookService.getTopTextbooks();
      print(textbooks);
      setState(() {
        featuredTextbooks = textbooks;
        isLoadingTextbooks = false;
      });
    } catch (e) {
      setState(() {
        isLoadingTextbooks = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (re){
        MainWidget.showExitDialog();
      },
      child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          height: MediaQuery.of(context).size.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/image/png/logo_clear.png',
                        fit: BoxFit.fitHeight,
                        height: 65,
                      ),
                    ],
                  ),
                  const Spacer(),
                  MainWidget.menuButton(
                      'assets/image/svg/Bell.svg',
                      false,
                      Colors.black,
                      Colors.white,
                          (){
                        nextRoute(NotificationPage.pageName);
                      }
                  )
                ],
              ),
              space(20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        child: LearningJourneyBanner(),
                      ),
                      space(40),
                      Row( // New Row for side-by-side layout
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded( // Expanded for LMS Card
                            child: GestureDetector(
                              onTap: () {
                                nextRoute(MainPage.pageName);
                              },
                              child: Container(
                                height: 235,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'LMS',
                                      style: style16Bold().copyWith(
                                        color: const Color(0xFF333333),
                                      ),
                                    ),
                                    space(8),
                                    Text(
                                      'Start learning anytime, anywhere, and pick up right where you left off.',
                                      style: style12Regular().copyWith(
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    const Spacer(),

                                    Image.asset(
                                      'assets/logo/vertx_learinig_black.png',
                                      fit: BoxFit.fitWidth,
                                    ),

                                    space(6),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: bluePrimary().withOpacity(0.15)),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text('Start learning', textAlign: TextAlign.center, style: style10Bold().copyWith(color: bluePrimary()), ),
                                    )

                                  ],
                                ),
                              ),
                            ),
                          ),

                          space(0, width: 16), // Spacing between cards

                          Expanded( // Expanded for Textbooks Card
                            child: GestureDetector(
                              onTap: () {
                                nextRoute(TextbookLoginPage.pageName);
                              },
                              child: Container(
                                height: 235,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TEXTBOOKS',
                                      style: style16Bold().copyWith(
                                        color: const Color(0xFF333333),
                                      ),
                                    ),
                                    space(8),
                                    Text(
                                      'Access textbooks anytime, anywhere, and learn at your own pace.',
                                      style: style12Regular().copyWith(
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    const Spacer(),

                                    Image.asset(
                                      'assets/logo/vertx_textbook_blue.png',
                                      fit: BoxFit.fitWidth,
                                    ),

                                    space(6),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      decoration: BoxDecoration(
                                        border: Border.all(color: bluePrimary().withOpacity(0.15)),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text('Start reading', textAlign: TextAlign.center, style: style10Bold().copyWith(color: bluePrimary()), ),
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Featured Textbooks Section
                      if (isLoadingTextbooks || featuredTextbooks.isNotEmpty) ...[
                        space(30),
                        _buildFeaturedTextbooks(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }

  Widget _buildFeaturedTextbooks() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Featured Textbooks',
          style: style20Bold(),
        ),
        space(15),
        if (isLoadingTextbooks)
          _buildTextbooksShimmer()
        else
          _buildTextbooksGrid(),
      ],
    );
  }

  Widget _buildTextbooksGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: featuredTextbooks.length,
      itemBuilder: (context, index) {
        return _buildTextbookCard(featuredTextbooks[index]);
      },
    );
  }

  Widget _buildTextbookCard(TextbookModel textbook) {
    return GestureDetector(
      onTap: () {
        nextRoute(TextbookCoursePage.pageName, arguments: textbook);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(left: 8.0, right: 8.0, top: 8.0, bottom: 2.0),
                decoration: BoxDecoration(
                  color: greyF0,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  child: textbook.imageCover.isNotEmpty
                      ? Image.network(
                          textbook.imageCover,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: greyF0,
                              child: Icon(
                                Icons.book,
                                size: 40,
                                color: greyCC,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: greyF0,
                          child: Icon(
                            Icons.book,
                            size: 40,
                            color: greyCC,
                          ),
                        ),
                ),
              ),
            ),

            // Book Info
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      textbook.title,
                      style: style14Medium(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    space(4),
                    Text(
                      textbook.standardName,
                      style: style12Regular().copyWith(color: greyText()),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextbooksShimmer() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Shimmer.fromColors(
            baseColor: greyE7,
            highlightColor: greyF8,
            child: Container(
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        );
      },
    );
  }
}


class LearningJourneyBanner extends StatelessWidget {
  const LearningJourneyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 19),
      decoration: BoxDecoration(
        gradient: blueGradient(),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'Start Your Learning\nJourney Today!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                height: 1.4,
              ),
              textAlign: TextAlign.left,
            ),
          ),
          SizedBox(width: 16),
          Icon(
            Icons.school, // This is a built-in Flutter icon that resembles a graduation cap on books
            color: Colors.black,
            size: 48,
          ),
        ],
      ),
    );
  }
}