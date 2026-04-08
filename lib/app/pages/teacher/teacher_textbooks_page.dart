import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherTextbooksPage extends StatefulWidget {
  const TeacherTextbooksPage({super.key});

  @override
  State<TeacherTextbooksPage> createState() => _TeacherTextbooksPageState();
}

class _TeacherTextbooksPageState extends State<TeacherTextbooksPage> {
  bool isLoading = true;
  List<dynamic> textbooks = [];

  @override
  void initState() {
    super.initState();
    _loadTextbooks();
  }

  Future<void> _loadTextbooks() async {
    setState(() => isLoading = true);
    try {
      textbooks = await TeacherService.getTextbooks();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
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
                  Text('My Textbooks', style: style16Bold().copyWith(fontSize: 20)),
                ],
              ),
            ),
            space(16),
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
                      : RefreshIndicator(
                          onRefresh: _loadTextbooks,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: textbooks.length,
                            itemBuilder: (context, index) {
                              final tb = textbooks[index];
                              return Container(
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
                                      width: 50, height: 50,
                                      decoration: BoxDecoration(
                                        color: bluePrimary().withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.menu_book, color: bluePrimary()),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(tb['title'] ?? '', style: style14Bold()),
                                          space(4),
                                          Text(
                                            '${tb['subject_name'] ?? ''} | ${tb['chapters_count'] ?? 0} chapters',
                                            style: style12Regular().copyWith(color: Colors.grey[600]),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_right, color: Colors.grey[400]),
                                  ],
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
}
