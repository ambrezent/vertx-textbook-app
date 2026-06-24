import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherCreateQuizPage extends StatefulWidget {
  const TeacherCreateQuizPage({super.key});

  @override
  State<TeacherCreateQuizPage> createState() => _TeacherCreateQuizPageState();
}

class _TeacherCreateQuizPageState extends State<TeacherCreateQuizPage> {
  bool isLoadingData = true;
  bool isSubmitting = false;
  int currentStep = 0; // 0 = quiz details, 1 = questions
  List<dynamic> textbooks = [];

  // Subject filter (filters textbook list)
  int? selectedSubjectId;
  Map<String, dynamic>? selectedTextbook;
  Map<String, dynamic>? selectedChapter;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _timeLimitController = TextEditingController();
  final _passMarkController = TextEditingController(text: '50');
  final _attemptsController = TextEditingController();
  final _expiryDaysController = TextEditingController();
  final _displayNumberOfQuestionsController = TextEditingController();

  // Toggles matching web quiz form
  bool displayQuestionsRandomly = false;
  bool displayLimitedQuestions = false;
  bool certificateEnabled = false;

  // Questions list - each is a map with title, type, grade, correct (for t/f), answers (for multiple)
  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    _loadTextbooks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _timeLimitController.dispose();
    _passMarkController.dispose();
    _attemptsController.dispose();
    _expiryDaysController.dispose();
    _displayNumberOfQuestionsController.dispose();
    super.dispose();
  }

  // Distinct subjects derived from the textbook list
  List<Map<String, dynamic>> get _subjects {
    final map = <int, Map<String, dynamic>>{};
    for (final tb in textbooks) {
      final id = tb['subject_id'];
      if (id is! int) continue;
      map.putIfAbsent(id, () => {
            'id': id,
            'name': (tb['subject_name'] ?? '').toString(),
          });
    }
    return map.values.toList();
  }

  List<dynamic> get _filteredTextbooks {
    if (selectedSubjectId == null) return textbooks;
    return textbooks.where((t) => t['subject_id'] == selectedSubjectId).toList();
  }

  Future<void> _loadTextbooks() async {
    setState(() => isLoadingData = true);
    try {
      textbooks = await TeacherService.getTextbooksWithChapters();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoadingData = false);
  }

  List<dynamic> get _chapters {
    if (selectedTextbook == null) return [];
    return (selectedTextbook!['chapters'] as List<dynamic>?) ?? [];
  }

  void _addQuestion() {
    _showQuestionDialog();
  }

  void _showQuestionDialog({int? editIndex}) {
    final isEditing = editIndex != null;
    final existing = isEditing ? questions[editIndex] : null;

    final qTitleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final qGradeCtrl = TextEditingController(text: '${existing?['grade'] ?? 1}');
    String qType = existing?['type'] ?? 'multiple';
    bool tfCorrect = existing?['correct'] ?? true;
    List<Map<String, dynamic>> answers = [];
    if (existing?['answers'] != null) {
      answers = List<Map<String, dynamic>>.from(
        (existing!['answers'] as List).map((a) => Map<String, dynamic>.from(a)),
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setSheetState) {
            void addAnswer() {
              setSheetState(() {
                answers.add({'title': '', 'correct': false});
              });
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx2).viewInsets.bottom + 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40, height: 4,
                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    space(16),
                    Text(isEditing ? 'Edit Question' : 'Add Question', style: style16Bold()),
                    space(16),

                    // Question title
                    Text('Question *', style: style14Bold()),
                    space(6),
                    TextField(
                      controller: qTitleCtrl,
                      maxLines: 2,
                      decoration: _inputDecoration('Enter question text'),
                    ),
                    space(16),

                    // Type selector
                    Text('Type', style: style14Bold()),
                    space(6),
                    Row(
                      children: [
                        _typeChip('Multiple Choice', 'multiple', qType, (val) => setSheetState(() => qType = val)),
                        const SizedBox(width: 8),
                        _typeChip('True/False', 'true_false', qType, (val) => setSheetState(() => qType = val)),
                        const SizedBox(width: 8),
                        _typeChip('Descriptive', 'descriptive', qType, (val) => setSheetState(() => qType = val)),
                      ],
                    ),
                    space(16),

                    // Grade/marks
                    Text('Marks', style: style14Bold()),
                    space(6),
                    SizedBox(
                      width: 100,
                      child: TextField(
                        controller: qGradeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('1'),
                      ),
                    ),
                    space(16),

                    // True/False answer
                    if (qType == 'true_false') ...[
                      Text('Correct Answer', style: style14Bold()),
                      space(6),
                      Row(
                        children: [
                          ChoiceChip(
                            label: const Text('True'),
                            selected: tfCorrect,
                            selectedColor: Colors.green[100],
                            onSelected: (_) => setSheetState(() => tfCorrect = true),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('False'),
                            selected: !tfCorrect,
                            selectedColor: Colors.red[100],
                            onSelected: (_) => setSheetState(() => tfCorrect = false),
                          ),
                        ],
                      ),
                      space(16),
                    ],

                    // Multiple choice answers
                    if (qType == 'multiple') ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Answer Options', style: style14Bold()),
                          TextButton.icon(
                            onPressed: addAnswer,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add'),
                          ),
                        ],
                      ),
                      if (answers.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text('Add at least 2 answer options', style: style12Regular().copyWith(color: Colors.grey)),
                        ),
                      ...answers.asMap().entries.map((entry) {
                        final i = entry.key;
                        final ans = entry.value;
                        final ansCtrl = TextEditingController(text: ans['title'] ?? '');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    answers[i]['correct'] = !(answers[i]['correct'] ?? false);
                                  });
                                },
                                child: Icon(
                                  (ans['correct'] == true) ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: (ans['correct'] == true) ? Colors.green : Colors.grey[400],
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: ansCtrl,
                                  onChanged: (val) => answers[i]['title'] = val,
                                  decoration: _inputDecoration('Option ${i + 1}'),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close, size: 20, color: Colors.red[300]),
                                onPressed: () => setSheetState(() => answers.removeAt(i)),
                              ),
                            ],
                          ),
                        );
                      }),
                      space(8),
                    ],

                    if (qType == 'descriptive') ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Descriptive questions will be graded manually by the teacher.',
                                style: style12Regular().copyWith(color: Colors.blue[700]),
                              ),
                            ),
                          ],
                        ),
                      ),
                      space(16),
                    ],

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (qTitleCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Question text is required')),
                            );
                            return;
                          }
                          if (qType == 'multiple' && answers.length < 2) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Add at least 2 answer options')),
                            );
                            return;
                          }
                          if (qType == 'multiple' && !answers.any((a) => a['correct'] == true)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Mark at least one answer as correct')),
                            );
                            return;
                          }

                          final question = {
                            'title': qTitleCtrl.text.trim(),
                            'type': qType,
                            'grade': int.tryParse(qGradeCtrl.text) ?? 1,
                            'correct': qType == 'true_false' ? tfCorrect : null,
                            'answers': qType == 'multiple' ? answers : null,
                          };

                          Navigator.pop(ctx2);
                          setState(() {
                            if (isEditing) {
                              questions[editIndex] = question;
                            } else {
                              questions.add(question);
                            }
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(isEditing ? 'Update Question' : 'Add Question', style: style14Bold().copyWith(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _typeChip(String label, String value, String selected, ValueChanged<String> onTap) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.withOpacity(0.15) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? Colors.orange : Colors.grey[300]!),
        ),
        child: Text(
          label,
          style: style12Bold().copyWith(
            color: isSelected ? Colors.orange[800] : Colors.grey[600],
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: style14Regular().copyWith(color: Colors.grey[400]),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[300]!)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.grey[300]!)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.orange)),
    );
  }

  bool _validateStep1() {
    if (selectedChapter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a textbook and chapter')),
      );
      return false;
    }
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quiz title is required')),
      );
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one question')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    final body = <String, dynamic>{
      'chapter_id': selectedChapter!['id'],
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'pass_mark': int.tryParse(_passMarkController.text) ?? 50,
      'display_questions_randomly': displayQuestionsRandomly,
      'display_limited_questions': displayLimitedQuestions,
      'certificate': certificateEnabled,
      'questions': questions,
    };
    if (_timeLimitController.text.trim().isNotEmpty) {
      body['time_limit'] = int.tryParse(_timeLimitController.text);
    }
    if (_attemptsController.text.trim().isNotEmpty) {
      body['attempts'] = int.tryParse(_attemptsController.text);
    }
    if (_expiryDaysController.text.trim().isNotEmpty) {
      body['expiry_days'] = int.tryParse(_expiryDaysController.text);
    }
    if (displayLimitedQuestions &&
        _displayNumberOfQuestionsController.text.trim().isNotEmpty) {
      body['display_number_of_questions'] =
          int.tryParse(_displayNumberOfQuestionsController.text);
    }

    final result = await TeacherService.createQuiz(body);

    setState(() => isSubmitting = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Quiz created successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to create quiz'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      appBar: AppBar(
        title: Text(currentStep == 0 ? 'Create Quiz' : 'Add Questions', style: style16Bold()),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      floatingActionButton: currentStep == 1
          ? FloatingActionButton(
              onPressed: _addQuestion,
              backgroundColor: Colors.orange,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : currentStep == 0
              ? _buildStep1()
              : _buildStep2(),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress indicator
          Row(
            children: [
              _stepIndicator(0, 'Quiz Details'),
              Expanded(child: Container(height: 2, color: Colors.grey[200])),
              _stepIndicator(1, 'Questions'),
            ],
          ),
          space(24),

          Text('Subject', style: style14Bold()),
          space(6),
          _buildDropdown<int?>(
            hint: 'Select a subject to filter textbooks',
            value: selectedSubjectId,
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text('All Subjects',
                    style: style14Regular(), overflow: TextOverflow.ellipsis),
              ),
              ..._subjects.map((s) => DropdownMenuItem<int?>(
                    value: s['id'] as int,
                    child: Text((s['name'] ?? '').toString(),
                        style: style14Regular(), overflow: TextOverflow.ellipsis),
                  )),
            ],
            onChanged: (val) {
              setState(() {
                selectedSubjectId = val;
                // Reset textbook + chapter when subject changes
                if (selectedTextbook != null &&
                    val != null &&
                    selectedTextbook!['subject_id'] != val) {
                  selectedTextbook = null;
                  selectedChapter = null;
                }
              });
            },
          ),
          space(4),
          Text('Select a subject to filter textbooks',
              style: style12Regular().copyWith(color: Colors.grey[600])),
          space(16),

          Text('Textbook *', style: style14Bold()),
          space(6),
          _buildDropdown<Map<String, dynamic>>(
            hint: 'Select Textbook',
            value: selectedTextbook,
            items: _filteredTextbooks.map((t) => DropdownMenuItem(
              value: t as Map<String, dynamic>,
              child: Text(t['title'] ?? '', style: style14Regular(), overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (val) {
              setState(() {
                selectedTextbook = val;
                selectedChapter = null;
              });
            },
          ),
          space(16),

          Text('Chapter *', style: style14Bold()),
          space(6),
          _buildDropdown<Map<String, dynamic>>(
            hint: 'Select Chapter',
            value: selectedChapter,
            items: _chapters.map((c) => DropdownMenuItem(
              value: c as Map<String, dynamic>,
              child: Text(c['title'] ?? '', style: style14Regular(), overflow: TextOverflow.ellipsis),
            )).toList(),
            onChanged: (val) => setState(() => selectedChapter = val),
          ),
          space(16),

          Text('Quiz Title *', style: style14Bold()),
          space(6),
          TextField(controller: _titleController, decoration: _inputDecoration('Enter quiz title')),
          space(16),

          Text('Description', style: style14Bold()),
          space(6),
          TextField(controller: _descriptionController, maxLines: 3, decoration: _inputDecoration('Quiz description (optional)')),
          space(16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Time Limit (min)', style: style14Bold()),
                    space(6),
                    TextField(controller: _timeLimitController, keyboardType: TextInputType.number, decoration: _inputDecoration('No limit')),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pass Mark (%)', style: style14Bold()),
                    space(6),
                    TextField(controller: _passMarkController, keyboardType: TextInputType.number, decoration: _inputDecoration('50')),
                  ],
                ),
              ),
            ],
          ),
          space(16),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Max Attempts', style: style14Bold()),
                    space(6),
                    TextField(
                        controller: _attemptsController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Unlimited')),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Expiry Days', style: style14Bold()),
                    space(6),
                    TextField(
                        controller: _expiryDaysController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('No expiry')),
                  ],
                ),
              ),
            ],
          ),
          space(4),
          Text('Leave empty for unlimited / no expiry',
              style: style12Regular().copyWith(color: Colors.grey[600])),
          space(20),

          // Display settings
          Text('Display Settings', style: style14Bold()),
          space(10),

          _buildSwitchTile(
            title: 'Display Questions Randomly',
            subtitle: 'Shuffle question order for each student',
            value: displayQuestionsRandomly,
            onChanged: (v) => setState(() => displayQuestionsRandomly = v),
          ),
          space(10),
          _buildSwitchTile(
            title: 'Display Limited Questions',
            subtitle: 'Show only a subset of questions each attempt',
            value: displayLimitedQuestions,
            onChanged: (v) => setState(() => displayLimitedQuestions = v),
          ),
          if (displayLimitedQuestions) ...[
            space(10),
            Text('Number of Questions to Display', style: style14Bold()),
            space(6),
            TextField(
              controller: _displayNumberOfQuestionsController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('e.g., 10'),
            ),
          ],
          space(10),
          _buildSwitchTile(
            title: 'Award Certificate',
            subtitle: 'Issue a certificate on passing the quiz',
            value: certificateEnabled,
            onChanged: (v) => setState(() => certificateEnabled = v),
          ),
          space(32),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                if (_validateStep1()) {
                  setState(() => currentStep = 1);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Next: Add Questions', style: style14Bold().copyWith(color: Colors.white)),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ),
          ),
          space(20),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    final totalMarks = questions.fold<int>(0, (sum, q) => sum + ((q['grade'] as int?) ?? 1));

    return Column(
      children: [
        // Progress indicator
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: [
              _stepIndicator(0, 'Quiz Details'),
              Expanded(child: Container(height: 2, color: Colors.orange)),
              _stepIndicator(1, 'Questions'),
            ],
          ),
        ),
        space(8),

        // Summary bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${questions.length} question${questions.length != 1 ? 's' : ''}', style: style14Bold().copyWith(color: Colors.orange[800])),
              Text('Total: $totalMarks marks', style: style12Bold().copyWith(color: Colors.orange[800])),
            ],
          ),
        ),
        space(8),

        // Questions list
        Expanded(
          child: questions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.help_outline, size: 64, color: Colors.grey[300]),
                      space(12),
                      Text('No questions added yet', style: style14Regular().copyWith(color: Colors.grey)),
                      space(8),
                      Text('Tap the + button to add questions', style: style12Regular().copyWith(color: Colors.grey[400])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final typeLabel = q['type'] == 'multiple' ? 'MCQ' : q['type'] == 'true_false' ? 'T/F' : 'Descriptive';
                    final typeColor = q['type'] == 'multiple' ? Colors.blue : q['type'] == 'true_false' ? Colors.green : Colors.purple;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: typeColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(typeLabel, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: typeColor)),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('${q['grade'] ?? 1} marks', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[700])),
                              ),
                              const Spacer(),
                              Text('Q${index + 1}', style: style12Bold().copyWith(color: Colors.grey[400])),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _showQuestionDialog(editIndex: index),
                                child: Icon(Icons.edit, size: 18, color: Colors.grey[500]),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  setState(() => questions.removeAt(index));
                                },
                                child: Icon(Icons.delete_outline, size: 18, color: Colors.red[300]),
                              ),
                            ],
                          ),
                          space(8),
                          Text(q['title'] ?? '', style: style14Regular(), maxLines: 2, overflow: TextOverflow.ellipsis),
                          if (q['type'] == 'multiple' && q['answers'] != null) ...[
                            space(6),
                            ...((q['answers'] as List).take(4)).map((a) => Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  Icon(
                                    a['correct'] == true ? Icons.check_circle : Icons.radio_button_unchecked,
                                    size: 14,
                                    color: a['correct'] == true ? Colors.green : Colors.grey[400],
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      a['title'] ?? '',
                                      style: style12Regular().copyWith(color: Colors.grey[700]),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                          ],
                          if (q['type'] == 'true_false') ...[
                            space(4),
                            Text('Answer: ${q['correct'] == true ? 'True' : 'False'}', style: style12Regular().copyWith(color: Colors.green[700])),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),

        // Bottom buttons
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              // Back button
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => currentStep = 0),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text('Back', style: style14Bold().copyWith(color: Colors.orange)),
                ),
              ),
              const SizedBox(width: 12),
              // Submit button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: isSubmitting
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Create Quiz', style: style14Bold().copyWith(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stepIndicator(int step, String label) {
    final isActive = currentStep >= step;
    return Column(
      children: [
        Container(
          width: 28, height: 28,
          decoration: BoxDecoration(
            color: isActive ? Colors.orange : Colors.grey[200],
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text('${step + 1}', style: TextStyle(color: isActive ? Colors.white : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
        space(4),
        Text(label, style: TextStyle(fontSize: 10, color: isActive ? Colors.orange[800] : Colors.grey, fontWeight: isActive ? FontWeight.w600 : FontWeight.normal)),
      ],
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: style14Bold()),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: style12Regular()
                        .copyWith(color: Colors.grey[600], fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeColor: Colors.orange,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({required String hint, T? value, required List<DropdownMenuItem<T>> items, required ValueChanged<T?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          hint: Text(hint, style: style14Regular().copyWith(color: Colors.grey[400])),
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
