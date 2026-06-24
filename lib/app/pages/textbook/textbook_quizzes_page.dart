import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_quiz_page.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

/// Student "My Quizzes" page — redesigned with purple gradient hero + stat
/// cards + clean filter chips + modern list cards.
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

  List<dynamic> get _filtered {
    if (selectedFilter == 'all') return quizzes;
    if (selectedFilter == 'not_attempted') {
      return quizzes
          .where((q) =>
              (q['status'] ?? 'not_attempted').toString() == 'not_attempted')
          .toList();
    }
    return quizzes.where((q) => q['status'] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadQuizzes,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _topBar()),
              SliverToBoxAdapter(child: _hero()),
              SliverToBoxAdapter(child: _statsRow()),
              SliverToBoxAdapter(child: _filterChips()),
              if (isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_filtered.isEmpty)
                SliverFillRemaining(
                    hasScrollBody: false, child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _quizCard(_filtered[i]),
                      childCount: _filtered.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 26),
            onPressed: () {
              Provider.of<TextbookPageProvider>(context, listen: false)
                  .goToDashboard();
            },
          ),
          const SizedBox(width: 4),
          Text('My Quizzes', style: style18Bold().copyWith(fontSize: 20)),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.quiz, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Quizzes',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 2),
                Text('$totalCount total',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    '$notAttemptedCount not attempted · $passedCount passed',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
              child: _statCard('$totalCount', 'Total',
                  Icons.quiz, const Color(0xFF6366F1))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$notAttemptedCount', 'Pending',
                  Icons.schedule, const Color(0xFFF59E0B))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$passedCount', 'Passed',
                  Icons.check_circle, const Color(0xFF10B981))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$failedCount', 'Failed',
                  Icons.cancel, const Color(0xFFEF4444))),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(value, style: style18Bold().copyWith(fontSize: 17)),
          Text(label,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  Widget _filterChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _filterChip('All ($totalCount)', 'all'),
            _filterChip('Pending ($notAttemptedCount)', 'not_attempted'),
            _filterChip('Passed ($passedCount)', 'passed'),
            _filterChip('Failed ($failedCount)', 'failed'),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = value),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  selected ? const Color(0xFF6366F1) : Colors.grey[300]!),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _quizCard(dynamic q) {
    final status = (q['status'] ?? 'not_attempted').toString();

    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    switch (status) {
      case 'passed':
        statusColor = const Color(0xFF10B981);
        statusLabel = 'Passed';
        statusIcon = Icons.check_circle;
        break;
      case 'failed':
        statusColor = const Color(0xFFEF4444);
        statusLabel = 'Failed';
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = const Color(0xFFF59E0B);
        statusLabel = 'Pending';
        statusIcon = Icons.schedule;
    }

    final timeLimit = q['time_limit'];
    final totalQuestions = q['total_questions'] ?? q['question_count'] ?? 0;
    final userGrade = q['user_grade'];
    final totalGrade = q['total_grade'];
    final percentage = q['percentage'];

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          TextbookQuizPage.pageName,
          arguments: {'quizId': q['id']},
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.quiz, color: statusColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text((q['title'] ?? '').toString(),
                          style: style14Bold().copyWith(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text((q['chapter_title'] ?? '').toString(),
                          style: style12Regular().copyWith(
                              color: Colors.grey[600], fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 11, color: statusColor),
                      const SizedBox(width: 3),
                      Text(statusLabel,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.help_outline, size: 12, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text('$totalQuestions questions',
                    style: style12Regular().copyWith(
                        color: Colors.grey[600], fontSize: 11)),
                if (timeLimit != null && timeLimit > 0) ...[
                  const SizedBox(width: 14),
                  Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text('$timeLimit min',
                      style: style12Regular().copyWith(
                          color: Colors.grey[600], fontSize: 11)),
                ],
                const Spacer(),
                if (userGrade != null && totalGrade != null)
                  Text('$userGrade/$totalGrade',
                      style: style12Bold().copyWith(
                          color: statusColor, fontSize: 11))
                else if (percentage != null)
                  Text('${((percentage as num).toDouble()).toStringAsFixed(0)}%',
                      style: style12Bold().copyWith(
                          color: statusColor, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.quiz_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('No quizzes found',
                style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
