import 'package:flutter/material.dart';
import 'package:webinar/app/pages/teacher/teacher_create_notice_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherNoticesPage extends StatefulWidget {
  const TeacherNoticesPage({super.key});

  @override
  State<TeacherNoticesPage> createState() => _TeacherNoticesPageState();
}

class _TeacherNoticesPageState extends State<TeacherNoticesPage> {
  bool isLoading = true;
  List<dynamic> notices = [];

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  Future<void> _loadNotices() async {
    setState(() => isLoading = true);
    try {
      notices = await TeacherService.getNoticeboards();
    } catch (e) {
      print('Error: $e');
    }
    setState(() => isLoading = false);
  }

  Future<void> _deleteNotice(int noticeId, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Notice'),
        content: const Text('Are you sure you want to delete this notice? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final success = await TeacherService.deleteNotice(noticeId);
    if (success && mounted) {
      setState(() {
        notices.removeAt(index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Notice deleted'),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to delete notice'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TeacherCreateNoticePage()),
          );
          if (result == true) {
            _loadNotices();
          }
        },
        backgroundColor: Colors.blue[700],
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
                  Text('Notices', style: style16Bold().copyWith(fontSize: 20)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${notices.length} notices', style: style12Bold().copyWith(color: Colors.blue[700])),
                  ),
                ],
              ),
            ),
            space(16),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notices.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.campaign_outlined, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No notices yet', style: style14Regular().copyWith(color: Colors.grey)),
                              space(8),
                              Text('Tap + to create your first notice', style: style12Regular().copyWith(color: Colors.grey[400])),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadNotices,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: notices.length,
                            itemBuilder: (context, index) {
                              final notice = notices[index];
                              final isPinned = notice['is_pinned'] == true || notice['is_pinned'] == 1;
                              final isInstitution = notice['creator_type'] == 'institution';
                              final isOwn = notice['creator_type'] == 'teacher';
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isPinned ? Colors.orange.withOpacity(0.4) : Colors.grey[200]!,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: (isInstitution ? Colors.blue : const Color(0xFF2E7D32)).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              isInstitution ? Icons.business : Icons.person,
                                              color: isInstitution ? Colors.blue : const Color(0xFF2E7D32),
                                              size: 18,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(notice['title'] ?? '', style: style14Bold(), maxLines: 2, overflow: TextOverflow.ellipsis),
                                                space(2),
                                                Text(
                                                  '${isInstitution ? "Institution" : "You"} - ${notice['creator_name'] ?? ''}',
                                                  style: style12Regular().copyWith(color: Colors.grey[600]),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (isPinned)
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.orange.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(Icons.push_pin, color: Colors.orange[700], size: 12),
                                                  const SizedBox(width: 2),
                                                  Text('Pinned', style: TextStyle(color: Colors.orange[700], fontSize: 10, fontWeight: FontWeight.w600)),
                                                ],
                                              ),
                                            ),
                                          if (isOwn)
                                            IconButton(
                                              icon: Icon(Icons.delete_outline, color: Colors.red[300], size: 20),
                                              onPressed: () => _deleteNotice(notice['id'], index),
                                              padding: const EdgeInsets.all(4),
                                              constraints: const BoxConstraints(),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (notice['message'] != null && notice['message'].toString().isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                        child: Text(
                                          notice['message'],
                                          style: style14Regular().copyWith(color: Colors.grey[700], height: 1.4),
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    Container(
                                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[50],
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(14),
                                          bottomRight: Radius.circular(14),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(Icons.access_time, size: 14, color: Colors.grey[400]),
                                          const SizedBox(width: 4),
                                          Text(
                                            notice['created_at'] ?? '',
                                            style: style12Regular().copyWith(color: Colors.grey[500]),
                                          ),
                                        ],
                                      ),
                                    ),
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
