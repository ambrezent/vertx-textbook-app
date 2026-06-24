import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherCreateNoticePage extends StatefulWidget {
  const TeacherCreateNoticePage({super.key});

  @override
  State<TeacherCreateNoticePage> createState() =>
      _TeacherCreateNoticePageState();
}

class _TeacherCreateNoticePageState extends State<TeacherCreateNoticePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  bool _isPinned = false;
  bool _isSubmitting = false;
  bool _isLoading = true;

  List<dynamic> _classroomDivisions = [];
  String? _selectedTarget; // "all" or "<classroomId>_<divisionId>"

  @override
  void initState() {
    super.initState();
    _loadTargets();
  }

  Future<void> _loadTargets() async {
    setState(() => _isLoading = true);
    try {
      final dash = await TeacherService.getDashboard();
      if (dash != null && dash['classroom_divisions'] != null) {
        _classroomDivisions = List<dynamic>.from(dash['classroom_divisions']);
      }
    } catch (e) {
      debugPrint('Error loading targets: $e');
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTarget == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a target audience')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final body = <String, dynamic>{
      'title': _titleController.text.trim(),
      'message': _messageController.text.trim(),
      'is_pinned': _isPinned,
    };

    if (_selectedTarget == 'all') {
      body['target_all'] = true;
    } else {
      final parts = _selectedTarget!.split('_');
      if (parts.length == 2) {
        body['classroom_id'] = int.tryParse(parts[0]);
        if (parts[1] != 'null') {
          body['class_division_id'] = int.tryParse(parts[1]);
        }
      }
    }

    final result = await TeacherService.createNotice(body);

    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notice created successfully'),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context, true);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to create notice'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  List<DropdownMenuItem<String>> _targetItems() {
    final items = <DropdownMenuItem<String>>[];
    if (_classroomDivisions.length > 1) {
      items.add(const DropdownMenuItem(
        value: 'all',
        child: Text('All My Students'),
      ));
    }
    for (final cd in _classroomDivisions) {
      final classroomId = cd['classroom_id'];
      final divisionId = cd['class_division_id'];
      final label = (cd['label'] ?? '').toString();
      final value = '${classroomId}_${divisionId ?? 'null'}';
      items.add(DropdownMenuItem(
        value: value,
        child: Text(label,
            style: style14Regular(), overflow: TextOverflow.ellipsis),
      ));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      appBar: AppBar(
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Create Notice',
            style: TextStyle(fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.blue[700], size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Choose which class/division students will see this notice.',
                              style: style12Regular()
                                  .copyWith(color: Colors.blue[800]),
                            ),
                          ),
                        ],
                      ),
                    ),
                    space(24),

                    // Target Audience
                    Row(children: [
                      Text('Target Audience ',
                          style: style14Bold()),
                      Text('*', style: TextStyle(color: Colors.red[700])),
                    ]),
                    space(8),
                    _dropdownShell(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: Text(
                              '-- Select Classroom & Division --',
                              style: style14Regular()
                                  .copyWith(color: Colors.grey[400])),
                          value: _selectedTarget,
                          items: _targetItems(),
                          onChanged: (v) =>
                              setState(() => _selectedTarget = v),
                        ),
                      ),
                    ),
                    space(4),
                    Text(
                        'Choose which class/division students should see this notice.',
                        style: style12Regular()
                            .copyWith(color: Colors.grey[600])),
                    space(20),

                    // Title
                    Row(children: [
                      Text('Title ', style: style14Bold()),
                      Text('*', style: TextStyle(color: Colors.red[700])),
                    ]),
                    space(8),
                    TextFormField(
                      controller: _titleController,
                      decoration: _decoration('Enter notice title'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Title is required';
                        }
                        if (v.trim().length < 3) {
                          return 'Title must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    space(20),

                    // Message
                    Row(children: [
                      Text('Message ', style: style14Bold()),
                      Text('*', style: TextStyle(color: Colors.red[700])),
                    ]),
                    space(8),
                    TextFormField(
                      controller: _messageController,
                      maxLines: 6,
                      decoration: _decoration(
                          'Write your notice message here...'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Message is required';
                        }
                        if (v.trim().length < 5) {
                          return 'Message must be at least 5 characters';
                        }
                        return null;
                      },
                    ),
                    space(20),

                    // Pin toggle
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.push_pin_outlined,
                              color: _isPinned
                                  ? Colors.orange[700]
                                  : Colors.grey[400],
                              size: 22),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Pin this notice', style: style14Bold()),
                                Text('Pinned notices appear at the top',
                                    style: style12Regular()
                                        .copyWith(color: Colors.grey[500])),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPinned,
                            onChanged: (v) => setState(() => _isPinned = v),
                            activeColor: Colors.orange[700],
                          ),
                        ],
                      ),
                    ),
                    space(32),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.send, size: 20),
                                  const SizedBox(width: 8),
                                  Text('Publish Notice',
                                      style: style14Bold()
                                          .copyWith(color: Colors.white)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: style14Regular().copyWith(color: Colors.grey[400]),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        borderSide: BorderSide(color: Colors.blue[700]!),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _dropdownShell({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
