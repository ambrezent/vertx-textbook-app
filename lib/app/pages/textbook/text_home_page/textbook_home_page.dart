import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webinar/app/pages/textbook/text_home_page/search_page/suggested_search_page.dart';
import 'package:webinar/app/providers/drawer_provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_course_page.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/assets.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import '../../../../common/utils/object_instance.dart';
import '../../../../locator.dart';
import '../../../providers/app_language_provider.dart';
import '../../../widgets/main_widget/main_widget.dart';

class TextbookHomePage extends StatefulWidget {
  static const String pageName = '/textbook_home';
  
  const TextbookHomePage({super.key});

  @override
  State<TextbookHomePage> createState() => _TextbookHomePageState();
}

class _TextbookHomePageState extends State<TextbookHomePage> with TickerProviderStateMixin {
  TextEditingController searchController = TextEditingController();
  FocusNode searchNode = FocusNode();

  late AnimationController appBarController;
  late Animation<double> appBarAnimation;

  double appBarHeight = 180;

  bool isLoadingTextbooks = false;
  List<TextbookModel> textbooks = [];
  List<TextbookModel> filteredTextbooks = [];
  List<SubjectModel> subjects = [];
  SubjectModel? selectedSubject;

  @override
  void initState() {
    super.initState();
    _getData();

    appBarController = AnimationController(vsync: this,duration: const Duration(milliseconds: 200));
    appBarAnimation = Tween<double>(
      begin: 140 + MediaQuery.of(navigatorKey.currentContext!).viewPadding.top,
      end: 70 + MediaQuery.of(navigatorKey.currentContext!).viewPadding.top,
    ).animate(appBarController);

    searchController.addListener(() {
      _filterTextbooks();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchNode.dispose();
    super.dispose();
  }

  Future<void> _getData() async {
    setState(() {
      isLoadingTextbooks = true;
    });

    try {
      // Use the new API with progress tracking
      final textbooksData = await TextbookService.getTextbooksWithProgress();
      final subjectsData = await TextbookService.getSubjects();

      setState(() {
        textbooks = textbooksData;
        filteredTextbooks = textbooksData;
        subjects = subjectsData;
        isLoadingTextbooks = false;
      });
    } catch (e) {
      setState(() {
        isLoadingTextbooks = false;
      });
    }
  }

  void _filterTextbooks() {
    final query = searchController.text.toLowerCase();

    setState(() {
      if (query.isEmpty) {
        filteredTextbooks = textbooks;
      } else {
        filteredTextbooks = textbooks.where((textbook) {
          return textbook.title.toLowerCase().contains(query) ||
                 textbook.description.toLowerCase().contains(query) ||
                 textbook.standardName.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _filterBySubject(SubjectModel? subject) {
    setState(() {
      selectedSubject = subject;
      if (subject == null) {
        filteredTextbooks = textbooks;
      } else {
        filteredTextbooks = textbooks.where((textbook) {
          return textbook.subjectId == subject.id;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppLanguageProvider>(
      builder: (context, languageProvider, _) {
        return Consumer<DrawerProvider>(
          builder: (context, drawerProvider, _) {
            return ClipRRect(
              borderRadius: borderRadius(radius: drawerProvider.isOpenDrawer ? 35 : 0),
              child: Scaffold(
                backgroundColor: backgroundWhite(),
                body: Column(
                  children: [
                    // App Bar
                    SizedBox(
                        height: appBarHeight,
                        child: _buildAppBar()),

                    // Body
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _getData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: padding(horizontal: 25, vertical: 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              space(5),
                              // Subject Filter
                              if (subjects.isNotEmpty) ...[
                                _buildSubjectFilter(),
                              ],

                              // Textbooks Grid
                              _buildTextbooksGrid(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAppBar() {
    return AnimatedBuilder(
        animation: appBarAnimation,
        builder: (context, child) {

          return GlassContainer.clearGlass(
          blur: 3,
          width: getSize().width,
          margin: const EdgeInsets.only(left: 10, right: 10, top: 10),
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(40),
              bottom: Radius.circular(40)
          ),
          color: appBarBg().withOpacity(0.8),
          child: Padding(
            padding: padding(),
            child: Column(
              children: [
                // app bar
                Container(
                  width: getSize().width,
                  margin: EdgeInsets.only(top: (!kIsWeb && Platform.isIOS) ? MediaQuery.of(context).viewPadding.top + 6 : MediaQuery.of(context).viewPadding.top + 12),
                  child: Row(
                    children: [

                      // back button to dashboard
                      GestureDetector(
                        onTap: () {
                          locator<TextbookPageProvider>().goToDashboard();
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle
                          ),
                          width: 40,
                          height: 40,
                          margin: const EdgeInsets.only(right: 5),
                          alignment: Alignment.center,
                          child: const Icon(Icons.arrow_back, color: Colors.black),
                        ),
                      ),
                      space(0,width: 4),
                      // title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            // username
                            Row(
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Container(
                                  constraints: BoxConstraints(
                                      maxWidth: getSize().width * .4,
                                      minWidth: getSize().width * .1
                                  ),
                                  child: Text("Vertx Textbooks",
                                    style: TextStyle(color: greyText(), fontWeight: FontWeight.w400),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                // if(token.isNotEmpty)...{
                                //   SvgPicture.asset(AppAssets.hiSvg),
                                // }
                              ],
                            ),
                            const SizedBox(height: 2,),
                            Text('John Doe',
                              style: const TextStyle(color: Colors.black, height: 1, fontWeight: FontWeight.w600),
                            ),

                          ],
                        ),
                      ),

                      // basket and notification
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [


                          // notification
                          MainWidget.menuButton(
                              'assets/image/svg/Bell.svg',
                              false,
                              //userProvider.notification.where((element) => element.status == 'unread').isNotEmpty,
                              Colors.black,
                              Colors.white,
                                  (){
                                // nextRoute(NotificationPage.pageName);
                              }
                          )
                        ],
                      )


                    ],
                  ),
                ),

                const Spacer(),

                AnimatedCrossFade(
                  firstChild: Column(
                    children: [

                      input(searchController, searchNode, 'Search textbooks...', iconPathLeft: AppAssets.searchSvg, isReadOnly: true, onTap: (){
                        nextRoute(SuggestedSearchPage.pageName);
                      }),
                      space(16)
                    ],
                  ),
                  secondChild: SizedBox(width: getSize().width),

                  crossFadeState: (appBarAnimation.value < (140 + MediaQuery.of(navigatorKey.currentContext!).viewPadding.top))
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,

                  duration: const Duration(milliseconds: 200),
                ),
                space(2)
              ],
            ),
          ),
        );
      }
    );
  }


  Widget _buildSubjectFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: style16Medium(),
        ),
        space(10),
        SizedBox(
          height: 30,
          child: ListView(
            padding: EdgeInsets.zero,
            scrollDirection: Axis.horizontal,
            children: [
              // All Subjects
              GestureDetector(
                onTap: () => _filterBySubject(null),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
                  decoration: BoxDecoration(
                    color: selectedSubject == null ? purplePrimary() : greyF0,
                    borderRadius: borderRadius(radius: 16),
                  ),
                  child: Center(
                    child: Text(
                      'All',
                      style: style14Regular().copyWith(
                        color: selectedSubject == null ? Colors.white : greyText(),
                        height: 1.0
                      ),
                    ),
                  ),
                ),
              ),

              // Subject List
              ...subjects.map((subject) {
                return GestureDetector(
                  onTap: () => _filterBySubject(subject),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
                    decoration: BoxDecoration(
                      color: selectedSubject?.id == subject.id ? purplePrimary() : greyF0,
                      border: Border.all(color: Colors.grey, width: 1.0),
                      borderRadius: borderRadius(radius: 16),
                    ),
                    child: Center(
                      child: Text(
                        subject.title,
                        style: style14Regular().copyWith(
                          color: selectedSubject?.id == subject.id ? Colors.white : greyText(),
                            height: 1.0
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextbooksGrid() {
    if (isLoadingTextbooks) {
      return _buildShimmerGrid();
    }

    if (filteredTextbooks.isEmpty) {
      return _buildEmptyState();
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3/4,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: filteredTextbooks.length,
      itemBuilder: (context, index) {
        return _buildTextbookCard(filteredTextbooks[index]);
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
          color: backgroundWhite(),
          borderRadius: borderRadius(radius: 12),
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
                margin: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: greyF0,
                  borderRadius: const BorderRadius.all(Radius.circular(4),),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(4),),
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                    // Show progress if available
                    if (textbook.progressPercentage != null) ...[
                      space(4),
                      Row(
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (textbook.progressPercentage ?? 0) / 100,
                              backgroundColor: greyE7,
                              valueColor: AlwaysStoppedAnimation<Color>(purplePrimary()),
                              minHeight: 4,
                            ),
                          ),
                          space(0, width: 5),
                          Text(
                            '${textbook.progressPercentage?.toInt() ?? 0}%',
                            style: style10Bold().copyWith(color: purplePrimary()),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: borderRadius(radius: 15),
          ),
          child: Shimmer.fromColors(
            baseColor: greyE7,
            highlightColor: greyF8,
            child: Container(
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 15),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    // Check if it's because of search/filter or genuinely no textbooks
    final isFiltered = searchController.text.isNotEmpty || selectedSubject != null;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/image/svg/noCourseEmptyState.svg',
            width: 120,
            height: 120,
          ),
          space(20),
          Text(
            isFiltered ? 'No textbooks found' : 'No textbooks assigned',
            style: style18Bold(),
          ),
          space(8),
          Text(
            isFiltered 
              ? 'Try adjusting your search or filters'
              : 'You don\'t have any textbooks assigned yet.\nPlease contact your teacher or administrator.',
            style: style14Regular().copyWith(color: greyText()),
            textAlign: TextAlign.center,
          ),
          if (!isFiltered) ...[
            space(30),
            Text(
              'Student Details:',
              style: style14Bold(),
            ),
            space(10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (textbooks.isEmpty && subjects.isNotEmpty) ...[
                    Text('Subjects available: ${subjects.map((s) => s.title).join(", ")}', 
                      style: style12Regular().copyWith(color: greyText()),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}