import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherStudentsPage extends StatefulWidget {
  const TeacherStudentsPage({super.key});

  @override
  State<TeacherStudentsPage> createState() => _TeacherStudentsPageState();
}

class _TeacherStudentsPageState extends State<TeacherStudentsPage> {
  bool isLoading = true;
  List<dynamic> students = [];
  List<dynamic> filteredStudents = [];
  List<dynamic> subjects = [];
  int? selectedSubjectId;
  int? expandedIndex;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadStudents();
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

  Future<void> _loadStudents() async {
    setState(() => isLoading = true);
    try {
      students = await TeacherService.getStudents(subjectId: selectedSubjectId);
      _applySearch(_searchController.text);
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _applySearch(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredStudents = List.from(students);
      } else {
        final q = query.toLowerCase();
        filteredStudents = students.where((s) {
          final name = (s['name'] ?? '').toString().toLowerCase();
          final studentId = (s['student_id'] ?? '').toString().toLowerCase();
          final email = (s['email'] ?? '').toString().toLowerCase();
          final classroom = (s['classroom'] ?? '').toString().toLowerCase();
          return name.contains(q) || studentId.contains(q) || email.contains(q) || classroom.contains(q);
        }).toList();
      }
      expandedIndex = null;
    });
  }

  void _onSubjectChanged(int? subjectId) {
    setState(() {
      selectedSubjectId = subjectId;
    });
    _loadStudents();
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
                    icon: const Icon(Icons.menu, size: 28),
                    onPressed: () => drawerController.showDrawer(),
                  ),
                  Text('My Students', style: style16Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${filteredStudents.length} students', style: style12Bold().copyWith(color: const Color(0xFF2E7D32))),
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
            // Search bar
            if (!isLoading && students.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: _applySearch,
                  decoration: InputDecoration(
                    hintText: 'Search by name, ID, email...',
                    hintStyle: style14Regular().copyWith(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _applySearch('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2E7D32)),
                    ),
                  ),
                ),
              ),
            space(8),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : students.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No students assigned', style: style14Regular().copyWith(color: Colors.grey)),
                            ],
                          ),
                        )
                      : filteredStudents.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.search_off, size: 48, color: Colors.grey[300]),
                                  space(8),
                                  Text('No matching students', style: style14Regular().copyWith(color: Colors.grey)),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadStudents,
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                itemCount: filteredStudents.length,
                                itemBuilder: (context, index) {
                                  final student = filteredStudents[index];
                                  final isExpanded = expandedIndex == index;
                                  final studentId = student['student_id'] ?? 'STU-${student['id'] ?? 0}';
                                  final name = student['name'] ?? 'Student';
                                  final email = (student['email'] ?? '').toString();
                                  final classroom = (student['classroom'] ?? '').toString();
                                  final division = (student['division'] ?? '').toString();
                                  final subject = (student['subject'] ?? '').toString();
                                  final subjectsList = student['subjects'] is List ? (student['subjects'] as List).join(', ') : subject;

                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        expandedIndex = isExpanded ? null : index;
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
                                          color: isExpanded ? const Color(0xFF2E7D32).withOpacity(0.4) : Colors.grey[200]!,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 22,
                                                backgroundColor: bluePrimary().withOpacity(0.1),
                                                child: Text(
                                                  _getInitials(name),
                                                  style: style14Bold().copyWith(color: bluePrimary()),
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(name, style: style14Bold()),
                                                    space(3),
                                                    Row(
                                                      children: [
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                          decoration: BoxDecoration(
                                                            color: bluePrimary().withOpacity(0.1),
                                                            borderRadius: BorderRadius.circular(6),
                                                          ),
                                                          child: Text(
                                                            studentId,
                                                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: bluePrimary()),
                                                          ),
                                                        ),
                                                        if (classroom.isNotEmpty) ...[
                                                          const SizedBox(width: 6),
                                                          Flexible(
                                                            child: Text(
                                                              classroom + (division.isNotEmpty ? ' - $division' : ''),
                                                              style: style12Regular().copyWith(color: Colors.grey[600]),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.ellipsis,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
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
                                          if (isExpanded) ...[
                                            space(12),
                                            const Divider(),
                                            space(8),
                                            _detailRow('Student ID', studentId),
                                            if (email.isNotEmpty)
                                              _detailRow('Email', email),
                                            if (student['username'] != null && student['username'].toString().isNotEmpty)
                                              _detailRow('Username', student['username']),
                                            if (classroom.isNotEmpty)
                                              _detailRow('Classroom', classroom),
                                            if (division.isNotEmpty)
                                              _detailRow('Division', division),
                                            if (subjectsList.isNotEmpty)
                                              _detailRow('Subjects', subjectsList),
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

  String _getInitials(String name) {
    if (name.startsWith('STU-')) return name.substring(4);
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style12Regular().copyWith(color: Colors.grey[600])),
          Flexible(
            child: Text(value, style: style12Bold(), textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
