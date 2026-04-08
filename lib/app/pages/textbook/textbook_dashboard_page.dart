import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_home_page.dart';
import 'package:webinar/locator.dart';

class TextbookDashboardPage extends StatefulWidget {
  static const String pageName = '/textbook_dashboard';
  
  const TextbookDashboardPage({super.key});

  @override
  State<TextbookDashboardPage> createState() => _TextbookDashboardPageState();
}

class _TextbookDashboardPageState extends State<TextbookDashboardPage> {
  Map<String, dynamic>? progressReport;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProgressReport();
  }

  Future<void> _loadProgressReport() async {
    setState(() {
      isLoading = true;
    });

    try {
      final report = await TextbookService.getProgressReport();
      setState(() {
        progressReport = report;
        isLoading = false;
      });
    } catch (e) {
      print('Error loading progress report: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: isLoading
          ? _buildShimmerLoading()
          : RefreshIndicator(
              onRefresh: _loadProgressReport,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: padding(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    space(40),
                    
                    // Header with Menu Button
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            drawerController.showDrawer();
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: purplePrimary().withOpacity(0.1),
                              borderRadius: borderRadius(radius: 10),
                            ),
                            child: Icon(
                              Icons.menu,
                              color: purplePrimary(),
                            ),
                          ),
                        ),
                        space(0, width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Dashboard',
                                style: style24Bold(),
                              ),
                              Text(
                                'Track your learning progress',
                                style: style12Regular().copyWith(color: greyText()),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    space(25),
                    
                    // Overall Stats Cards
                    if (progressReport != null && progressReport!['overall_stats'] != null)
                      _buildOverallStats(progressReport!['overall_stats']),
                    
                    space(25),
                    
                    // Go to Textbooks Button
                    _buildGoToTextbooksButton(),
                    
                    space(30),
                    
                    // Recent Chapter Progress
                    if (progressReport != null && progressReport!['chapter_progress'] != null)
                      _buildRecentChapters(progressReport!['chapter_progress']),
                    
                    space(25),
                    
                    // Recent Quiz Results
                    if (progressReport != null && progressReport!['quiz_results'] != null)
                      _buildQuizResults(progressReport!['quiz_results']),
                    
                    space(25),
                    
                    // Recent Assignment Submissions
                    if (progressReport != null && progressReport!['assignment_submissions'] != null)
                      _buildAssignmentSubmissions(progressReport!['assignment_submissions']),
                    
                    space(20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOverallStats(Map<String, dynamic> stats) {
    final totalChapters = stats['total_chapters'] ?? 0;
    final completedChapters = stats['completed_chapters'] ?? 0;
    final inProgressChapters = stats['in_progress_chapters'] ?? 0;
    final overallPercentage = (stats['overall_percentage'] ?? 0.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overall Progress',
          style: style18Bold(),
        ),
        space(15),
        
        // Progress Percentage Card
        Container(
          width: double.infinity,
          padding: padding(horizontal: 20, vertical: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [purplePrimary(), purplePrimary().withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: borderRadius(radius: 16),
            boxShadow: [
              BoxShadow(
                color: purplePrimary().withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completion Rate',
                      style: style14Regular().copyWith(color: Colors.white70),
                    ),
                    space(8),
                    Text(
                      '${overallPercentage.toStringAsFixed(1)}%',
                      style: style24Bold().copyWith(color: Colors.white, fontSize: 32),
                    ),
                    space(8),
                    LinearProgressIndicator(
                      value: overallPercentage / 100,
                      backgroundColor: Colors.white30,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                      borderRadius: borderRadius(radius: 3),
                    ),
                  ],
                ),
              ),
              space(0, width: 20),
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.trending_up,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        space(15),
        
        // Stats Grid
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Chapters',
                totalChapters.toString(),
                Icons.book_outlined,
                Colors.blue,
              ),
            ),
            space(0, width: 12),
            Expanded(
              child: _buildStatCard(
                'Completed',
                completedChapters.toString(),
                Icons.check_circle_outline,
                Colors.green,
              ),
            ),
          ],
        ),
        space(12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'In Progress',
                inProgressChapters.toString(),
                Icons.hourglass_empty,
                Colors.orange,
              ),
            ),
            space(0, width: 12),
            Expanded(
              child: _buildStatCard(
                'Remaining',
                (totalChapters - completedChapters - inProgressChapters).toString(),
                Icons.pending_outlined,
                Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: padding(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: greyE7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: borderRadius(radius: 8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: style20Bold().copyWith(color: color),
              ),
            ],
          ),
          space(10),
          Text(
            label,
            style: style12Regular().copyWith(color: greyText()),
          ),
        ],
      ),
    );
  }

  Widget _buildGoToTextbooksButton() {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: () {
          locator<TextbookPageProvider>().goToTextbookList();
        },
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: green77(),
            borderRadius: borderRadius(radius: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.menu_book, color: Colors.white),
              space(0, width: 10),
              Text(
                'Browse Textbooks',
                style: style16Bold().copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentChapters(List<dynamic> chapters) {
    if (chapters.isEmpty) return const SizedBox.shrink();

    final recentChapters = chapters.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Chapters',
              style: style18Bold(),
            ),
            if (chapters.length > 5)
              TextButton(
                onPressed: () {
                  // View all chapters
                },
                child: Text(
                  'View All',
                  style: style12Medium().copyWith(color: purplePrimary()),
                ),
              ),
          ],
        ),
        space(12),
        ...recentChapters.map((chapter) => _buildChapterProgressCard(chapter)).toList(),
      ],
    );
  }

  Widget _buildChapterProgressCard(Map<String, dynamic> chapter) {
    final title = chapter['chapter_title'] ?? '';
    final textbookTitle = chapter['textbook_title'] ?? '';
    final percentage = (chapter['percentage'] ?? 0).toDouble();
    final status = chapter['status'] ?? '';
    final chapterId = chapter['chapter_id'];
    final textbookId = chapter['textbook_id'];

    Color statusColor = Colors.grey;
    IconData statusIcon = Icons.circle;

    if (status == 'completed') {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (status == 'in-progress') {
      statusColor = Colors.orange;
      statusIcon = Icons.hourglass_empty;
    }

    return GestureDetector(
      onTap: () {
        if (chapterId != null && textbookId != null) {
          nextRoute('/chapter_content', arguments: {
            'textbookId': textbookId,
            'chapterId': chapterId,
            'chapterTitle': title,
          });
        }
      },
      child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: greyE7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: style14Bold(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    space(4),
                    Text(
                      textbookTitle,
                      style: style12Regular().copyWith(color: greyText()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              space(0, width: 10),
              Icon(statusIcon, color: statusColor, size: 20),
            ],
          ),
          space(12),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: greyE7,
                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  minHeight: 6,
                  borderRadius: borderRadius(radius: 3),
                ),
              ),
              space(0, width: 10),
              Text(
                '${percentage.toInt()}%',
                style: style12Bold().copyWith(color: statusColor),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildQuizResults(List<dynamic> quizzes) {
    if (quizzes.isEmpty) return const SizedBox.shrink();

    final recentQuizzes = quizzes.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Quiz Results',
          style: style18Bold(),
        ),
        space(12),
        ...recentQuizzes.map((quiz) => _buildQuizResultCard(quiz)).toList(),
      ],
    );
  }

  Widget _buildQuizResultCard(Map<String, dynamic> quiz) {
    final title = quiz['quiz_title'] ?? '';
    final chapterTitle = quiz['chapter_title'] ?? '';
    final userGrade = quiz['user_grade'] ?? 0;
    final totalGrade = quiz['total_grade'] ?? 0;
    final percentage = (quiz['percentage'] ?? 0).toDouble();
    final status = quiz['status'] ?? '';

    Color statusColor = percentage >= 50 ? Colors.green : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: purplePrimary().withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: purplePrimary().withOpacity(0.1),
              borderRadius: borderRadius(radius: 10),
            ),
            child: Icon(Icons.quiz_outlined, color: purplePrimary(), size: 24),
          ),
          space(0, width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: style14Bold(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                space(4),
                Text(
                  chapterTitle,
                  style: style12Regular().copyWith(color: greyText()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          space(0, width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$userGrade/$totalGrade',
                style: style14Bold().copyWith(color: statusColor),
              ),
              space(2),
              Text(
                '${percentage.toInt()}%',
                style: style12Regular().copyWith(color: statusColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentSubmissions(List<dynamic> assignments) {
    if (assignments.isEmpty) return const SizedBox.shrink();

    final recentAssignments = assignments.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Assignments',
          style: style18Bold(),
        ),
        space(12),
        ...recentAssignments.map((assignment) => _buildAssignmentCard(assignment)).toList(),
      ],
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    final title = assignment['assignment_title'] ?? '';
    final chapterTitle = assignment['chapter_title'] ?? '';
    final grade = assignment['grade'] ?? 0;
    final status = assignment['status'] ?? '';

    Color statusColor = Colors.blue;
    String statusText = status.toUpperCase();
    
    if (status == 'graded') {
      statusColor = Colors.green;
    } else if (status == 'pending') {
      statusColor = Colors.orange;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: padding(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: bluePrimary().withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bluePrimary().withOpacity(0.1),
              borderRadius: borderRadius(radius: 10),
            ),
            child: Icon(Icons.assignment_outlined, color: bluePrimary(), size: 24),
          ),
          space(0, width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: style14Bold(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                space(4),
                Text(
                  chapterTitle,
                  style: style12Regular().copyWith(color: greyText()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          space(0, width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: borderRadius(radius: 6),
                ),
                child: Text(
                  statusText,
                  style: style10Bold().copyWith(color: statusColor),
                ),
              ),
              if (status == 'graded') ...[
                space(4),
                Text(
                  'Grade: $grade',
                  style: style12Bold().copyWith(color: statusColor),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: greyE7,
      highlightColor: greyF8,
      child: Padding(
        padding: padding(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            space(40),
            Container(
              width: 150,
              height: 30,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 8),
              ),
            ),
            space(20),
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 16),
              ),
            ),
            space(20),
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
