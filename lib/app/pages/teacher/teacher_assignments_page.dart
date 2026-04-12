import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_assignment_submissions_page.dart';
import 'package:webinar/app/pages/teacher/teacher_create_assignment_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherAssignmentsPage extends StatefulWidget {
  const TeacherAssignmentsPage({super.key});

  @override
  State<TeacherAssignmentsPage> createState() => _TeacherAssignmentsPageState();
}

class _TeacherAssignmentsPageState extends State<TeacherAssignmentsPage> {
  bool isLoading = true;
  List<dynamic> allAssignments = [];
  List<dynamic> assignments = [];
  List<dynamic> subjects = [];
  int? selectedSubjectId;
  int? expandedIndex;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadAssignments();
  }

  Future<void> _loadSubjects() async {
    try {
      final dashData = await TeacherService.getDashboard();
      if (dashData != null && dashData['subjects'] != null) {
        setState(() {
          subjects = List<dynamic>.from(dashData['subjects']);
        });
      }
    } catch (e) {
      print('Error loading subjects: $e');
    }
  }

  Future<void> _loadAssignments() async {
    setState(() => isLoading = true);
    try {
      allAssignments = await TeacherService.getAssignments();
      _applySubjectFilter();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _applySubjectFilter() {
    if (selectedSubjectId == null) {
      assignments = List.from(allAssignments);
    } else {
      assignments = allAssignments.where((a) => a['subject_id'] == selectedSubjectId).toList();
    }
    expandedIndex = null;
  }

  void _onSubjectChanged(int? subjectId) {
    setState(() {
      selectedSubjectId = subjectId;
      _applySubjectFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TeacherCreateAssignmentPage()),
          );
          if (result == true) _loadAssignments();
        },
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, size: 28),
                    onPressed: () => drawerController.showDrawer(),
                  ),
                  Text('My Assignments', style: style16Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${assignments.length} total', style: style12Bold().copyWith(color: Colors.purple)),
                  ),
                ],
              ),
            ),
            // Subject filter
            if (subjects.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      value: selectedSubjectId,
                      isExpanded: true,
                      hint: const Text('All Subjects'),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('All Subjects'),
                        ),
                        ...subjects.map((s) => DropdownMenuItem<int?>(
                          value: s['id'] as int,
                          child: Text(s['name'] ?? 'Unknown'),
                        )),
                      ],
                      onChanged: _onSubjectChanged,
                    ),
                  ),
                ),
              ),
            space(12),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : assignments.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No assignments found', style: style14Regular().copyWith(color: Colors.grey)),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadAssignments,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: assignments.length,
                            itemBuilder: (context, index) {
                              final assignment = assignments[index];
                              final hasDeadline = assignment['deadline'] != null;
                              final isExpanded = expandedIndex == index;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    expandedIndex = isExpanded ? null : index;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isExpanded ? Colors.purple.withOpacity(0.4) : Colors.grey[200]!,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.purple.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(Icons.assignment, color: Colors.purple, size: 22),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(assignment['title'] ?? '', style: style14Bold()),
                                                space(2),
                                                Text(
                                                  '${assignment['chapter_title'] ?? ''} - ${assignment['textbook_title'] ?? ''}',
                                                  style: style12Regular().copyWith(color: Colors.grey[600]),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                            color: Colors.grey[400],
                                          ),
                                        ],
                                      ),
                                      space(12),
                                      Row(
                                        children: [
                                          _infoChip(Icons.grade, 'Max: ${assignment['max_grade'] ?? 0}'),
                                          const SizedBox(width: 12),
                                          _infoChip(Icons.check_circle_outline, 'Pass: ${assignment['pass_grade'] ?? 0}'),
                                          const SizedBox(width: 12),
                                          _infoChip(Icons.upload_file, '${assignment['submission_count'] ?? 0} submitted'),
                                        ],
                                      ),
                                      if (hasDeadline) ...[
                                        space(8),
                                        Row(
                                          children: [
                                            Icon(Icons.calendar_today, size: 14, color: Colors.red[400]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Deadline: ${assignment['deadline']}',
                                              style: style12Regular().copyWith(color: Colors.red[400]),
                                            ),
                                          ],
                                        ),
                                      ],
                                      // Expanded details
                                      if (isExpanded) ...[
                                        space(12),
                                        const Divider(),
                                        space(8),
                                        _detailRow('Status', assignment['status'] ?? 'active'),
                                        _detailRow('Max Attempts', assignment['attempts'] != null ? '${assignment['attempts']}' : 'Unlimited'),
                                        _detailRow('Total Submissions', '${assignment['submission_count'] ?? 0}'),
                                        _detailRow('Created', assignment['created_at'] ?? ''),
                                        if (assignment['description'] != null && assignment['description'].toString().isNotEmpty) ...[
                                          space(8),
                                          Text('Description:', style: style12Bold()),
                                          space(4),
                                          Text(
                                            assignment['description'],
                                            style: style12Regular().copyWith(color: Colors.grey[700]),
                                          ),
                                        ],
                                        space(12),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => TeacherAssignmentSubmissionsPage(
                                                    assignmentId: assignment['id'],
                                                    assignmentTitle: assignment['title'] ?? 'Assignment',
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.grading, size: 18),
                                            label: Text('View Submissions (${assignment['submission_count'] ?? 0})'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.purple,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                              padding: const EdgeInsets.symmetric(vertical: 10),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style12Regular().copyWith(color: Colors.grey[600])),
          Text(value, style: style12Bold()),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.grey[500]),
        const SizedBox(width: 4),
        Flexible(
          child: Text(text, style: style12Regular().copyWith(color: Colors.grey[600]), overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
