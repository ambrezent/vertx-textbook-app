import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TextbookQuizzesPage extends StatefulWidget {
  const TextbookQuizzesPage({super.key});

  @override
  State<TextbookQuizzesPage> createState() => _TextbookQuizzesPageState();
}

class _TextbookQuizzesPageState extends State<TextbookQuizzesPage> {
  bool isLoading = true;
  List<dynamic> quizzes = [];
  int totalCount = 0;
  int notAttemptedCount = 0;
  int passedCount = 0;
  int failedCount = 0;
  String selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    setState(() => isLoading = true);
    try {
      final data = await TextbookService.getStudentQuizzes();

      if (data != null) {
        setState(() {
          quizzes = data['quizzes'] ?? [];
          totalCount = data['total'] ?? 0;
          notAttemptedCount = data['not_attempted'] ?? 0;
          passedCount = data['passed'] ?? 0;
          failedCount = data['failed'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Error loading quizzes: $e');
    }
    setState(() => isLoading = false);
  }

  List<dynamic> get filteredQuizzes {
    if (selectedFilter == 'all') return quizzes;
    return quizzes.where((q) => q['status'] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      final provider = Provider.of<TextbookPageProvider>(context, listen: false);
                      provider.goToDashboard();
                    },
                  ),
                  Text(
                    'My Quizzes',
                    style: style16Bold().copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),

            space(16),

            if (!isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildStatChip('All', totalCount, selectedFilter == 'all', () {
                      setState(() => selectedFilter = 'all');
                    }),
                    space(0, width: 8),
                    _buildStatChip('New', notAttemptedCount, selectedFilter == 'not_attempted', () {
                      setState(() => selectedFilter = 'not_attempted');
                    }),
                    space(0, width: 8),
                    _buildStatChip('Passed', passedCount, selectedFilter == 'passed', () {
                      setState(() => selectedFilter = 'passed');
                    }),
                    space(0, width: 8),
                    _buildStatChip('Failed', failedCount, selectedFilter == 'failed', () {
                      setState(() => selectedFilter = 'failed');
                    }),
                  ],
                ),
              ),

            space(16),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredQuizzes.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadQuizzes,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: filteredQuizzes.length,
                            itemBuilder: (context, index) {
                              return _buildQuizCard(filteredQuizzes[index]);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, int count, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? purplePrimary() : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? purplePrimary() : greyE7),
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? Colors.white : Colors.black,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.white70 : greyB2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 64, color: greyE7),
          space(12),
          Text('No quizzes found', style: style14Regular().copyWith(color: greyB2)),
        ],
      ),
    );
  }

  Widget _buildQuizCard(Map<String, dynamic> quiz) {
    final status = quiz['status'] ?? 'not_attempted';
    final isExpired = quiz['is_expired'] == true;
    final canAttempt = quiz['can_attempt'] == true;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (status) {
      case 'passed':
        statusColor = Colors.green;
        statusLabel = 'Passed';
        statusIcon = Icons.check_circle;
        break;
      case 'failed':
        statusColor = Colors.red;
        statusLabel = 'Failed';
        statusIcon = Icons.cancel;
        break;
      case 'attempted':
        statusColor = Colors.orange;
        statusLabel = 'Attempted';
        statusIcon = Icons.pending;
        break;
      default:
        statusColor = isExpired ? Colors.red : Colors.blue;
        statusLabel = isExpired ? 'Expired' : 'New';
        statusIcon = isExpired ? Icons.timer_off : Icons.quiz;
    }

    return GestureDetector(
      onTap: () {
        nextRoute('/textbook-quiz', arguments: {
          'quizId': quiz['id'],
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: greyE7),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.quiz, color: statusColor, size: 22),
                ),
                space(0, width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        quiz['title'] ?? '',
                        style: style14Bold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      space(2),
                      Text(
                        quiz['chapter_title'] ?? '',
                        style: style12Regular().copyWith(color: greyB2),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                space(0, width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: statusColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            space(10),

            Row(
              children: [
                Icon(Icons.menu_book, size: 14, color: greyB2),
                space(0, width: 6),
                Expanded(
                  child: Text(
                    '${quiz['subject_title']} > ${quiz['textbook_title']}',
                    style: style12Regular().copyWith(color: greyB2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            space(8),

            Row(
              children: [
                Icon(Icons.help_outline, size: 14, color: greyB2),
                space(0, width: 4),
                Text(
                  '${quiz['question_count'] ?? 0} questions',
                  style: style12Regular().copyWith(color: greyB2),
                ),
                space(0, width: 16),
                Icon(Icons.timer_outlined, size: 14, color: greyB2),
                space(0, width: 4),
                Text(
                  quiz['time_limit'] != null && quiz['time_limit'] > 0
                      ? '${quiz['time_limit']} min'
                      : 'No limit',
                  style: style12Regular().copyWith(color: greyB2),
                ),
                const Spacer(),
                if (quiz['best_percentage'] != null) ...[
                  Text(
                    'Best: ${quiz['best_percentage']}%',
                    style: style12Bold().copyWith(
                      color: (quiz['best_percentage'] >= (quiz['pass_mark'] ?? 0))
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ] else if (canAttempt) ...[
                  Text(
                    'Not attempted',
                    style: style12Regular().copyWith(color: greyB2),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
