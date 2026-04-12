import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherStudentEngagementPage extends StatefulWidget {
  const TeacherStudentEngagementPage({super.key});

  @override
  State<TeacherStudentEngagementPage> createState() =>
      _TeacherStudentEngagementPageState();
}

class _TeacherStudentEngagementPageState
    extends State<TeacherStudentEngagementPage> {
  bool isLoading = true;
  List<dynamic> students = [];
  List<dynamic> filteredStudents = [];
  List<dynamic> subjects = [];
  int? selectedSubjectId;
  int? expandedIndex;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadEngagement();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _loadEngagement() async {
    setState(() => isLoading = true);
    try {
      students = await TeacherService.getStudentEngagement(subjectId: selectedSubjectId);
      _applyFilter();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _onSubjectChanged(int? subjectId) {
    setState(() {
      selectedSubjectId = subjectId;
    });
    _loadEngagement();
  }

  void _applyFilter() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      filteredStudents = List.from(students);
    } else {
      filteredStudents = students.where((s) {
        final name = (s['name'] ?? '').toString().toLowerCase();
        return name.contains(query);
      }).toList();
    }
    expandedIndex = null;
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF2E7D32);
      case 'in-progress':
      case 'in_progress':
        return bluePrimary();
      default:
        return Colors.grey;
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'completed':
        return 'Completed';
      case 'in-progress':
      case 'in_progress':
        return 'In Progress';
      default:
        return 'Not Started';
    }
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
              padding: const EdgeInsets.fromLTRB(4, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 24),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text('Student Progress',
                      style: style16Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${filteredStudents.length} students',
                      style: style12Bold()
                          .copyWith(color: const Color(0xFF2E7D32)),
                    ),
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
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                onChanged: (_) {
                  setState(() => _applyFilter());
                },
                decoration: InputDecoration(
                  hintText: 'Search students by name...',
                  hintStyle:
                      style14Regular().copyWith(color: Colors.grey[400]),
                  prefixIcon:
                      Icon(Icons.search, color: Colors.grey[400], size: 22),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear,
                              color: Colors.grey[400], size: 20),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _applyFilter());
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[200]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        BorderSide(color: bluePrimary().withOpacity(0.5)),
                  ),
                ),
              ),
            ),
            space(12),
            // Student list
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredStudents.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.bar_chart_outlined,
                                  size: 64, color: Colors.grey[300]),
                              space(12),
                              Text(
                                _searchController.text.isNotEmpty
                                    ? 'No students match your search'
                                    : 'No student progress data',
                                style: style14Regular()
                                    .copyWith(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadEngagement,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredStudents.length,
                            itemBuilder: (context, index) {
                              final student = filteredStudents[index];
                              final isExpanded = expandedIndex == index;
                              final progressPct =
                                  (student['progress_percentage'] ?? 0)
                                      .toDouble();
                              final totalChapters =
                                  student['total_chapters_viewed'] ?? 0;
                              final completedChapters =
                                  student['completed_chapters'] ?? 0;
                              final progressList =
                                  (student['progress'] as List<dynamic>?) ?? [];

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    expandedIndex =
                                        isExpanded ? null : index;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isExpanded
                                          ? const Color(0xFF2E7D32)
                                              .withOpacity(0.4)
                                          : Colors.grey[200]!,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      // Collapsed row
                                      Row(
                                        children: [
                                          // Circular progress indicator
                                          SizedBox(
                                            width: 44,
                                            height: 44,
                                            child: Stack(
                                              alignment: Alignment.center,
                                              children: [
                                                CircularProgressIndicator(
                                                  value: progressPct / 100,
                                                  strokeWidth: 4,
                                                  backgroundColor:
                                                      Colors.grey[200],
                                                  valueColor:
                                                      AlwaysStoppedAnimation(
                                                    progressPct >= 100
                                                        ? const Color(
                                                            0xFF2E7D32)
                                                        : bluePrimary(),
                                                  ),
                                                ),
                                                Text(
                                                  '${progressPct.toInt()}%',
                                                  style: style12Bold().copyWith(
                                                    fontSize: 10,
                                                    color: Colors.grey[700],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  student['name'] ??
                                                      student['username'] ??
                                                      'Student',
                                                  style: style14Bold(),
                                                ),
                                                space(2),
                                                Text(
                                                  '$completedChapters/$totalChapters chapters',
                                                  style: style12Regular()
                                                      .copyWith(
                                                          color: Colors
                                                              .grey[600]),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Icon(
                                            isExpanded
                                                ? Icons.keyboard_arrow_up
                                                : Icons.keyboard_arrow_down,
                                            color: Colors.grey[400],
                                          ),
                                        ],
                                      ),
                                      // Expanded section
                                      if (isExpanded) ...[
                                        space(12),
                                        const Divider(),
                                        space(8),
                                        if (progressList.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 8),
                                            child: Text(
                                              'No chapter progress yet',
                                              style: style12Regular().copyWith(
                                                  color: Colors.grey),
                                            ),
                                          )
                                        else
                                          ...progressList
                                              .map<Widget>((entry) =>
                                                  _chapterProgressRow(entry))
                                              .toList(),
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

  Widget _chapterProgressRow(Map<String, dynamic> entry) {
    final status = entry['status']?.toString();
    final pct = (entry['percentage'] ?? 0).toDouble();
    final chapterTitle = entry['chapter_title'] ?? 'Chapter';
    final textbookTitle = entry['textbook_title'] ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(chapterTitle, style: style12Bold()),
                    if (textbookTitle.isNotEmpty)
                      Text(
                        textbookTitle,
                        style: style12Regular()
                            .copyWith(color: Colors.grey[500], fontSize: 11),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _statusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _statusLabel(status),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _statusColor(status),
                  ),
                ),
              ),
            ],
          ),
          space(6),
          // Percentage bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 6,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation(_statusColor(status)),
            ),
          ),
        ],
      ),
    );
  }
}
