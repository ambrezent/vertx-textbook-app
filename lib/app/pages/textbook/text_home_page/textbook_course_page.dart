import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/pages/textbook/text_home_page/chapter_content_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_assignment_detail_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_quiz_page.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

/// Student textbook detail page — mirrors the web student textbook show page.
///
/// Layout:
///   1. Purple gradient hero with overall progress
///   2. 4 stat cards (Chapters / Media / Assignments / Quizzes)
///   3. Collapsible chapter cards with per-chapter tabs (Media / Assignments / Quizzes)
///      - Chapter content is lazy-loaded on expand via getChapterContent()
///      - Videos play inline via the existing TextbookVideoPlayer flows
///      - "Mark as Complete" button at the bottom of the Media tab
class TextbookCoursePage extends StatefulWidget {
  static const String pageName = '/textbook_course';
  const TextbookCoursePage({super.key});

  @override
  State<TextbookCoursePage> createState() => _TextbookCoursePageState();
}

class _TextbookCoursePageState extends State<TextbookCoursePage> {
  TextbookModel? textbook;

  bool isLoading = false;
  List<ChapterWithProgressModel> chapters = [];
  int totalMedia = 0;
  int totalAssignments = 0;
  int totalQuizzes = 0;

  // chapterId -> expanded?
  final Set<int> _expanded = {};
  // chapterId -> cached full content
  final Map<int, ChapterContentModel> _chapterContent = {};
  // chapterId -> currently loading content
  final Set<int> _loadingContent = {};
  // chapterId -> active tab index (0=media, 1=assignments, 2=quizzes)
  final Map<int, int> _activeTab = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _getData());
  }

  Future<void> _getData() async {
    if (ModalRoute.of(context)?.settings.arguments == null) return;
    textbook = ModalRoute.of(context)!.settings.arguments as TextbookModel;

    setState(() => isLoading = true);
    try {
      final detailData = await TextbookService.getTextbookDetails(textbook!.id);
      if (detailData != null) {
        final chapterList =
            (detailData['chapters'] as List? ?? const []).map((c) {
          return ChapterWithProgressModel.fromJson(
              Map<String, dynamic>.from(c));
        }).toList();

        int media = 0, assignments = 0, quizzes = 0;
        for (final c in chapterList) {
          media += c.mediaCount;
          assignments += c.assignmentsCount;
          quizzes += c.quizzesCount;
        }

        setState(() {
          chapters = chapterList;
          totalMedia = media;
          totalAssignments = assignments;
          totalQuizzes = quizzes;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error loading textbook detail: $e');
      setState(() => isLoading = false);
    }
  }

  int get _completedChapters =>
      chapters.where((c) => c.progress?.status == 'completed').length;

  int get _overallProgress {
    if (chapters.isEmpty) return 0;
    return ((_completedChapters / chapters.length) * 100).round();
  }

  Future<void> _toggleChapter(ChapterWithProgressModel chapter) async {
    final id = chapter.id;
    final willExpand = !_expanded.contains(id);

    setState(() {
      if (willExpand) {
        _expanded.add(id);
        _activeTab.putIfAbsent(id, () => 0);
      } else {
        _expanded.remove(id);
      }
    });

    if (!willExpand) return;
    if (_chapterContent.containsKey(id)) return;

    setState(() => _loadingContent.add(id));
    try {
      final content =
          await TextbookService.getChapterContent(textbook!.id, id);
      if (!mounted) return;
      if (content != null) {
        setState(() {
          _chapterContent[id] = content;
        });
      }
    } catch (e) {
      debugPrint('Error loading chapter $id content: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingContent.remove(id));
      }
    }
  }

  Future<void> _markComplete(ChapterWithProgressModel chapter) async {
    final ok = await TextbookService.updateChapterProgress(
        textbook!.id, chapter.id, 100, 'completed');
    if (!ok) return;

    // Optimistically update locally
    setState(() {
      chapter.progress = ChapterProgressModel(
        status: 'completed',
        percentage: 100,
        lastViewedAt: DateTime.now().toIso8601String(),
      );
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Chapter marked as complete!'),
            backgroundColor: Color(0xFF10B981)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (textbook == null) {
      return Scaffold(
        backgroundColor: backgroundWhite(),
        appBar: AppBar(
            title: const Text('Textbook'),
            backgroundColor: Colors.white,
            elevation: 0),
        body: const Center(child: Text('Textbook not found')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _getData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _topBar()),
              SliverToBoxAdapter(child: _hero()),
              SliverToBoxAdapter(child: _statsRow()),
              if (isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (chapters.isEmpty)
                SliverToBoxAdapter(child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _chapterCard(chapters[i], i + 1),
                      childCount: chapters.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────── Header / Hero ───────────
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 26),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text('Textbook Details',
                style: style18Bold().copyWith(fontSize: 18),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ),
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
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF6366F1).withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (textbook!.imageCover.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: textbook!.imageCover,
                    width: 56,
                    height: 70,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _heroBookFallback(),
                    placeholder: (_, __) => _heroBookFallback(),
                  ),
                )
              else
                _heroBookFallback(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(textbook!.title,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.science,
                            size: 12, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                              (textbook!.subjectName ?? '').isNotEmpty
                                  ? textbook!.subjectName!
                                  : textbook!.standardName,
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('$_overallProgress%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const Text('Progress',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 10)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$_completedChapters / ${chapters.length} chapters completed',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (_overallProgress / 100).clamp(0.0, 1.0).toDouble(),
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroBookFallback() {
    return Container(
      width: 56,
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book, color: Colors.white70, size: 26),
    );
  }

  // ─────────── Stats ───────────
  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        children: [
          Expanded(
              child: _statCard('${chapters.length}', 'Chapters',
                  Icons.list_alt, const Color(0xFF8B5CF6))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalMedia', 'Media',
                  Icons.perm_media, const Color(0xFF10B981))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalAssignments', 'Assignments',
                  Icons.assignment, const Color(0xFFF59E0B))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$totalQuizzes', 'Quizzes',
                  Icons.quiz, const Color(0xFF3B82F6))),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value, style: style14Bold().copyWith(fontSize: 17)),
          const SizedBox(height: 2),
          Text(label,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  // ─────────── Chapter card ───────────
  Widget _chapterCard(ChapterWithProgressModel chapter, int index) {
    final expanded = _expanded.contains(chapter.id);
    final isCompleted = chapter.progress?.status == 'completed';
    final isInProgress = chapter.progress?.status == 'in-progress';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _toggleChapter(chapter),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: isCompleted
                    ? const Border(
                        left: BorderSide(color: Color(0xFF10B981), width: 4))
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? const Color(0xFF10B981)
                          : const Color(0xFF6366F1),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: isCompleted
                        ? const Icon(Icons.check,
                            color: Colors.white, size: 16)
                        : Text('$index',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(chapter.title,
                            style: style16Bold().copyWith(fontSize: 14),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        if (chapter.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(HtmlUtils.stripAndLimit(chapter.description,
                              maxLength: 70),
                              style: style12Regular().copyWith(
                                  color: Colors.grey[600], fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _statusPill(isCompleted, isInProgress),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (chapter.mediaCount > 0)
                            _countBadge(chapter.mediaCount,
                                const Color(0xFF8B5CF6)),
                          if (chapter.assignmentsCount > 0)
                            _countBadge(chapter.assignmentsCount,
                                const Color(0xFFF59E0B)),
                          if (chapter.quizzesCount > 0)
                            _countBadge(chapter.quizzesCount,
                                const Color(0xFF3B82F6)),
                          Icon(
                              expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: Colors.grey[500],
                              size: 18),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (expanded) _chapterBody(chapter),
        ],
      ),
    );
  }

  Widget _statusPill(bool completed, bool inProgress) {
    if (completed) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text('Completed',
            style: TextStyle(
                color: Color(0xFF047857),
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      );
    }
    if (inProgress) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFF6366F1).withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text('In Progress',
            style: TextStyle(
                color: Color(0xFF4F46E5),
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('Not Started',
          style: TextStyle(
              color: Colors.grey[700],
              fontSize: 10,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _countBadge(int count, Color color) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text('$count',
          style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold)),
    );
  }

  // ─────────── Chapter body (tabs) ───────────
  Widget _chapterBody(ChapterWithProgressModel chapter) {
    final loading = _loadingContent.contains(chapter.id);
    final content = _chapterContent[chapter.id];
    final tabIndex = _activeTab[chapter.id] ?? 0;

    if (loading && content == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (content == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Text('Could not load chapter content',
              style: style12Regular().copyWith(color: Colors.grey[600])),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1),
          const SizedBox(height: 10),
          // Tabs
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _tabChip('Media (${content.media.length})', 0, tabIndex,
                  chapter.id),
              _tabChip('Assignments (${content.assignments.length})', 1,
                  tabIndex, chapter.id),
              _tabChip(
                  'Quizzes (${content.quizzes.length})', 2, tabIndex,
                  chapter.id),
            ],
          ),
          const SizedBox(height: 12),
          if (tabIndex == 0) _mediaTab(chapter, content),
          if (tabIndex == 1) _assignmentsTab(content),
          if (tabIndex == 2) _quizzesTab(content),
        ],
      ),
    );
  }

  Widget _tabChip(String label, int index, int active, int chapterId) {
    final selected = active == index;
    return GestureDetector(
      onTap: () => setState(() => _activeTab[chapterId] = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? const Color(0xFF6366F1) : Colors.grey[300]!),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : Colors.grey[700],
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ─────────── Media tab ───────────
  Widget _mediaTab(ChapterWithProgressModel chapter,
      ChapterContentModel content) {
    final isCompleted = chapter.progress?.status == 'completed';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (content.media.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text('No media files in this chapter.',
                style: style12Regular().copyWith(color: Colors.grey[600])),
          )
        else
          ...content.media.map(_mediaTopicCard),
        // Mark complete / Open full chapter
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      ChapterContentPage.pageName,
                      arguments: {
                        'textbookId': textbook!.id,
                        'chapterId': chapter.id,
                        'chapterTitle': chapter.title,
                      },
                    ).then((_) => _getData());
                  },
                  icon: const Icon(Icons.open_in_full, size: 14),
                  label: const Text('Open Chapter',
                      style: TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6366F1),
                    side:
                        const BorderSide(color: Color(0xFF6366F1)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed:
                      isCompleted ? null : () => _markComplete(chapter),
                  icon: Icon(
                      isCompleted
                          ? Icons.check_circle
                          : Icons.check,
                      size: 14),
                  label: Text(
                      isCompleted ? 'Completed' : 'Mark Complete',
                      style: const TextStyle(fontSize: 11)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted
                        ? Colors.grey[400]
                        : const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _mediaTopicCard(ChapterMediaModel media) {
    final topicTitle = media.description.isNotEmpty
        ? HtmlUtils.stripAndLimit(media.description, maxLength: 60)
        : 'Topic';
    final itemCount = media.videos.length +
        media.pdfs.length +
        media.images.length +
        media.externalVideos.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: thumbnail + title + count
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10)),
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                if (media.thumbnail.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: CachedNetworkImage(
                      imageUrl: media.thumbnail,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _mediaFallbackIcon(),
                      placeholder: (_, __) => _mediaFallbackIcon(),
                    ),
                  )
                else
                  _mediaFallbackIcon(),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(topicTitle,
                          style: style14Bold().copyWith(fontSize: 13),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                      Text('$itemCount item${itemCount == 1 ? '' : 's'}',
                          style: style12Regular().copyWith(
                              color: Colors.grey[600], fontSize: 10)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (media.description.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(HtmlUtils.stripTags(media.description),
                        style: style12Regular()
                            .copyWith(color: Colors.grey[700])),
                  ),
                if (media.videos.isNotEmpty || media.externalVideos.isNotEmpty)
                  _mediaActionRow(
                    icon: Icons.play_arrow,
                    iconColor: Colors.red,
                    label:
                        '${media.videos.length + media.externalVideos.length} Video${(media.videos.length + media.externalVideos.length) > 1 ? 's' : ''}',
                    onTap: () => _openVideoViewer(media),
                  ),
                if (media.pdfs.isNotEmpty)
                  _mediaActionRow(
                    icon: Icons.picture_as_pdf,
                    iconColor: Colors.orange,
                    label:
                        '${media.pdfs.length} PDF${media.pdfs.length > 1 ? 's' : ''}',
                    onTap: () {
                      nextRoute('pdf_viewer',
                          arguments: [
                            media.pdfs.first,
                            media.pdfs.first.split('/').last
                          ]);
                    },
                  ),
                if (media.images.isNotEmpty)
                  _imageStrip(media.images),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mediaFallbackIcon() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.menu_book,
          color: Color(0xFF1565C0), size: 20),
    );
  }

  Widget _mediaActionRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: iconColor, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Icon(icon, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: style14Regular().copyWith(fontSize: 12)),
              ),
              Icon(Icons.chevron_right,
                  color: Colors.grey[400], size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageStrip(List<String> images) {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CachedNetworkImage(
              imageUrl: images[i],
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey[200],
                  alignment: Alignment.center,
                  child: Icon(Icons.broken_image,
                      color: Colors.grey[500], size: 20)),
            ),
          ),
        ),
      ),
    );
  }

  void _openVideoViewer(ChapterMediaModel media) {
    // Reuse the existing inline-video player flow from chapter_content_page.
    // We simply navigate to the full chapter page for the richest player UX.
    Navigator.pushNamed(
      context,
      ChapterContentPage.pageName,
      arguments: {
        'textbookId': textbook!.id,
        'chapterId': _chapterIdForMedia(media.id),
        'chapterTitle': _chapterTitleForMedia(media.id),
      },
    );
  }

  int? _chapterIdForMedia(int mediaId) {
    for (final entry in _chapterContent.entries) {
      if (entry.value.media.any((m) => m.id == mediaId)) return entry.key;
    }
    return null;
  }

  String? _chapterTitleForMedia(int mediaId) {
    final id = _chapterIdForMedia(mediaId);
    if (id == null) return null;
    return chapters.firstWhere((c) => c.id == id).title;
  }

  // ─────────── Assignments tab ───────────
  Widget _assignmentsTab(ChapterContentModel content) {
    if (content.assignments.isEmpty) {
      return Text('No assignments in this chapter.',
          style: style12Regular().copyWith(color: Colors.grey[600]));
    }
    return Column(
      children: content.assignments.map((a) {
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              TextbookAssignmentDetailPage.pageName,
              arguments: {'assignmentId': a.id},
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.assignment,
                      color: Color(0xFFF59E0B), size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title,
                          style: style14Bold().copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text('Max: ${a.maxGrade}',
                          style: style12Regular().copyWith(
                              color: Colors.grey[600], fontSize: 11)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right,
                    color: Colors.grey[400], size: 18),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ─────────── Quizzes tab ───────────
  Widget _quizzesTab(ChapterContentModel content) {
    if (content.quizzes.isEmpty) {
      return Text('No quizzes in this chapter.',
          style: style12Regular().copyWith(color: Colors.grey[600]));
    }
    return Column(
      children: content.quizzes.map((q) {
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(
              context,
              TextbookQuizPage.pageName,
              arguments: {'quizId': q.id},
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(Icons.quiz,
                      color: Color(0xFF3B82F6), size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q.title,
                          style: style14Bold().copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text('${q.totalQuestions} Q',
                              style: style12Regular().copyWith(
                                  color: Colors.grey[600], fontSize: 11)),
                          if (q.timeLimit > 0) ...[
                            const SizedBox(width: 10),
                            Icon(Icons.access_time,
                                size: 11, color: Colors.grey[600]),
                            const SizedBox(width: 2),
                            Text('${q.timeLimit} min',
                                style: style12Regular().copyWith(
                                    color: Colors.grey[600],
                                    fontSize: 11)),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow,
                    color: Color(0xFF3B82F6), size: 22),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.menu_book, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('No chapters available',
                style: style14Regular().copyWith(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
