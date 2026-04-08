import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TextbookAssignmentsPage extends StatefulWidget {
  const TextbookAssignmentsPage({super.key});

  @override
  State<TextbookAssignmentsPage> createState() => _TextbookAssignmentsPageState();
}

class _TextbookAssignmentsPageState extends State<TextbookAssignmentsPage> {
  bool isLoading = true;
  List<dynamic> assignments = [];
  Map<String, dynamic> grouped = {};
  int totalCount = 0;
  int pendingCount = 0;
  int submittedCount = 0;
  int gradedCount = 0;
  String selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() => isLoading = true);
    try {
      final data = await TextbookService.getStudentAssignments();

      if (data != null) {
        setState(() {
          assignments = data['assignments'] ?? [];
          grouped = Map<String, dynamic>.from(data['grouped'] ?? {});
          totalCount = data['total'] ?? 0;
          pendingCount = data['pending'] ?? 0;
          submittedCount = data['submitted'] ?? 0;
          gradedCount = data['graded'] ?? 0;
        });
      }
    } catch (e) {
      debugPrint('Error loading assignments: $e');
    }
    setState(() => isLoading = false);
  }

  List<dynamic> get filteredAssignments {
    if (selectedFilter == 'all') return assignments;
    return assignments.where((a) => a['submission_status'] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with back button
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      // Go back to dashboard via provider
                      final provider = Provider.of<TextbookPageProvider>(context, listen: false);
                      provider.goToDashboard();
                    },
                  ),
                  Text(
                    'My Assignments',
                    style: style16Bold().copyWith(fontSize: 22),
                  ),
                ],
              ),
            ),

            space(16),

            // Stats row
            if (!isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _buildStatChip('All', totalCount, selectedFilter == 'all', () {
                      setState(() => selectedFilter = 'all');
                    }),
                    space(0, width: 8),
                    _buildStatChip('Pending', pendingCount, selectedFilter == 'not_submitted', () {
                      setState(() => selectedFilter = 'not_submitted');
                    }),
                    space(0, width: 8),
                    _buildStatChip('Submitted', submittedCount, selectedFilter == 'submitted', () {
                      setState(() => selectedFilter = 'submitted');
                    }),
                    space(0, width: 8),
                    _buildStatChip('Graded', gradedCount, selectedFilter == 'graded', () {
                      setState(() => selectedFilter = 'graded');
                    }),
                  ],
                ),
              ),

            space(16),

            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredAssignments.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadAssignments,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: filteredAssignments.length,
                            itemBuilder: (context, index) {
                              return _buildAssignmentCard(filteredAssignments[index]);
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
          Icon(Icons.assignment_outlined, size: 64, color: greyE7),
          space(12),
          Text('No assignments found', style: style14Regular().copyWith(color: greyB2)),
        ],
      ),
    );
  }

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    final status = assignment['submission_status'] ?? 'not_submitted';
    final isExpired = assignment['is_expired'] == true;

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (status) {
      case 'graded':
        statusColor = Colors.green;
        statusLabel = 'Graded';
        statusIcon = Icons.check_circle;
        break;
      case 'submitted':
        statusColor = Colors.blue;
        statusLabel = 'Submitted';
        statusIcon = Icons.upload_file;
        break;
      case 'returned':
        statusColor = Colors.orange;
        statusLabel = 'Returned';
        statusIcon = Icons.replay;
        break;
      default:
        statusColor = isExpired ? Colors.red : Colors.grey;
        statusLabel = isExpired ? 'Expired' : 'Pending';
        statusIcon = isExpired ? Icons.timer_off : Icons.pending_actions;
    }

    return GestureDetector(
      onTap: () {
        // Navigate to assignment detail
        nextRoute('/chapter_content', arguments: {
          'textbookId': assignment['textbook_id'],
          'chapterId': assignment['chapter_id'],
          'chapterTitle': assignment['chapter_title'],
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
            // Title and status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.assignment, color: statusColor, size: 22),
                ),
                space(0, width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assignment['title'] ?? '',
                        style: style14Bold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      space(2),
                      Text(
                        assignment['chapter_title'] ?? '',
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

            // Subject > Textbook breadcrumb
            Row(
              children: [
                Icon(Icons.menu_book, size: 14, color: greyB2),
                space(0, width: 6),
                Expanded(
                  child: Text(
                    '${assignment['subject_title']} > ${assignment['textbook_title']}',
                    style: style12Regular().copyWith(color: greyB2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            space(8),

            // Bottom row: deadline + grade
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: greyB2),
                space(0, width: 4),
                Text(
                  assignment['formatted_deadline'] ?? 'No deadline',
                  style: style12Regular().copyWith(
                    color: isExpired ? Colors.red : greyB2,
                  ),
                ),
                const Spacer(),
                if (assignment['grade'] != null) ...[
                  Text(
                    'Grade: ${assignment['grade']}/${assignment['max_grade']}',
                    style: style12Bold().copyWith(
                      color: (assignment['grade'] >= (assignment['pass_grade'] ?? 0))
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ] else ...[
                  Text(
                    'Max: ${assignment['max_grade']}',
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
