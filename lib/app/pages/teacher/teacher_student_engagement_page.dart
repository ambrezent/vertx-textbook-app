import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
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
  List<dynamic> allStudents = [];
  List<dynamic> students = [];

  // Filter state
  String selectedClassroom = 'All';
  String selectedDivision = 'All';
  String selectedSubject = 'All';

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
      final engagementData = await TeacherService.getStudentEngagement();
      final studentsData = await TeacherService.getStudents();

      // Build map from students endpoint to enrich engagement items
      final lookup = <int, Map<String, dynamic>>{};
      for (final s in studentsData) {
        final id = s['id'];
        if (id is int) lookup[id] = Map<String, dynamic>.from(s);
      }

      final merged = engagementData.map((e) {
        final meta = lookup[e['id']] ?? {};
        return {
          ...Map<String, dynamic>.from(e),
          'classroom': meta['classroom'] ?? '',
          'division': meta['division'] ?? '',
          'subjects': meta['subjects'] ?? [],
        };
      }).toList();

      setState(() {
        allStudents = merged;
        students = merged;
      });
    } catch (e) {
      debugPrint('Error loading engagement: $e');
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

  // Derived metrics for summary cards
  int get _totalStudents => _filteredStudents.length;
  int get _activeStudents => _filteredStudents
      .where((s) => ((s['total_chapters_viewed'] ?? 0) as num) > 0)
      .length;
  int get _totalCompletedChapters => _filteredStudents.fold<int>(
      0, (sum, s) => sum + (((s['completed_chapters'] ?? 0) as num).toInt()));
  int get _averageProgress {
    if (_filteredStudents.isEmpty) return 0;
    final total = _filteredStudents.fold<double>(
        0, (sum, s) => sum + ((s['progress_percentage'] ?? 0) as num).toDouble());
    return (total / _filteredStudents.length).round();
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
        child: RefreshIndicator(
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, size: 28),
                        onPressed: () => drawerController.showDrawer(),
                      ),
                      const SizedBox(width: 4),
                      Text('Student Engagement',
                          style: style18Bold().copyWith(fontSize: 20)),
                    ],
                  ),
                ),
              ),
              if (isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                SliverToBoxAdapter(child: _filtersCard()),
                SliverToBoxAdapter(child: _summaryRow()),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text('Student Details',
                        style: style16Bold().copyWith(fontSize: 15)),
                  ),
                ),
                if (_filteredStudents.isEmpty)
                  SliverToBoxAdapter(child: _emptyState())
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                            _engagementCard(_filteredStudents[index]),
                        childCount: _filteredStudents.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ],
          ),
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
                  child: _dropdown('Subject', selectedSubject,
                      _subjectOptions,
                      (v) => setState(() => selectedSubject = v ?? 'All'))),
              const SizedBox(width: 8),
              Expanded(
                  child: _dropdown('Classroom', selectedClassroom,
                      _classrooms,
                      (v) => setState(() => selectedClassroom = v ?? 'All'))),
            ],
          ),
          const SizedBox(height: 8),
          _dropdown('Division', selectedDivision, _divisions,
              (v) => setState(() => selectedDivision = v ?? 'All')),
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

  Widget _summaryRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
              child: _summaryCard('$_totalStudents', 'Total Students',
                  const Color(0xFF6366F1))),
          const SizedBox(width: 8),
          Expanded(
              child: _summaryCard('$_activeStudents', 'Active Students',
                  const Color(0xFF10B981))),
          const SizedBox(width: 8),
          Expanded(
              child: _summaryCard('$_totalCompletedChapters',
                  'Chapters Completed', const Color(0xFFF59E0B))),
          const SizedBox(width: 8),
          Expanded(
              child: _summaryCard('$_averageProgress%', 'Avg Progress',
                  const Color(0xFF3B82F6))),
        ],
      ),
    );
  }

  Widget _summaryCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  Widget _engagementCard(dynamic s) {
    final name = (s['name'] ?? '').toString();
    final username = (s['username'] ?? '').toString();
    final classroom = (s['classroom'] ?? '').toString();
    final division = (s['division'] ?? '').toString();
    final subjects = (s['subjects'] ?? []) as List;
    final totalViewed = (s['total_chapters_viewed'] ?? 0) as num;
    final completed = (s['completed_chapters'] ?? 0) as num;
    final progressPct = (s['progress_percentage'] ?? 0) as num;
    final displayName = name.isNotEmpty ? name : (username.isNotEmpty ? username : 'Student');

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
              CircleAvatar(
                radius: 16,
                backgroundColor: _avatarColor(displayName),
                child: Text(
                  displayName.substring(0, displayName.length >= 2 ? 2 : 1).toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(displayName,
                        style: style14Bold(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    if (username.isNotEmpty && username != displayName)
                      Text(username,
                          style: style12Regular()
                              .copyWith(color: Colors.grey[600], fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              _progressPill(progressPct),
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
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _metric(Icons.visibility, '$totalViewed',
                      'Textbooks', const Color(0xFF3B82F6))),
              Expanded(
                  child: _metric(Icons.check_circle, '$completed',
                      'Chapters', const Color(0xFF10B981))),
              Expanded(
                  child: _metric(Icons.trending_up, '${progressPct}%',
                      'Progress', const Color(0xFF8B5CF6))),
            ],
          ),
          if (progressPct > 0) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (progressPct / 100).clamp(0.0, 1.0).toDouble(),
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                    progressPct >= 100
                        ? const Color(0xFF10B981)
                        : const Color(0xFF6366F1)),
                minHeight: 5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metric(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 2),
        Text(value,
            style: style14Bold().copyWith(color: color, fontSize: 13)),
        Text(label,
            style: style12Regular()
                .copyWith(color: Colors.grey[600], fontSize: 10)),
      ],
    );
  }

  Widget _progressPill(num progressPct) {
    final color = progressPct >= 100
        ? const Color(0xFF10B981)
        : (progressPct > 0 ? const Color(0xFF6366F1) : Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('${progressPct.toStringAsFixed(0)}%',
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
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

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.analytics_outlined, size: 64, color: Colors.grey[300]),
            space(12),
            Text('No engagement data',
                style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
