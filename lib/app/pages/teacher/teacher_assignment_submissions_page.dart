import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherAssignmentSubmissionsPage extends StatefulWidget {
  final int assignmentId;
  final String assignmentTitle;

  const TeacherAssignmentSubmissionsPage({
    super.key,
    required this.assignmentId,
    required this.assignmentTitle,
  });

  @override
  State<TeacherAssignmentSubmissionsPage> createState() =>
      _TeacherAssignmentSubmissionsPageState();
}

class _TeacherAssignmentSubmissionsPageState
    extends State<TeacherAssignmentSubmissionsPage> {
  bool isLoading = true;
  Map<String, dynamic>? assignmentData;
  List<dynamic> submissions = [];
  Map<String, dynamic> summary = {};

  @override
  void initState() {
    super.initState();
    _loadSubmissions();
  }

  Future<void> _loadSubmissions() async {
    setState(() => isLoading = true);
    try {
      final data =
          await TeacherService.getAssignmentSubmissions(widget.assignmentId);
      if (data != null) {
        assignmentData = data['assignment'];
        submissions = data['submissions'] ?? [];
        summary = data['summary'] ?? {};
      }
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _showGradeBottomSheet(Map<String, dynamic> submission) {
    final gradeController = TextEditingController();
    final feedbackController = TextEditingController();
    final maxGrade = assignmentData?['max_grade'] ?? submission['max_grade'] ?? 100;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  space(16),
                  Text(
                    'Grade Submission',
                    style: style16Bold().copyWith(fontSize: 18),
                  ),
                  space(4),
                  Text(
                    submission['student_name'] ?? '',
                    style: style14Regular().copyWith(color: Colors.grey[600]),
                  ),
                  space(20),
                  Text('Grade (max: $maxGrade)', style: style12Bold()),
                  space(8),
                  TextField(
                    controller: gradeController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: 'Enter grade',
                      hintStyle:
                          style14Regular().copyWith(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.purple),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                  ),
                  space(16),
                  Text('Feedback', style: style12Bold()),
                  space(8),
                  TextField(
                    controller: feedbackController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Enter feedback (optional)',
                      hintStyle:
                          style14Regular().copyWith(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.purple),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                    ),
                  ),
                  space(20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final gradeText = gradeController.text.trim();
                              if (gradeText.isEmpty) return;

                              final grade = double.tryParse(gradeText);
                              if (grade == null ||
                                  grade < 0 ||
                                  grade > (maxGrade is int
                                      ? maxGrade.toDouble()
                                      : maxGrade)) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Please enter a valid grade (0-$maxGrade)'),
                                  ),
                                );
                                return;
                              }

                              setSheetState(() => isSubmitting = true);

                              final feedback =
                                  feedbackController.text.trim().isEmpty
                                      ? null
                                      : feedbackController.text.trim();

                              final success =
                                  await TeacherService.gradeSubmission(
                                submission['id'],
                                grade: grade,
                                feedback: feedback,
                              );

                              setSheetState(() => isSubmitting = false);

                              if (success && ctx.mounted) {
                                Navigator.pop(ctx);
                                _loadSubmissions();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Submit Grade',
                              style: style14Bold().copyWith(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Submissions',
                      style: style16Bold().copyWith(fontSize: 20),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            space(12),

            // Summary chips
            if (!isLoading && summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _summaryChip(
                      'Total: ${summary['total'] ?? 0}',
                      Colors.purple,
                    ),
                    const SizedBox(width: 10),
                    _summaryChip(
                      'Graded: ${summary['graded'] ?? 0}',
                      Colors.green,
                    ),
                    const SizedBox(width: 10),
                    _summaryChip(
                      'Pending: ${summary['pending'] ?? 0}',
                      Colors.orange,
                    ),
                  ],
                ),
              ),

            if (!isLoading && summary.isNotEmpty) space(12),

            // Submissions list
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : submissions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox_outlined,
                                  size: 64, color: Colors.grey[300]),
                              space(12),
                              Text(
                                'No submissions yet',
                                style: style14Regular()
                                    .copyWith(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadSubmissions,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: submissions.length,
                            itemBuilder: (context, index) {
                              final sub = submissions[index];
                              return _buildSubmissionCard(sub);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmissionCard(Map<String, dynamic> sub) {
    final status = (sub['status'] ?? '').toString().toLowerCase();
    final isGraded = status == 'graded';
    final statusColor = isGraded ? Colors.green : Colors.orange;
    final statusLabel =
        isGraded ? 'Graded' : (status.isEmpty ? 'Pending' : status[0].toUpperCase() + status.substring(1));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Student info + status badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    const Icon(Icons.person, color: Colors.purple, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sub['student_name'] ?? '', style: style14Bold()),
                    space(2),
                    Text(
                      sub['student_username'] ?? '',
                      style:
                          style12Regular().copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: style12Bold().copyWith(color: statusColor),
                ),
              ),
            ],
          ),

          // Grade if graded
          if (isGraded && sub['grade'] != null) ...[
            space(10),
            Row(
              children: [
                Icon(Icons.grade, size: 16, color: Colors.green[600]),
                const SizedBox(width: 4),
                Text(
                  'Grade: ${sub['grade']}/${sub['max_grade'] ?? assignmentData?['max_grade'] ?? ''}',
                  style: style12Bold().copyWith(color: Colors.green[700]),
                ),
              ],
            ),
          ],

          // Description
          if (sub['description'] != null &&
              sub['description'].toString().isNotEmpty) ...[
            space(8),
            Text(
              sub['description'],
              style: style12Regular().copyWith(color: Colors.grey[700]),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          // Teacher feedback
          if (isGraded &&
              sub['teacher_feedback'] != null &&
              sub['teacher_feedback'].toString().isNotEmpty) ...[
            space(8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.comment, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    sub['teacher_feedback'],
                    style:
                        style12Regular().copyWith(color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],

          // Grade button
          if (!isGraded) ...[
            space(12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showGradeBottomSheet(sub),
                icon: const Icon(Icons.grading, size: 18),
                label: Text('Grade', style: style12Bold()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple,
                  side: const BorderSide(color: Colors.purple),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _summaryChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: style12Bold().copyWith(color: color),
      ),
    );
  }
}
