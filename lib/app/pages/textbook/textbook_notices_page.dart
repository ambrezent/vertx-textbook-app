import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TextbookNoticesPage extends StatefulWidget {
  const TextbookNoticesPage({super.key});

  @override
  State<TextbookNoticesPage> createState() => _TextbookNoticesPageState();
}

class _TextbookNoticesPageState extends State<TextbookNoticesPage> {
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
      final data = await TextbookService.getStudentNotices();
      if (data != null) {
        setState(() {
          notices = data['notices'] ?? [];
        });
      }
    } catch (e) {
      debugPrint('Error loading notices: $e');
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
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      final provider = Provider.of<TextbookPageProvider>(context, listen: false);
                      provider.goToDashboard();
                    },
                  ),
                  Text(
                    'Notices',
                    style: style16Bold().copyWith(fontSize: 22),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${notices.length} notices',
                      style: style12Bold().copyWith(color: Colors.orange[800]),
                    ),
                  ),
                ],
              ),
            ),

            space(16),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : notices.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: _loadNotices,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            physics: const AlwaysScrollableScrollPhysics(),
                            itemCount: notices.length,
                            itemBuilder: (context, index) {
                              return _buildNoticeCard(notices[index]);
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.campaign_outlined, size: 64, color: Colors.grey[300]),
          space(12),
          Text('No notices yet', style: style14Regular().copyWith(color: Colors.grey)),
          space(4),
          Text('Check back later for updates', style: style12Regular().copyWith(color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildNoticeCard(Map<String, dynamic> notice) {
    final isPinned = notice['is_pinned'] == true || notice['is_pinned'] == 1;
    final creatorType = notice['creator_type'] ?? '';
    final createdAt = notice['created_at'] ?? '';

    Color typeColor;
    IconData typeIcon;
    String typeLabel;

    if (creatorType == 'institution') {
      typeColor = Colors.blue;
      typeIcon = Icons.business;
      typeLabel = 'Institution';
    } else {
      typeColor = const Color(0xFF2E7D32);
      typeIcon = Icons.person;
      typeLabel = 'Teacher';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPinned ? Colors.orange.withOpacity(0.4) : Colors.grey[200]!,
        ),
        boxShadow: isPinned
            ? [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(typeIcon, color: typeColor, size: 18),
                ),
                space(0, width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notice['title'] ?? 'Notice',
                        style: style14Bold(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      space(2),
                      Row(
                        children: [
                          Text(
                            typeLabel,
                            style: style12Regular().copyWith(color: typeColor, fontWeight: FontWeight.w500),
                          ),
                          if (notice['creator_name'] != null) ...[
                            Text(' - ', style: style12Regular().copyWith(color: Colors.grey)),
                            Flexible(
                              child: Text(
                                notice['creator_name'],
                                style: style12Regular().copyWith(color: Colors.grey[600]),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                if (isPinned)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.push_pin, color: Colors.orange[700], size: 12),
                        const SizedBox(width: 3),
                        Text('Pinned', style: TextStyle(color: Colors.orange[700], fontSize: 10, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Message body
          if (notice['message'] != null && notice['message'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                notice['message'],
                style: style14Regular().copyWith(color: Colors.grey[700], height: 1.4),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // Footer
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
                space(0, width: 4),
                Text(
                  _formatDate(createdAt),
                  style: style12Regular().copyWith(color: Colors.grey[500]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inDays == 0) {
        if (diff.inHours == 0) return '${diff.inMinutes}m ago';
        return '${diff.inHours}h ago';
      } else if (diff.inDays < 7) {
        return '${diff.inDays}d ago';
      } else {
        return '${date.day}/${date.month}/${date.year}';
      }
    } catch (e) {
      return dateStr;
    }
  }
}
