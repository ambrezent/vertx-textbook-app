import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_textbook_detail_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/utils/util.dart';

class TeacherTextbooksPage extends StatefulWidget {
  const TeacherTextbooksPage({super.key});

  @override
  State<TeacherTextbooksPage> createState() => _TeacherTextbooksPageState();
}

class _TeacherTextbooksPageState extends State<TeacherTextbooksPage> {
  bool isLoading = true;
  String? errorMessage;

  // Teacher info + stats
  String teacherName = 'Teacher';
  String schoolName = '';
  String teacherInitial = 'T';
  int totalTextbooks = 0;
  int totalStudents = 0;
  int totalSubjects = 0;
  int totalClasses = 0;

  List<dynamic> classesSubjects = [];
  List<dynamic> textbooks = [];

  // Filter
  int? selectedSubjectFilterId;

  // Chip palette for subject pills
  static const List<Color> _chipPalette = [
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF3B82F6),
    Color(0xFFEF4444),
    Color(0xFF06B6D4),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final data = await TeacherService.getDashboard();
      if (data != null) {
        final teacher = data['teacher'] ?? {};
        final stats = data['stats'] ?? {};
        setState(() {
          teacherName = teacher['name'] ?? 'Teacher';
          schoolName = teacher['school_name'] ?? '';
          teacherInitial = teacherName.isNotEmpty
              ? teacherName.substring(0, 1).toUpperCase()
              : 'T';
          totalTextbooks = stats['total_textbooks'] ?? 0;
          totalStudents = stats['total_students'] ?? 0;
          totalSubjects = stats['total_subjects'] ?? 0;
          totalClasses =
              stats['total_divisions'] ?? stats['total_classes'] ?? 0;
          classesSubjects = data['classes_subjects'] ?? [];
          textbooks = data['assigned_textbooks'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Could not load textbook data';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _subjectTabs {
    final Map<int, Map<String, dynamic>> map = {};
    for (final t in textbooks) {
      final id = t['subject_id'];
      final name = (t['subject_name'] ?? 'Other').toString();
      if (id == null) continue;
      map.putIfAbsent(id, () => {'id': id, 'name': name, 'count': 0});
      map[id]!['count'] = (map[id]!['count'] as int) + 1;
    }
    return map.values.toList();
  }

  List<dynamic> get _filteredTextbooks {
    if (selectedSubjectFilterId == null) return textbooks;
    return textbooks
        .where((t) => t['subject_id'] == selectedSubjectFilterId)
        .toList();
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
              // Top bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, size: 28),
                        onPressed: () => drawerController.showDrawer(),
                      ),
                      const SizedBox(width: 4),
                      Text('Teacher Dashboard',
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
              else if (errorMessage != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline,
                            size: 48, color: Colors.red[300]),
                        space(8),
                        Text(errorMessage!,
                            style:
                                style14Regular().copyWith(color: Colors.red)),
                        space(12),
                        ElevatedButton(
                            onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              else ...[
                SliverToBoxAdapter(child: _teacherInfoCard()),
                SliverToBoxAdapter(child: _statsRow()),
                SliverToBoxAdapter(child: _assignedTextbooksHeader()),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _textbookCard(_filteredTextbooks[index]),
                      childCount: _filteredTextbooks.length,
                    ),
                  ),
                ),
                if (_filteredTextbooks.isEmpty)
                  SliverToBoxAdapter(child: _emptyState()),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ───── Teacher Info Card ─────
  Widget _teacherInfoCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF00BCD4),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  teacherInitial,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teacherName,
                        style: style16Bold().copyWith(fontSize: 18)),
                    if (schoolName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(schoolName,
                          style: style12Regular()
                              .copyWith(color: Colors.grey[600])),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (classesSubjects.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(Icons.groups, size: 18, color: Colors.grey[700]),
                const SizedBox(width: 6),
                Text('My Classes & Subjects', style: style14Bold()),
              ],
            ),
            const SizedBox(height: 10),
            ...classesSubjects.map(_classSubjectCard),
          ],
        ],
      ),
    );
  }

  Widget _classSubjectCard(dynamic cs) {
    final grade = (cs['grade'] ?? '').toString();
    final division = (cs['division'] ?? '').toString();
    final subjects = (cs['subjects'] ?? []) as List;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _tagPill(
                icon: Icons.school,
                label: grade,
                background: const Color(0xFF475569),
              ),
              const SizedBox(width: 6),
              _tagPill(
                icon: Icons.layers,
                label: division,
                background: const Color(0xFF06B6D4),
              ),
            ],
          ),
          if (subjects.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: subjects
                  .asMap()
                  .entries
                  .map<Widget>((entry) => _subjectPill(
                      entry.value.toString(),
                      _chipPalette[entry.key % _chipPalette.length]))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tagPill({
    required IconData icon,
    required String label,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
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
              color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  // ───── Stats Row ─────
  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
              child: _statCard('$totalTextbooks', 'Textbooks', Icons.menu_book,
                  const Color(0xFF8B5CF6))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalStudents', 'Students',
                  Icons.check_circle, const Color(0xFF10B981))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalSubjects', 'Subjects', Icons.science,
                  const Color(0xFF3B82F6))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalClasses', 'Classes', Icons.computer,
                  const Color(0xFFF59E0B))),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(value, style: style18Bold().copyWith(fontSize: 20)),
          const SizedBox(height: 2),
          Text(label,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 11)),
        ],
      ),
    );
  }

  // ───── Assigned Textbooks header + filter chips ─────
  Widget _assignedTextbooksHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.menu_book, size: 20, color: Colors.grey[800]),
              const SizedBox(width: 6),
              Text('Assigned Textbooks',
                  style: style16Bold().copyWith(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              children: [
                _filterChip(
                  label: 'All (${textbooks.length})',
                  selected: selectedSubjectFilterId == null,
                  onTap: () => setState(() => selectedSubjectFilterId = null),
                ),
                ..._subjectTabs.map((s) => _filterChip(
                      label: '${s['name']} (${s['count']})',
                      selected: selectedSubjectFilterId == s['id'],
                      onTap: () => setState(
                          () => selectedSubjectFilterId = s['id'] as int),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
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

  // ───── Textbook Card ─────
  Widget _textbookCard(dynamic tb) {
    return GestureDetector(
      onTap: () {
        nextRoute(TeacherTextbookDetailPage.pageName, arguments: {
          'textbookId': tb['id'],
          'title': tb['title'] ?? 'Textbook',
        });
      },
      child: Container(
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
                  child: Text(
                    tb['title'] ?? '',
                    style: style16Bold().copyWith(fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if ((tb['subject_name'] ?? '').toString().isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tb['subject_name'],
                      style: const TextStyle(
                        color: Color(0xFF6366F1),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            if ((tb['description'] ?? '').toString().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                HtmlUtils.stripAndLimit(tb['description'], maxLength: 120),
                style: style12Regular().copyWith(color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.list_alt, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${tb['chapters_count'] ?? 0} chapters',
                    style:
                        style12Regular().copyWith(color: Colors.grey[700])),
                const SizedBox(width: 14),
                Icon(Icons.videocam_outlined,
                    size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text('${tb['media_count'] ?? 0} media',
                    style:
                        style12Regular().copyWith(color: Colors.grey[700])),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.visibility, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text('View',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book, size: 64, color: Colors.grey[300]),
            space(12),
            Text('No textbooks found for this subject',
                style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
