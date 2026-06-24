import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/html_utils.dart';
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
    final passGrade = assignmentData?['pass_grade'] ?? 0;
    String selectedStatus = submission['status'] == 'submitted' ? 'passed' : (submission['status'] ?? 'passed');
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
                    onChanged: (value) {
                      final grade = double.tryParse(value);
                      if (grade != null) {
                        final passThreshold = passGrade is int ? passGrade.toDouble() : (passGrade as double);
                        setSheetState(() {
                          selectedStatus = grade >= passThreshold ? 'passed' : 'failed';
                        });
                      }
                    },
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
                  Text('Status', style: style12Bold()),
                  space(8),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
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
                    items: const [
                      DropdownMenuItem(value: 'passed', child: Text('Pass')),
                      DropdownMenuItem(value: 'failed', child: Text('Fail')),
                      DropdownMenuItem(value: 'resubmit', child: Text('Resubmit')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setSheetState(() => selectedStatus = value);
                      }
                    },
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
                                status: selectedStatus,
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
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _summaryChip(
                      'Total: ${summary['total'] ?? 0}',
                      Colors.purple,
                    ),
                    _summaryChip(
                      'Passed: ${summary['passed'] ?? 0}',
                      Colors.green,
                    ),
                    _summaryChip(
                      'Failed: ${summary['failed'] ?? 0}',
                      Colors.red,
                    ),
                    _summaryChip(
                      'Resubmit: ${summary['resubmit'] ?? 0}',
                      Colors.orange,
                    ),
                    _summaryChip(
                      'Pending: ${summary['pending'] ?? 0}',
                      Colors.blue,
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
                          child: _buildSectionedList(),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  /// Splits submissions into "Not Graded" (awaiting teacher review) and
  /// "Graded" (passed/failed/resubmit) sections, matching the web panel.
  Widget _buildSectionedList() {
    bool isGradedStatus(String s) =>
        s == 'passed' || s == 'failed' || s == 'resubmit';

    final notGraded = submissions.where((s) {
      final st = (s['status'] ?? '').toString().toLowerCase();
      return !isGradedStatus(st);
    }).toList();

    final graded = submissions.where((s) {
      final st = (s['status'] ?? '').toString().toLowerCase();
      return isGradedStatus(st);
    }).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        if (notGraded.isNotEmpty) ...[
          _buildSectionHeader(
            icon: Icons.access_time,
            label: 'Not Graded',
            count: notGraded.length,
            color: Colors.blue,
          ),
          ...notGraded.map((s) => _buildSubmissionCard(s as Map<String, dynamic>)),
          const SizedBox(height: 8),
        ],
        if (graded.isNotEmpty) ...[
          _buildSectionHeader(
            icon: Icons.check_circle,
            label: 'Graded',
            count: graded.length,
            color: Colors.green,
          ),
          ...graded.map((s) => _buildSubmissionCard(s as Map<String, dynamic>)),
        ],
      ],
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(label, style: style14Bold().copyWith(color: color)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: style12Bold().copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionCard(Map<String, dynamic> sub) {
    final status = (sub['status'] ?? '').toString().toLowerCase();
    final bool isGraded = status == 'passed' || status == 'failed' || status == 'resubmit';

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
      case 'resubmit':
        statusColor = Colors.orange;
        statusLabel = 'Resubmit';
        statusIcon = Icons.replay;
        break;
      case 'submitted':
      default:
        statusColor = Colors.blue;
        statusLabel = status == 'submitted' ? 'Submitted' : 'Pending';
        statusIcon = Icons.access_time;
        break;
    }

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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      statusLabel,
                      style: style12Bold().copyWith(color: statusColor),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Grade if graded
          if (isGraded && sub['grade'] != null) ...[
            space(10),
            Row(
              children: [
                Icon(Icons.grade, size: 16, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  'Grade: ${sub['grade']}/${sub['max_grade'] ?? assignmentData?['max_grade'] ?? ''}',
                  style: style12Bold().copyWith(color: statusColor),
                ),
              ],
            ),
          ],

          // Description
          if (sub['description'] != null &&
              sub['description'].toString().isNotEmpty) ...[
            space(8),
            Text(
              HtmlUtils.stripTags(sub['description']),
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

          // Grade / Update button
          if (status == 'submitted') ...[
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
          ] else if (isGraded) ...[
            space(12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showGradeBottomSheet(sub),
                icon: const Icon(Icons.edit, size: 18),
                label: Text('Update', style: style12Bold()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey[700],
                  side: BorderSide(color: Colors.grey[400]!),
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
