import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_textbook_detail_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/constants.dart';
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
  List<dynamic> textbooks = [];
  Map<String, List<dynamic>> groupedBySubject = {};

  // Drill-down state
  String? selectedSubject;
  Map<String, dynamic>? selectedTextbook;
  List<dynamic> selectedTextbookChapters = [];
  bool isLoadingChapters = false;

  @override
  void initState() {
    super.initState();
    _loadTextbooks();
  }

  Future<void> _loadTextbooks() async {
    setState(() => isLoading = true);
    try {
      textbooks = await TeacherService.getTextbooks();
      _groupBySubject();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _groupBySubject() {
    groupedBySubject = {};
    for (final tb in textbooks) {
      final subjectName = (tb['subject_name'] ?? 'Other').toString();
      groupedBySubject.putIfAbsent(subjectName, () => []);
      groupedBySubject[subjectName]!.add(tb);
    }
  }

  void _selectSubject(String subject) {
    setState(() {
      selectedSubject = subject;
      selectedTextbook = null;
      selectedTextbookChapters = [];
    });
  }

  Future<void> _selectTextbook(Map<String, dynamic> tb) async {
    setState(() {
      selectedTextbook = tb;
      isLoadingChapters = true;
      selectedTextbookChapters = [];
    });

    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson(
        '${Constants.baseUrl}textbook/teacher/textbooks/${tb['id']}/detail',
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null && data['data']['chapters'] != null) {
          setState(() {
            selectedTextbookChapters = data['data']['chapters'];
          });
        }
      }
    } catch (e) {
      print('Error loading chapters: $e');
    }
    setState(() => isLoadingChapters = false);
  }

  void _goBack() {
    setState(() {
      if (selectedTextbook != null) {
        selectedTextbook = null;
        selectedTextbookChapters = [];
      } else if (selectedSubject != null) {
        selectedSubject = null;
      }
    });
  }

  Color _subjectColor(int index) {
    final colors = [
      const Color(0xFF1565C0),
      const Color(0xFF2E7D32),
      const Color(0xFF6A1B9A),
      const Color(0xFFE65100),
      const Color(0xFF00838F),
      const Color(0xFFC62828),
      const Color(0xFF4527A0),
      const Color(0xFF00695C),
    ];
    return colors[index % colors.length];
  }

  IconData _subjectIcon(int index) {
    final icons = [
      Icons.science,
      Icons.calculate,
      Icons.language,
      Icons.public,
      Icons.palette,
      Icons.computer,
      Icons.music_note,
      Icons.sports_soccer,
    ];
    return icons[index % icons.length];
  }

  String get _currentTitle {
    if (selectedTextbook != null) return selectedTextbook!['title'] ?? 'Chapters';
    if (selectedSubject != null) return selectedSubject!;
    return 'My Textbooks';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  if (selectedSubject == null)
                    IconButton(
                      icon: const Icon(Icons.menu, size: 28),
                      onPressed: () => drawerController.showDrawer(),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 24),
                      onPressed: _goBack,
                    ),
                  Expanded(
                    child: Text(
                      _currentTitle,
                      style: style16Bold().copyWith(fontSize: 20),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (selectedSubject == null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: bluePrimary().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${groupedBySubject.length} ${groupedBySubject.length == 1 ? 'subject' : 'subjects'}',
                        style: style12Bold().copyWith(color: bluePrimary()),
                      ),
                    ),
                ],
              ),
            ),

            // Breadcrumb
            if (selectedSubject != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        selectedSubject = null;
                        selectedTextbook = null;
                        selectedTextbookChapters = [];
                      }),
                      child: Text('Subjects', style: style12Regular().copyWith(color: bluePrimary())),
                    ),
                    if (selectedSubject != null) ...[
                      Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
                      GestureDetector(
                        onTap: () {
                          if (selectedTextbook != null) {
                            setState(() {
                              selectedTextbook = null;
                              selectedTextbookChapters = [];
                            });
                          }
                        },
                        child: Text(
                          selectedSubject!,
                          style: style12Regular().copyWith(
                            color: selectedTextbook != null ? bluePrimary() : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                    if (selectedTextbook != null) ...[
                      Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
                      Flexible(
                        child: Text(
                          selectedTextbook!['title'] ?? '',
                          style: style12Regular().copyWith(color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

            space(12),

            // Content
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : textbooks.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.menu_book, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No textbooks assigned', style: style14Regular().copyWith(color: Colors.grey)),
                            ],
                          ),
                        )
                      : selectedTextbook != null
                          ? _buildChaptersList()
                          : selectedSubject != null
                              ? _buildTextbooksList()
                              : _buildSubjectsList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Level 1: Show subjects as cards
  Widget _buildSubjectsList() {
    final subjects = groupedBySubject.keys.toList();
    return RefreshIndicator(
      onRefresh: _loadTextbooks,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: subjects.length,
        itemBuilder: (context, index) {
          final subject = subjects[index];
          final subjectTextbooks = groupedBySubject[subject]!;
          final color = _subjectColor(index);
          final icon = _subjectIcon(index);
          final totalChapters = subjectTextbooks.fold<int>(
            0, (sum, tb) => sum + ((tb['chapters_count'] ?? 0) as int),
          );

          return GestureDetector(
            onTap: () => _selectSubject(subject),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.15)),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(subject, style: style16Bold()),
                        space(6),
                        Row(
                          children: [
                            _infoTag(Icons.menu_book, '${subjectTextbooks.length} textbooks', color),
                            const SizedBox(width: 10),
                            _infoTag(Icons.library_books, '$totalChapters chapters', Colors.grey[600]!),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: color, size: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Level 2: Show textbooks for selected subject
  Widget _buildTextbooksList() {
    final subjectTextbooks = groupedBySubject[selectedSubject] ?? [];
    final subjectIndex = groupedBySubject.keys.toList().indexOf(selectedSubject!);
    final color = _subjectColor(subjectIndex >= 0 ? subjectIndex : 0);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: subjectTextbooks.length,
      itemBuilder: (context, index) {
        final tb = subjectTextbooks[index];
        final chaptersCount = tb['chapters_count'] ?? 0;

        return GestureDetector(
          onTap: () => _selectTextbook(Map<String, dynamic>.from(tb)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.menu_book, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tb['title'] ?? '',
                        style: style14Bold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      space(4),
                      Row(
                        children: [
                          Icon(Icons.library_books_outlined, size: 14, color: Colors.grey[400]),
                          const SizedBox(width: 4),
                          Text(
                            '$chaptersCount ${chaptersCount == 1 ? 'chapter' : 'chapters'}',
                            style: style12Regular().copyWith(color: Colors.grey[500]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400]),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Level 3: Show chapters for selected textbook
  Widget _buildChaptersList() {
    if (isLoadingChapters) {
      return const Center(child: CircularProgressIndicator());
    }

    if (selectedTextbookChapters.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books_outlined, size: 56, color: Colors.grey[300]),
            space(12),
            Text('No chapters found', style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: selectedTextbookChapters.length,
      itemBuilder: (context, index) {
        final chapter = selectedTextbookChapters[index];
        final mediaCount = chapter['media_count'] ?? 0;
        final quizzesCount = chapter['quizzes_count'] ?? 0;
        final assignmentsCount = chapter['assignments_count'] ?? 0;

        return GestureDetector(
          onTap: () {
            nextRoute(TeacherTextbookDetailPage.pageName, arguments: {
              'textbookId': selectedTextbook!['id'],
              'title': selectedTextbook!['title'] ?? 'Textbook',
              'chapterId': chapter['id'],
              'chapterTitle': chapter['title'],
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: bluePrimary().withOpacity(0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '${chapter['order'] ?? (index + 1)}',
                      style: style14Bold().copyWith(color: bluePrimary()),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        chapter['title'] ?? 'Chapter ${index + 1}',
                        style: style14Bold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      space(6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (mediaCount > 0)
                            _chapterTag(Icons.perm_media, '$mediaCount media', const Color(0xFF1565C0)),
                          if (quizzesCount > 0)
                            _chapterTag(Icons.quiz, '$quizzesCount quiz', const Color(0xFFE65100)),
                          if (assignmentsCount > 0)
                            _chapterTag(Icons.assignment, '$assignmentsCount assign', const Color(0xFF2E7D32)),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 22),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoTag(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color.withOpacity(0.7)),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 11, color: color.withOpacity(0.8))),
      ],
    );
  }

  Widget _chapterTag(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
