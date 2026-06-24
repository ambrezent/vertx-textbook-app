import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webinar/app/pages/teacher/teacher_assignment_submissions_page.dart';
import 'package:webinar/app/pages/teacher/teacher_quiz_results_page.dart';
import 'package:webinar/app/services/textbook_service/teacher_auth_service.dart';
import 'package:webinar/app/widgets/main_widget/home_widget/single_course_widget/pod_video_player.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/constants.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/utils/util.dart';

class TeacherTextbookDetailPage extends StatefulWidget {
  static const String pageName = '/teacher-textbook-detail';
  const TeacherTextbookDetailPage({super.key});

  @override
  State<TeacherTextbookDetailPage> createState() => _TeacherTextbookDetailPageState();
}

class _TeacherTextbookDetailPageState extends State<TeacherTextbookDetailPage> {
  bool isLoading = true;
  Map<String, dynamic>? textbookData;
  List<dynamic> chapters = [];
  int? textbookId;
  String textbookTitle = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) return;

    textbookId = args['textbookId'];
    textbookTitle = args['title'] ?? 'Textbook';

    setState(() => isLoading = true);

    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson(
        '${Constants.baseUrl}textbook/teacher/textbooks/$textbookId/detail',
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          setState(() {
            textbookData = responseData['data'];
            chapters = responseData['data']['chapters'] ?? [];
          });
        }
      }
    } catch (e) {
      print('Error loading textbook details: $e');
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
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      textbookTitle,
                      style: style16Bold().copyWith(fontSize: 18),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            space(8),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : chapters.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.book_outlined, size: 64, color: Colors.grey[300]),
                              space(12),
                              Text('No chapters found', style: style14Regular().copyWith(color: Colors.grey)),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              // Textbook info card
                              if (textbookData != null)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [bluePrimary(), bluePrimary().withOpacity(0.8)],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        textbookData!['title'] ?? '',
                                        style: style16Bold().copyWith(color: Colors.white),
                                      ),
                                      if (textbookData!['description'] != null && textbookData!['description'].toString().isNotEmpty) ...[
                                        space(8),
                                        Text(
                                          HtmlUtils.stripTags(textbookData!['description']),
                                          style: style12Regular().copyWith(color: Colors.white70),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                      space(12),
                                      Row(
                                        children: [
                                          _infoTag(Icons.book, '${chapters.length} Chapters'),
                                          const SizedBox(width: 12),
                                          if (textbookData!['subject_name'] != null)
                                            _infoTag(Icons.subject, textbookData!['subject_name']),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                              // Chapters header
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text('Chapters', style: style16Bold()),
                              ),

                              // Chapters list
                              ...chapters.asMap().entries.map((entry) {
                                final index = entry.key;
                                final chapter = entry.value;
                                return _buildChapterCard(chapter, index);
                              }),

                              space(20),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTag(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildChapterCard(Map<String, dynamic> chapter, int index) {
    final mediaCount = chapter['media_count'] ?? 0;
    final quizzesCount = chapter['quizzes_count'] ?? 0;
    final assignmentsCount = chapter['assignments_count'] ?? 0;

    return GestureDetector(
      onTap: () {
        // Navigate to chapter content detail
        nextRoute(TeacherChapterDetailPage.pageName, arguments: {
          'textbookId': textbookId,
          'chapterId': chapter['id'],
          'chapterTitle': chapter['title'] ?? 'Chapter ${index + 1}',
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            // Chapter number
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bluePrimary().withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                '${index + 1}',
                style: style16Bold().copyWith(color: bluePrimary()),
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
                  Row(
                    children: [
                      if (mediaCount > 0)
                        _chipBadge(Icons.video_library, '$mediaCount media', Colors.blue),
                      if (quizzesCount > 0) ...[
                        if (mediaCount > 0) const SizedBox(width: 8),
                        _chipBadge(Icons.quiz, '$quizzesCount quizzes', Colors.orange),
                      ],
                      if (assignmentsCount > 0) ...[
                        if (mediaCount > 0 || quizzesCount > 0) const SizedBox(width: 8),
                        _chipBadge(Icons.assignment, '$assignmentsCount', Colors.purple),
                      ],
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
  }

  Widget _chipBadge(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
      ],
    );
  }
}


/// Chapter detail page for teacher view
class TeacherChapterDetailPage extends StatefulWidget {
  static const String pageName = '/teacher-chapter-detail';
  const TeacherChapterDetailPage({super.key});

  @override
  State<TeacherChapterDetailPage> createState() => _TeacherChapterDetailPageState();
}

class _TeacherChapterDetailPageState extends State<TeacherChapterDetailPage> with SingleTickerProviderStateMixin {
  bool isLoading = true;
  Map<String, dynamic>? chapterData;
  List<dynamic> media = [];
  List<dynamic> quizzes = [];
  List<dynamic> assignments = [];
  String chapterTitle = '';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) return;

    final textbookId = args['textbookId'];
    final chapterId = args['chapterId'];
    chapterTitle = args['chapterTitle'] ?? 'Chapter';

    setState(() => isLoading = true);

    try {
      final headers = await TeacherAuthService.getHeaders();
      final response = await getRawJson(
        '${Constants.baseUrl}textbook/teacher/textbooks/$textbookId/chapters/$chapterId',
        headers: headers,
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'];
          setState(() {
            chapterData = data;
            media = data['media'] ?? [];
            quizzes = data['quizzes'] ?? [];
            assignments = data['assignments'] ?? [];
          });
        }
      }
    } catch (e) {
      print('Error loading chapter: $e');
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      chapterTitle,
                      style: style16Bold().copyWith(fontSize: 18),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            if (!isLoading) ...[
              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: bluePrimary(),
                unselectedLabelColor: Colors.grey,
                indicatorColor: bluePrimary(),
                tabs: [
                  Tab(text: 'Media (${media.length})'),
                  Tab(text: 'Quizzes (${quizzes.length})'),
                  Tab(text: 'Assignments (${assignments.length})'),
                ],
              ),
            ],

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildMediaTab(),
                        _buildQuizzesTab(),
                        _buildAssignmentsTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Track which video is currently playing inline
  String? _playingVideoUrl;
  String? _playingVideoSource; // 'mp4', 'youtube', 'vimeo'

  Widget _buildMediaTab() {
    if (media.isEmpty) {
      return _emptyState(Icons.video_library_outlined, 'No media content');
    }

    List<Widget> items = [];
    for (int i = 0; i < media.length; i++) {
      final m = media[i];
      final description = m['description'] ?? '';
      final videos = (m['videos'] as List?) ?? [];
      final videoDurations = (m['video_durations'] as List?) ?? [];
      final externalVideos = (m['external_videos'] as List?) ?? [];
      final pdfs = (m['pdfs'] as List?) ?? [];
      final images = (m['images'] as List?) ?? [];

      if (description.isNotEmpty) {
        items.add(Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 4),
          child: Text(description, style: style14Bold().copyWith(color: Colors.grey[800])),
        ));
      }

      // Direct MP4 videos — show thumbnails with inline player
      for (int v = 0; v < videos.length; v++) {
        final videoUrl = videos[v].toString();
        final duration = v < videoDurations.length ? videoDurations[v].toString() : '';
        final isPlaying = _playingVideoUrl == videoUrl && _playingVideoSource == 'mp4';

        items.add(Container(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isPlaying ? Colors.red.withOpacity(0.5) : Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail or inline player
              if (isPlaying)
                _InlineVideoPlayer(
                  key: ValueKey(videoUrl),
                  videoUrl: videoUrl,
                  onClose: () => setState(() {
                    _playingVideoUrl = null;
                    _playingVideoSource = null;
                  }),
                )
              else
                GestureDetector(
                  onTap: () => setState(() {
                    _playingVideoUrl = videoUrl;
                    _playingVideoSource = 'mp4';
                  }),
                  child: _videoThumbnail(
                    label: 'Video ${v + 1}',
                    duration: duration,
                    color: Colors.red,
                    icon: Icons.play_circle_fill,
                  ),
                ),
              // Info row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.videocam, size: 16, color: Colors.red[400]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('Video ${v + 1}', style: style14Bold()),
                    ),
                    if (duration.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(duration, style: style12Regular().copyWith(color: Colors.grey[600])),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ));
      }

      // External videos (YouTube/Vimeo) — show thumbnail with inline player
      for (int v = 0; v < externalVideos.length; v++) {
        final extVideo = externalVideos[v];
        final url = extVideo is Map ? (extVideo['url'] ?? '') : extVideo.toString();
        final urlStr = url.toString();
        final isYoutube = urlStr.contains('youtube') || urlStr.contains('youtu.be');
        final isVimeo = urlStr.contains('vimeo');
        final source = isYoutube ? 'youtube' : isVimeo ? 'vimeo' : 'other';
        final label = isYoutube ? 'YouTube' : isVimeo ? 'Vimeo' : 'External';
        final ytThumb = _getYouTubeThumbnail(urlStr);
        final isPlaying = _playingVideoUrl == urlStr && _playingVideoSource == source;

        items.add(Container(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isPlaying ? (isYoutube ? Colors.red : Colors.blue).withOpacity(0.5) : Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isPlaying)
                SizedBox(
                  height: 220,
                  child: PodVideoPlayerDev(urlStr, source, Constants.contentRouteObserver),
                )
              else
                GestureDetector(
                  onTap: () => setState(() {
                    _playingVideoUrl = urlStr;
                    _playingVideoSource = source;
                  }),
                  child: ytThumb != null
                      ? Stack(
                          children: [
                            Image.network(
                              ytThumb,
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _videoThumbnail(
                                label: '$label Video ${v + 1}',
                                duration: '',
                                color: isYoutube ? Colors.red : Colors.blue,
                                icon: Icons.ondemand_video,
                              ),
                            ),
                            Positioned.fill(
                              child: Container(
                                color: Colors.black.withOpacity(0.3),
                                child: Center(
                                  child: Container(
                                    width: 56, height: 56,
                                    decoration: BoxDecoration(
                                      color: (isYoutube ? Colors.red : Colors.blue).withOpacity(0.9),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : _videoThumbnail(
                          label: '$label Video ${v + 1}',
                          duration: '',
                          color: isYoutube ? Colors.red : Colors.blue,
                          icon: Icons.ondemand_video,
                        ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Icon(isYoutube ? Icons.play_circle : Icons.ondemand_video, size: 16, color: isYoutube ? Colors.red : Colors.blue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('$label Video ${v + 1}', style: style14Bold()),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (isYoutube ? Colors.red : Colors.blue).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isYoutube ? Colors.red : Colors.blue)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ));
      }

      // PDFs
      for (int p = 0; p < pdfs.length; p++) {
        final url = pdfs[p].toString();
        items.add(_nonVideoMediaCard(
          icon: Icons.picture_as_pdf,
          color: Colors.orange,
          title: 'PDF ${p + 1}',
          subtitle: url.split('/').last,
          onTap: () => nextRoute('pdf_viewer', arguments: [url, url.split('/').last]),
        ));
      }

      // Images — show thumbnail grid
      if (images.isNotEmpty) {
        items.add(Container(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image thumbnail grid
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(8),
                  itemCount: images.length,
                  itemBuilder: (ctx, idx) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (_) => _TeacherImageGallery(
                            imageUrls: images.map((img) => img.toString()).toList(),
                            title: description.isNotEmpty ? description : 'Images',
                            initialIndex: idx,
                          ),
                        ));
                      },
                      child: Container(
                        width: 140,
                        margin: const EdgeInsets.only(right: 8),
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[100],
                        ),
                        child: Image.network(
                          images[idx].toString(),
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                          },
                          errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.photo_library, size: 16, color: Colors.green[600]),
                    const SizedBox(width: 6),
                    Text('${images.length} Image${images.length > 1 ? 's' : ''}', style: style14Bold()),
                  ],
                ),
              ),
            ],
          ),
        ));
      }
    }

    if (items.isEmpty) {
      return _emptyState(Icons.video_library_outlined, 'No media files');
    }

    return ListView(padding: const EdgeInsets.all(16), children: items);
  }

  String? _getYouTubeThumbnail(String url) {
    String? videoId;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtube.com')) {
      videoId = uri.queryParameters['v'];
    } else if (uri.host.contains('youtu.be')) {
      videoId = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (videoId != null && videoId.isNotEmpty) {
      return 'https://img.youtube.com/vi/$videoId/hqdefault.jpg';
    }
    return null;
  }

  Widget _videoThumbnail({
    required String label,
    required String duration,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned(
            right: -20, bottom: -20,
            child: Icon(icon, size: 120, color: color.withOpacity(0.08)),
          ),
          // Play button center
          Center(
            child: Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: color.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, spreadRadius: 2)],
              ),
              child: const Icon(Icons.play_arrow, color: Colors.white, size: 40),
            ),
          ),
          // Duration badge
          if (duration.isNotEmpty)
            Positioned(
              bottom: 10, right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(duration, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ),
          // Label
          Positioned(
            top: 10, left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nonVideoMediaCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: style14Bold()),
                  space(2),
                  Text(subtitle, style: style12Regular().copyWith(color: Colors.grey[600]), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            Icon(Icons.open_in_new, color: color, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizzesTab() {
    if (quizzes.isEmpty) {
      return _emptyState(Icons.quiz_outlined, 'No quizzes');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: quizzes.length,
      itemBuilder: (context, index) {
        final quiz = quizzes[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => TeacherQuizResultsPage(
                quizId: quiz['id'],
                quizTitle: quiz['title'] ?? 'Quiz',
              ),
            ));
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.quiz, color: Colors.orange, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quiz['title'] ?? 'Quiz', style: style14Bold()),
                      space(4),
                      Row(
                        children: [
                          Text('${quiz['total_questions'] ?? 0} questions', style: style12Regular().copyWith(color: Colors.grey[600])),
                          const SizedBox(width: 12),
                          Text('${quiz['total_marks'] ?? 0} marks', style: style12Regular().copyWith(color: Colors.grey[600])),
                          if (quiz['time_limit'] != null && quiz['time_limit'] > 0) ...[
                            const SizedBox(width: 12),
                            Text('${quiz['time_limit']} min', style: style12Regular().copyWith(color: Colors.grey[600])),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.bar_chart, color: Colors.orange[300], size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAssignmentsTab() {
    if (assignments.isEmpty) {
      return _emptyState(Icons.assignment_outlined, 'No assignments');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assignments.length,
      itemBuilder: (context, index) {
        final assignment = assignments[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => TeacherAssignmentSubmissionsPage(
                assignmentId: assignment['id'],
                assignmentTitle: assignment['title'] ?? 'Assignment',
              ),
            ));
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.assignment, color: Colors.purple, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(assignment['title'] ?? 'Assignment', style: style14Bold()),
                      space(4),
                      Row(
                        children: [
                          Text('Max: ${assignment['max_grade'] ?? 0}', style: style12Regular().copyWith(color: Colors.grey[600])),
                          if (assignment['deadline'] != null) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.calendar_today, size: 12, color: Colors.red[400]),
                            const SizedBox(width: 3),
                            Text('${assignment['deadline']}', style: style12Regular().copyWith(color: Colors.red[400])),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.grading, color: Colors.purple[300], size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mediaTypeChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _emptyState(IconData icon, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[300]),
          space(12),
          Text(message, style: style14Regular().copyWith(color: Colors.grey)),
        ],
      ),
    );
  }
}

/// Inline video player widget that plays MP4 videos within the page
class _InlineVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final VoidCallback onClose;

  const _InlineVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.onClose,
  });

  @override
  State<_InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<_InlineVideoPlayer> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _videoController.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoController,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        aspectRatio: _videoController.value.aspectRatio,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Error: $errorMessage', style: const TextStyle(color: Colors.white), textAlign: TextAlign.center),
            ),
          );
        },
      );
      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e.toString(); });
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // Close button row
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 22),
                onPressed: widget.onClose,
              ),
            ],
          ),
          if (_isLoading)
            const SizedBox(height: 200, child: Center(child: CircularProgressIndicator(color: Colors.white)))
          else if (_error != null)
            SizedBox(height: 200, child: Center(child: Text('Error loading video', style: TextStyle(color: Colors.red[300]))))
          else if (_chewieController != null)
            AspectRatio(
              aspectRatio: _videoController.value.aspectRatio,
              child: Chewie(controller: _chewieController!),
            ),
        ],
      ),
    );
  }
}

/// Image gallery for teacher
class _TeacherImageGallery extends StatelessWidget {
  final List<String> imageUrls;
  final String title;
  final int initialIndex;

  const _TeacherImageGallery({
    required this.imageUrls,
    required this.title,
    this.initialIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                imageUrls[index],
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator(color: Colors.white));
                },
                errorBuilder: (context, error, stack) {
                  return const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 60));
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
