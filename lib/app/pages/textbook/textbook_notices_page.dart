import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

/// Student Noticeboard page — redesigned with gradient hero + count badge +
/// modern notice cards matching the new design language.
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

  int get _pinnedCount =>
      notices.where((n) => n['is_pinned'] == true || n['is_pinned'] == 1).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadNotices,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _topBar()),
              SliverToBoxAdapter(child: _hero()),
              if (isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (notices.isEmpty)
                SliverFillRemaining(
                    hasScrollBody: false, child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _noticeCard(notices[i]),
                      childCount: notices.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 26),
            onPressed: () {
              Provider.of<TextbookPageProvider>(context, listen: false)
                  .goToDashboard();
            },
          ),
          const SizedBox(width: 4),
          Text('Noticeboard', style: style18Bold().copyWith(fontSize: 20)),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.campaign, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Notices',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 2),
                Text('${notices.length} total',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                if (_pinnedCount > 0) ...[
                  const SizedBox(height: 4),
                  Text('$_pinnedCount pinned',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 11)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _noticeCard(dynamic notice) {
    final isPinned = notice['is_pinned'] == true || notice['is_pinned'] == 1;
    final title = (notice['title'] ?? '').toString();
    final message = HtmlUtils.stripTags(notice['message']);
    final createdAt = (notice['created_at'] ?? '').toString();
    final creatorName = (notice['creator_name'] ?? '').toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isPinned
                ? Colors.orange.withOpacity(0.4)
                : Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.campaign,
                    color: Color(0xFF6366F1), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: style14Bold().copyWith(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    if (creatorName.isNotEmpty)
                      Text(creatorName,
                          style: style12Regular().copyWith(
                              color: Colors.grey[600], fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (isPinned)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.push_pin,
                          color: Colors.orange[700], size: 12),
                      const SizedBox(width: 3),
                      Text('Pinned',
                          style: TextStyle(
                              color: Colors.orange[700],
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(message,
                style: style12Regular().copyWith(color: Colors.grey[700]),
                maxLines: 4,
                overflow: TextOverflow.ellipsis),
          ],
          if (createdAt.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.access_time, size: 12, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(_formatDate(createdAt),
                    style: style12Regular().copyWith(
                        color: Colors.grey[500], fontSize: 11)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return iso;
    }
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.campaign,
                  color: Color(0xFF6366F1), size: 40),
            ),
            const SizedBox(height: 16),
            Text('No Notices Yet',
                style: style16Bold().copyWith(fontSize: 16)),
            const SizedBox(height: 6),
            Text('Notices from your teacher will appear here.',
                textAlign: TextAlign.center,
                style: style12Regular().copyWith(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
