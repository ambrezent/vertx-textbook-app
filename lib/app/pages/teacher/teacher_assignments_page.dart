import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_assignment_submissions_page.dart';
import 'package:webinar/app/pages/teacher/teacher_create_assignment_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherAssignmentsPage extends StatefulWidget {
  const TeacherAssignmentsPage({super.key});

  @override
  State<TeacherAssignmentsPage> createState() =>
      _TeacherAssignmentsPageState();
}

class _TeacherAssignmentsPageState extends State<TeacherAssignmentsPage> {
  bool isLoading = true;
  List<dynamic> allAssignments = [];
  int? selectedSubjectFilterId;

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() => isLoading = true);
    try {
      allAssignments = await TeacherService.getAssignments();
    } catch (e) {
      debugPrint('Error loading assignments: $e');
    }
    setState(() => isLoading = false);
  }

  List<Map<String, dynamic>> get _subjectTabs {
    final Map<int, Map<String, dynamic>> map = {};
    for (final a in allAssignments) {
      final id = a['subject_id'];
      final name = (a['subject_name'] ?? 'Other').toString();
      if (id == null) continue;
      map.putIfAbsent(id, () => {'id': id, 'name': name, 'count': 0});
      map[id]!['count'] = (map[id]!['count'] as int) + 1;
    }
    return map.values.toList();
  }

  List<dynamic> get _filteredAssignments {
    if (selectedSubjectFilterId == null) return allAssignments;
    return allAssignments
        .where((a) => a['subject_id'] == selectedSubjectFilterId)
        .toList();
  }

  Future<void> _openCreateAssignment() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TeacherCreateAssignmentPage()),
    );
    if (created == true) {
      _loadAssignments();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu, size: 28),
                    onPressed: () => drawerController.showDrawer(),
                  ),
                  const SizedBox(width: 4),
                  Text('My Assignments',
                      style: style18Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _openCreateAssignment,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Create',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (isLoading)
              const Expanded(
                  child: Center(child: CircularProgressIndicator()))
            else if (allAssignments.isEmpty)
              Expanded(child: _emptyState())
            else ...[
              // Subject filter tabs
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    children: [
                      _filterChip(
                        label: 'All (${allAssignments.length})',
                        selected: selectedSubjectFilterId == null,
                        onTap: () =>
                            setState(() => selectedSubjectFilterId = null),
                      ),
                      ..._subjectTabs.map((s) => _filterChip(
                            label: '${s['name']} (${s['count']})',
                            selected: selectedSubjectFilterId == s['id'],
                            onTap: () => setState(() =>
                                selectedSubjectFilterId = s['id'] as int),
                          )),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),

              // List
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadAssignments,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                    itemCount: _filteredAssignments.length,
                    itemBuilder: (context, index) =>
                        _assignmentCard(_filteredAssignments[index]),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  selected ? const Color(0xFF6366F1) : Colors.grey[300]!),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey[700],
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _assignmentCard(dynamic assignment) {
    final title = (assignment['title'] ?? '').toString();
    final description =
        HtmlUtils.stripAndLimit(assignment['description'], maxLength: 90);
    final subjectName = (assignment['subject_name'] ?? '').toString();
    final chapter = (assignment['chapter_title'] ?? '').toString();
    final textbook = (assignment['textbook_title'] ?? '').toString();
    final maxGrade = assignment['max_grade'];
    final passGrade = assignment['pass_grade'];
    final deadline = assignment['deadline'];
    final submissionCount = assignment['submission_count'] ?? 0;

    return Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: style16Bold().copyWith(fontSize: 15),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(description,
                          style: style12Regular()
                              .copyWith(color: Colors.grey[600]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (subjectName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    subjectName,
                    style: const TextStyle(
                      color: Color(0xFF6366F1),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (chapter.isNotEmpty || textbook.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.menu_book, size: 12, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    [chapter, textbook].where((s) => s.isNotEmpty).join(' • '),
                    style: style12Regular()
                        .copyWith(color: Colors.grey[600], fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (maxGrade != null)
                _tag(Icons.star, 'Max $maxGrade', Colors.green),
              if (passGrade != null)
                _tag(Icons.flag, 'Pass $passGrade', Colors.orange),
              _tag(Icons.calendar_today,
                  deadline != null ? _formatDeadline(deadline) : 'No deadline',
                  Colors.red),
              _tag(Icons.groups, '$submissionCount submitted',
                  Colors.purple),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TeacherAssignmentSubmissionsPage(
                      assignmentId: assignment['id'],
                      assignmentTitle: title,
                    ),
                  ),
                ).then((_) => _loadAssignments());
              },
              icon: const Icon(Icons.fact_check_outlined, size: 16),
              label: const Text('View Submissions',
                  style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6366F1),
                side: const BorderSide(color: Color(0xFF6366F1)),
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDeadline(dynamic deadline) {
    if (deadline == null) return 'No deadline';
    try {
      final d = DateTime.parse(deadline.toString());
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return deadline.toString();
    }
  }

  Widget _tag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(text,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color)),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[300]),
          space(12),
          Text('No assignments yet',
              style: style14Regular().copyWith(color: Colors.grey)),
          space(4),
          Text('Tap Create to add one',
              style: style12Regular().copyWith(color: Colors.grey[400])),
        ],
      ),
    );
  }
}
