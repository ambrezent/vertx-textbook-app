import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherQuizResultsPage extends StatefulWidget {
  final int quizId;
  final String quizTitle;

  const TeacherQuizResultsPage({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  State<TeacherQuizResultsPage> createState() => _TeacherQuizResultsPageState();
}

class _TeacherQuizResultsPageState extends State<TeacherQuizResultsPage> {
  bool isLoading = true;
  Map<String, dynamic> quizInfo = {};
  List<dynamic> results = [];
  Map<String, dynamic> summary = {};

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    setState(() => isLoading = true);
    try {
      final data = await TeacherService.getQuizResults(widget.quizId);
      if (data != null) {
        quizInfo = data['quiz'] ?? {};
        results = data['results'] ?? [];
        summary = data['summary'] ?? {};
      }
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            space(16),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadResults,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              _buildSummarySection(),
                              space(16),
                              ...results.map((r) => _buildResultCard(r)),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 28),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              'Quiz Results',
              style: style16Bold().copyWith(fontSize: 20),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
          space(12),
          Text(
            'No results yet',
            style: style14Regular().copyWith(color: Colors.grey),
          ),
          space(4),
          Text(
            'No students have attempted this quiz',
            style: style12Regular().copyWith(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Row(
      children: [
        _buildStatCard(
          'Attempts',
          '${summary['total_attempts'] ?? 0}',
          Colors.blue,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          'Passed',
          '${summary['passed'] ?? 0}',
          Colors.green,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          'Failed',
          '${summary['failed'] ?? 0}',
          Colors.red,
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          'Average',
          '${summary['average_score'] ?? 0}%',
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: style16Bold().copyWith(color: color, fontSize: 18),
            ),
            space(4),
            Text(
              label,
              style: style12Regular().copyWith(color: color.withOpacity(0.8)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(dynamic result) {
    final bool passed = result['status'] == 'passed';
    final String name = result['student_name'] ?? '';
    final userGrade = result['user_grade'] ?? 0;
    final totalMarks = result['total_marks'] ?? 0;
    final percentage = result['percentage'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (passed ? Colors.green : Colors.red).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              passed ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: passed ? Colors.green : Colors.red,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: style14Bold()),
                space(4),
                Row(
                  children: [
                    Text(
                      'Score: $userGrade/$totalMarks',
                      style: style12Regular().copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$percentage%',
                      style: style12Bold().copyWith(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (passed ? Colors.green : Colors.red).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              passed ? 'Passed' : 'Failed',
              style: style12Bold().copyWith(
                color: passed ? Colors.green[700] : Colors.red[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
