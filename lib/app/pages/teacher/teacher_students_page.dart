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
  List<dynamic> allStudents = [];

  String selectedClassroom = 'All';
  String selectedDivision = 'All';
  String selectedSubject = 'All';

  // Deterministic avatar/chip palette
  static const List<Color> _palette = [
    Color(0xFF6366F1),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    try {
      allStudents = await TeacherService.getStudents();
    } catch (e) {
      debugPrint('Error loading students: $e');
    }
    setState(() => isLoading = false);
  }

  List<String> _optionsFor(String field) {
    final set = <String>{};
    for (final s in allStudents) {
      final value = (s[field] ?? '').toString();
      if (value.isNotEmpty) set.add(value);
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  List<String> get _classrooms => _optionsFor('classroom');
  List<String> get _divisions => _optionsFor('division');

  List<String> get _subjectOptions {
    final set = <String>{};
    for (final s in allStudents) {
      final subjects = (s['subjects'] ?? []) as List;
      for (final sub in subjects) {
        final str = sub.toString();
        if (str.isNotEmpty) set.add(str);
      }
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  List<dynamic> get _filteredStudents {
    return allStudents.where((s) {
      if (selectedClassroom != 'All' &&
          (s['classroom'] ?? '').toString() != selectedClassroom) return false;
      if (selectedDivision != 'All' &&
          (s['division'] ?? '').toString() != selectedDivision) return false;
      if (selectedSubject != 'All') {
        final subjects = (s['subjects'] ?? []) as List;
        if (!subjects.map((e) => e.toString()).contains(selectedSubject)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      selectedClassroom = 'All';
      selectedDivision = 'All';
      selectedSubject = 'All';
    });
  }

  Color _avatarColor(String key) {
    if (key.isEmpty) return _palette[0];
    final hash = key.codeUnits.fold<int>(0, (a, b) => a + b);
    return _palette[hash % _palette.length];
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
                  Text('My Students',
                      style: style18Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${_filteredStudents.length} Students',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),

            if (isLoading)
              const Expanded(
                  child: Center(child: CircularProgressIndicator()))
            else if (allStudents.isEmpty)
              Expanded(child: _emptyState())
            else ...[
              _filtersCard(),
              const SizedBox(height: 4),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: _filteredStudents.isEmpty
                      ? ListView(children: [_emptyState()])
                      : ListView.builder(
                          padding:
                              const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: _filteredStudents.length,
                          itemBuilder: (context, index) {
                            final s = _filteredStudents[index];
                            return _studentCard(index + 1, s);
                          },
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filtersCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                  child: _dropdown(
                      'Classroom', selectedClassroom, _classrooms,
                      (v) => setState(() => selectedClassroom = v ?? 'All'))),
              const SizedBox(width: 8),
              Expanded(
                  child: _dropdown('Division', selectedDivision, _divisions,
                      (v) => setState(() => selectedDivision = v ?? 'All'))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: _dropdown(
                      'Subject', selectedSubject, _subjectOptions,
                      (v) => setState(() => selectedSubject = v ?? 'All'))),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _clearFilters,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.clear, size: 14, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text('Clear',
                          style: style12Bold()
                              .copyWith(color: Colors.grey[700])),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : 'All',
          isExpanded: true,
          isDense: true,
          icon: const Icon(Icons.arrow_drop_down, size: 20),
          style: style12Regular().copyWith(color: Colors.black),
          hint: Text(label,
              style: style12Regular().copyWith(color: Colors.grey)),
          items: options
              .map((o) => DropdownMenuItem(
                    value: o,
                    child: Text(o == 'All' ? 'All ${label}s' : o,
                        overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _studentCard(int index, dynamic s) {
    final username = (s['username'] ?? s['name'] ?? '').toString();
    final classroom = (s['classroom'] ?? '').toString();
    final division = (s['division'] ?? '').toString();
    final subjects = (s['subjects'] ?? []) as List;
    final progress = s['progress'];
    final progressLabel = progress == null
        ? 'No Progress'
        : (progress is num ? '${progress.toStringAsFixed(0)}%' : '$progress');
    final avatarColor = _avatarColor(username);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Text('$index',
                    style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6366F1),
                        fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              CircleAvatar(
                radius: 16,
                backgroundColor: avatarColor,
                child: Text(
                  username.isNotEmpty
                      ? username.substring(0, 2).toUpperCase()
                      : '?',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(username,
                    style: style14Bold(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              _progressBadge(
                  progressLabel, progress == null ? Colors.grey : const Color(0xFF10B981)),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (classroom.isNotEmpty)
                _tagPill(Icons.school, classroom, const Color(0xFF475569)),
              if (division.isNotEmpty)
                _tagPill(Icons.layers, division, const Color(0xFF06B6D4)),
              ...subjects.asMap().entries.map((entry) => _subjectPill(
                  entry.value.toString(),
                  _palette[entry.key % _palette.length])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tagPill(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _subjectPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Widget _progressBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[300]),
            space(12),
            Text('No students found',
                style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
