import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherCreateAssignmentPage extends StatefulWidget {
  const TeacherCreateAssignmentPage({super.key});

  @override
  State<TeacherCreateAssignmentPage> createState() =>
      _TeacherCreateAssignmentPageState();
}

class _TeacherCreateAssignmentPageState
    extends State<TeacherCreateAssignmentPage> {
  bool isLoadingData = true;
  bool isSubmitting = false;
  List<dynamic> textbooks = [];

  int? selectedSubjectId;
  Map<String, dynamic>? selectedTextbook;
  Map<String, dynamic>? selectedChapter;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _maxGradeController = TextEditingController(text: '100');
  final _passGradeController = TextEditingController(text: '50');
  final _attemptsController = TextEditingController();
  final _accessAfterDaysController = TextEditingController();
  DateTime? _deadline;
  bool checkPreviousParts = false;

  @override
  void initState() {
    super.initState();
    _loadTextbooks();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _maxGradeController.dispose();
    _passGradeController.dispose();
    _attemptsController.dispose();
    _accessAfterDaysController.dispose();
    super.dispose();
  }

  Future<void> _loadTextbooks() async {
    setState(() => isLoadingData = true);
    try {
      textbooks = await TeacherService.getTextbooksWithChapters();
    } catch (e) {
      debugPrint('Error: $e');
    }
    setState(() => isLoadingData = false);
  }

  // Distinct subjects derived from textbook list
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
    return textbooks
        .where((t) => t['subject_id'] == selectedSubjectId)
        .toList();
  }

  List<dynamic> get _chapters {
    if (selectedTextbook == null) return [];
    return (selectedTextbook!['chapters'] as List<dynamic>?) ?? [];
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _deadline = date);
    }
  }

  Future<void> _submit() async {
    if (selectedChapter == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a textbook and chapter')),
      );
      return;
    }
    if (_titleController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and description are required')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    final body = <String, dynamic>{
      'chapter_id': selectedChapter!['id'],
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'max_grade': int.tryParse(_maxGradeController.text) ?? 100,
      'pass_grade': int.tryParse(_passGradeController.text) ?? 50,
      'check_previous_parts': checkPreviousParts,
    };
    if (_deadline != null) {
      body['deadline'] = _deadline!.toIso8601String().split('T')[0];
    }
    if (_attemptsController.text.trim().isNotEmpty) {
      body['attempts'] = int.tryParse(_attemptsController.text);
    }
    if (_accessAfterDaysController.text.trim().isNotEmpty) {
      body['access_after_day'] = int.tryParse(_accessAfterDaysController.text);
    }

    final result = await TeacherService.createAssignment(body);

    setState(() => isSubmitting = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Assignment created successfully!'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(result['message'] ?? 'Failed to create assignment'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      appBar: AppBar(
        title: Text('Create Assignment', style: style16Bold()),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject (filters textbooks)
                  Text('Subject', style: style14Bold()),
                  space(6),
                  _buildDropdown<int?>(
                    hint: 'Select a subject to filter textbooks',
                    value: selectedSubjectId,
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All Subjects',
                            style: style14Regular(),
                            overflow: TextOverflow.ellipsis),
                      ),
                      ..._subjects.map((s) => DropdownMenuItem<int?>(
                            value: s['id'] as int,
                            child: Text((s['name'] ?? '').toString(),
                                style: style14Regular(),
                                overflow: TextOverflow.ellipsis),
                          )),
                    ],
                    onChanged: (val) {
                      setState(() {
                        selectedSubjectId = val;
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
                  Text('Select a subject to filter chapters',
                      style: style12Regular().copyWith(color: Colors.grey[600])),
                  space(16),

                  // Textbook
                  Text('Textbook *', style: style14Bold()),
                  space(6),
                  _buildDropdown<Map<String, dynamic>>(
                    hint: 'Select Textbook',
                    value: selectedTextbook,
                    items: _filteredTextbooks.map((t) => DropdownMenuItem(
                          value: t as Map<String, dynamic>,
                          child: Text(t['title'] ?? '',
                              style: style14Regular(),
                              overflow: TextOverflow.ellipsis),
                        )).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedTextbook = val;
                        selectedChapter = null;
                      });
                    },
                  ),
                  space(16),

                  // Chapter
                  Text('Chapter *', style: style14Bold()),
                  space(6),
                  _buildDropdown<Map<String, dynamic>>(
                    hint: 'Select Chapter',
                    value: selectedChapter,
                    items: _chapters.map((c) => DropdownMenuItem(
                          value: c as Map<String, dynamic>,
                          child: Text(c['title'] ?? '',
                              style: style14Regular(),
                              overflow: TextOverflow.ellipsis),
                        )).toList(),
                    onChanged: (val) => setState(() => selectedChapter = val),
                  ),
                  space(16),

                  Text('Assignment Title *', style: style14Bold()),
                  space(6),
                  _buildTextField(_titleController, 'Enter assignment title'),
                  space(16),

                  Text('Description *', style: style14Bold()),
                  space(6),
                  _buildTextField(_descriptionController,
                      'Enter assignment description and instructions',
                      maxLines: 4),
                  space(16),

                  // Max Grade & Pass Grade
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Max Grade', style: style14Bold()),
                            space(6),
                            _buildTextField(_maxGradeController, '100',
                                keyboardType: TextInputType.number),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Pass Grade', style: style14Bold()),
                            space(6),
                            _buildTextField(_passGradeController, '50',
                                keyboardType: TextInputType.number),
                          ],
                        ),
                      ),
                    ],
                  ),
                  space(16),

                  // Deadline + Attempts
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Deadline', style: style14Bold()),
                            space(6),
                            GestureDetector(
                              onTap: _pickDeadline,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 14),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.white,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _deadline != null
                                            ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                                            : 'Select deadline (optional)',
                                        style: style14Regular().copyWith(
                                          color: _deadline != null
                                              ? Colors.black
                                              : Colors.grey[400],
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    Icon(Icons.calendar_today,
                                        size: 18, color: Colors.grey[500]),
                                  ],
                                ),
                              ),
                            ),
                            if (_deadline != null)
                              GestureDetector(
                                onTap: () => setState(() => _deadline = null),
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text('Clear',
                                      style: style12Regular()
                                          .copyWith(color: Colors.red)),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Attempts Allowed', style: style14Bold()),
                            space(6),
                            _buildTextField(_attemptsController, 'Unlimited',
                                keyboardType: TextInputType.number),
                          ],
                        ),
                      ),
                    ],
                  ),
                  space(4),
                  Text('Leave empty if there is no deadline / unlimited attempts',
                      style: style12Regular().copyWith(color: Colors.grey[600])),
                  space(16),

                  // Access After Days
                  Text('Access After Days', style: style14Bold()),
                  space(6),
                  _buildTextField(_accessAfterDaysController,
                      'e.g., 3 (days after chapter start)',
                      keyboardType: TextInputType.number),
                  space(4),
                  Text(
                      'Restrict assignment access until this many days after chapter is opened',
                      style: style12Regular().copyWith(color: Colors.grey[600])),
                  space(20),

                  // Check Previous Parts
                  _buildSwitchTile(
                    title: 'Require Previous Parts',
                    subtitle:
                        'Students must complete previous chapter parts before taking this assignment',
                    value: checkPreviousParts,
                    onChanged: (v) => setState(() => checkPreviousParts = v),
                  ),
                  space(32),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Text('Create Assignment',
                              style:
                                  style14Bold().copyWith(color: Colors.white)),
                    ),
                  ),
                  space(20),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint,
      {int maxLines = 1, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style14Regular().copyWith(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.purple),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>(
      {required String hint,
      T? value,
      required List<DropdownMenuItem<T>> items,
      required ValueChanged<T?> onChanged}) {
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
          hint: Text(hint,
              style: style14Regular().copyWith(color: Colors.grey[400])),
          value: value,
          items: items,
          onChanged: onChanged,
        ),
      ),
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
            activeColor: Colors.purple,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
