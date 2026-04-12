import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_create_quiz_page.dart';
import 'package:webinar/app/pages/teacher/teacher_quiz_results_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherQuizzesPage extends StatefulWidget {
  const TeacherQuizzesPage({super.key});

  @override
  State<TeacherQuizzesPage> createState() => _TeacherQuizzesPageState();
}

class _TeacherQuizzesPageState extends State<TeacherQuizzesPage> {
  bool isLoading = true;
  List<dynamic> allQuizzes = [];
  List<dynamic> quizzes = [];
  List<dynamic> subjects = [];
  int? selectedSubjectId;
  int? expandedIndex;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadQuizzes();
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

  Future<void> _loadQuizzes() async {
    setState(() => isLoading = true);
    try {
      allQuizzes = await TeacherService.getQuizzes();
      _applySubjectFilter();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  void _applySubjectFilter() {
    if (selectedSubjectId == null) {
      quizzes = List.from(allQuizzes);
    } else {
      quizzes = allQuizzes.where((q) => q['subject_id'] == selectedSubjectId).toList();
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
            MaterialPageRoute(builder: (_) => const TeacherCreateQuizPage()),
          );
          if (result == true) _loadQuizzes();
        },
        backgroundColor: Colors.orange,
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
                  Text('My Quizzes', style: style16Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${quizzes.length} quizzes', style: style12Bold().copyWith(color: Colors.orange[800])),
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
                  : quizzes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.quiz_outlined, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No quizzes found', style: style14Regular().copyWith(color: Colors.grey)),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadQuizzes,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: quizzes.length,
                            itemBuilder: (context, index) {
                              final quiz = quizzes[index];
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
                                      color: isExpanded ? Colors.orange.withOpacity(0.4) : Colors.grey[200]!,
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
                                              color: Colors.orange.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(Icons.quiz, color: Colors.orange, size: 22),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(quiz['title'] ?? '', style: style14Bold()),
                                                space(2),
                                                Text(
                                                  '${quiz['chapter_title'] ?? ''} - ${quiz['textbook_title'] ?? ''}',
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
                                          _infoChip(Icons.help_outline, '${quiz['question_count'] ?? 0} questions'),
                                          const SizedBox(width: 12),
                                          _infoChip(Icons.timer, quiz['time_limit'] != null && quiz['time_limit'] > 0 ? '${quiz['time_limit']} min' : 'No limit'),
                                          const SizedBox(width: 12),
                                          _infoChip(Icons.people, '${quiz['result_count'] ?? 0} attempts'),
                                        ],
                                      ),
                                      // Expanded details
                                      if (isExpanded) ...[
                                        space(12),
                                        const Divider(),
                                        space(8),
                                        _detailRow('Pass Mark', '${quiz['pass_mark'] ?? 0}%'),
                                        _detailRow('Total Marks', '${quiz['total_marks'] ?? 0}'),
                                        _detailRow('Max Attempts', quiz['attempts'] != null ? '${quiz['attempts']}' : 'Unlimited'),
                                        _detailRow('Status', quiz['status'] ?? 'active'),
                                        if (quiz['description'] != null && quiz['description'].toString().isNotEmpty) ...[
                                          space(8),
                                          Text('Description:', style: style12Bold()),
                                          space(4),
                                          Text(
                                            quiz['description'],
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
                                                  builder: (_) => TeacherQuizResultsPage(
                                                    quizId: quiz['id'],
                                                    quizTitle: quiz['title'] ?? 'Quiz',
                                                  ),
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.bar_chart, size: 18),
                                            label: Text('View Results (${quiz['result_count'] ?? 0})'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.orange,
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
        Text(text, style: style12Regular().copyWith(color: Colors.grey[600])),
      ],
    );
  }
}
