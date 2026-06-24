import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/app/widgets/main_widget/home_widget/single_course_widget/pod_video_player.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/common/utils/constants.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_book_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_assignment_detail_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_quiz_page.dart';

class ChapterContentPage extends StatefulWidget {
  static const String pageName = '/chapter_content';
  const ChapterContentPage({super.key});

  @override
  State<ChapterContentPage> createState() => _ChapterContentPageState();
}

class _ChapterContentPageState extends State<ChapterContentPage> {
  int? textbookId;
  int? chapterId;
  String? chapterTitle;
  ChapterContentModel? chapterContent;
  bool isLoading = false;
  bool _isMarkedComplete = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getData();
    });
  }

  Future<void> _getData() async {
    if (ModalRoute.of(context)?.settings.arguments != null) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      print(args);
      textbookId = args['textbookId'] as int;
      chapterId = args['chapterId'] as int;
      chapterTitle = args['chapterTitle'] as String?;

      setState(() {
        isLoading = true;
      });

      try {
        final content = await TextbookService.getChapterContent(textbookId!, chapterId!);
        setState(() {
          chapterContent = content;
          isLoading = false;
        });

        // Update progress when viewing chapter
        if (content != null) {
          if (content.progress?.status == 'completed') {
            _isMarkedComplete = true; // Already completed, don't re-trigger
          } else {
            _updateProgress(50, 'in-progress');
          }
        }
      } catch (e) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _updateProgress(double percentage, String status) async {
    if (textbookId != null && chapterId != null) {
      await TextbookService.updateChapterProgress(
        textbookId!,
        chapterId!,
        percentage,
        status,
      );
    }
  }

  /// Called when a video finishes playing — auto-mark chapter as complete
  void _onVideoCompleted() {
    if (!_isMarkedComplete && mounted) {
      _isMarkedComplete = true;
      _updateProgress(100, 'completed');
      setState(() {
        if (chapterContent?.progress != null) {
          chapterContent!.progress!.status = 'completed';
          chapterContent!.progress!.percentage = 100;
        }
      });
      showSnackBar(ErrorEnum.success, 'Chapter marked as complete!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      appBar: AppBar(
        title: Text(chapterTitle ?? 'Chapter Content'),
        backgroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: style18Bold().copyWith(color: Colors.black),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: isLoading
          ? _buildShimmer()
          : chapterContent == null
              ? const Center(child: Text('Failed to load chapter content'))
              : _buildContent(),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: padding(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Chapter Description
          if (chapterContent!.description.isNotEmpty) ...[
            Text(
              HtmlUtils.stripTags(chapterContent!.description),
              style: style14Regular().copyWith(color: greyText()),
            ),
            space(20),
          ],

          // Progress Indicator
          if (chapterContent!.progress != null) ...[
            _buildProgressSection(),
            space(20),
          ],

          // Media Section
          if (chapterContent!.media.isNotEmpty) ...[
            _buildMediaSection(),
            space(20),
          ],

          // Quizzes Section
          if (chapterContent!.quizzes.isNotEmpty) ...[
            _buildQuizzesSection(),
            space(20),
          ],

          // Assignments Section
          if (chapterContent!.assignments.isNotEmpty) ...[
            _buildAssignmentsSection(),
            space(20),
          ],

          // Mark as Complete Button
          if (chapterContent!.progress?.status != 'completed') ...[
            _buildCompleteButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    final progress = chapterContent!.progress!;
    return Container(
      padding: padding(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: greyF0,
        borderRadius: borderRadius(radius: 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Progress',
                style: style14Bold(),
              ),
              Text(
                '${progress.percentage.toInt()}%',
                style: style14Bold().copyWith(color: purplePrimary()),
              ),
            ],
          ),
          space(8),
          LinearProgressIndicator(
            value: progress.percentage / 100,
            backgroundColor: greyE7,
            valueColor: AlwaysStoppedAnimation<Color>(purplePrimary()),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildMediaSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Learning Materials',
          style: style18Bold(),
        ),
        space(12),
        ...chapterContent!.media
            .where((media) => media.description.isNotEmpty || media.hasVideos || media.hasImages || media.hasPdfs || media.externalVideos.isNotEmpty)
            .map((media) => _buildMediaCard(media)).toList(),
      ],
    );
  }

  Widget _buildMediaCard(ChapterMediaModel media) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: greyE7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Show thumbnail if available
          if (media.thumbnail.isNotEmpty) ...[
            GestureDetector(
              onTap: () {
                if (media.hasVideos || media.externalVideos.isNotEmpty) {
                  _openMediaViewer('videos', media);
                }
              },
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl: media.thumbnail,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 180,
                      color: greyF0,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 180,
                      color: greyF0,
                      child: Icon(Icons.image_not_supported, color: greyCC, size: 40),
                    ),
                  ),
                  if (media.hasVideos || media.externalVideos.isNotEmpty)
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          Padding(
            padding: padding(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Play/View buttons first
                Row(
                  children: [
                    if (media.hasVideos || media.externalVideos.isNotEmpty) ...[
                      _buildMediaButton(
                        icon: Icons.play_circle_outline,
                        label: '${media.videos.length + media.externalVideos.length} Video${(media.videos.length + media.externalVideos.length) > 1 ? 's' : ''}',
                        color: Colors.red,
                        onTap: () {
                          _openMediaViewer('videos', media);
                        },
                      ),
                      space(0, width: 10),
                    ],
                    if (media.hasImages) ...[
                      _buildMediaButton(
                        icon: Icons.image_outlined,
                        label: '${media.images.length} Image${media.images.length > 1 ? 's' : ''}',
                        color: Colors.blue,
                        onTap: () {
                          _openMediaViewer('images', media);
                        },
                      ),
                      space(0, width: 10),
                    ],
                    if (media.hasPdfs) ...[
                      _buildMediaButton(
                        icon: Icons.picture_as_pdf_outlined,
                        label: '${media.pdfs.length} PDF${media.pdfs.length > 1 ? 's' : ''}',
                        color: Colors.orange,
                        onTap: () {
                          _openMediaViewer('pdfs', media);
                        },
                      ),
                    ],
                  ],
                ),
                // Topic title + description shown BELOW the content viewer
                if (media.description.isNotEmpty) ...[
                  space(12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE9ECEF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.bookmark, size: 16, color: purplePrimary()),
                            const SizedBox(width: 6),
                            Text(
                              'Topic Details',
                              style: style12Bold().copyWith(color: const Color(0xFF343A40)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          HtmlUtils.stripTags(media.description),
                          style: style14Regular().copyWith(
                            color: const Color(0xFF6C757D),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: borderRadius(radius: 8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 20),
              space(0, width: 5),
              Flexible(
                child: Text(
                  label,
                  style: style12Medium().copyWith(color: color),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openMediaViewer(String type, ChapterMediaModel media) {
    switch (type) {
      case 'videos':
        // Merge uploaded + external direct MP4 videos
        final allVideoUrls = <String>[...media.videos];
        final allDurations = <String>[...media.videoDurations];

        // Add external direct MP4 videos to Chewie player
        for (final ext in media.externalVideos) {
          if (ext.isDirectVideo) {
            allVideoUrls.add(ext.url);
            allDurations.add(ext.durationLabel);
          }
        }

        // Collect YouTube/Vimeo links — play IN-APP
        final youtubeVimeoLinks = media.externalVideos.where((v) => !v.isDirectVideo).toList();

        if (allVideoUrls.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _TextbookVideoPlayer(
                videoUrls: allVideoUrls,
                videoDurations: allDurations,
                externalLinks: youtubeVimeoLinks,
                title: media.description.isNotEmpty ? media.description : 'Video',
                onVideoCompleted: _onVideoCompleted,
              ),
            ),
          );
        } else if (youtubeVimeoLinks.isNotEmpty) {
          // Only YouTube/Vimeo — play first one in-app
          final ext = youtubeVimeoLinks.first;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _InAppExternalVideoPlayer(
                url: ext.url,
                source: ext.isYoutube ? 'youtube' : 'vimeo',
                title: media.description.isNotEmpty ? media.description : 'Video',
                onVideoCompleted: _onVideoCompleted,
              ),
            ),
          );
        }
        break;
      case 'images':
        if (media.images.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => _ImageGalleryPage(
                imageUrls: media.images,
                title: media.description ?? 'Images',
              ),
            ),
          );
        }
        break;
      case 'pdfs':
        if (media.pdfs.isNotEmpty) {
          nextRoute(
            'pdf_viewer',
            arguments: [media.pdfs.first, media.pdfs.first.split('/').last],
          );
        }
        break;
    }
  }

  Widget _buildQuizzesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quizzes',
          style: style18Bold(),
        ),
        space(12),
        ...chapterContent!.quizzes.map((quiz) => _buildQuizCard(quiz)).toList(),
      ],
    );
  }

  Widget _buildQuizCard(TextbookQuizModel quiz) {
    return GestureDetector(
      onTap: () {
        // Navigate to quiz page
        _startQuiz(quiz.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: padding(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius(radius: 12),
          border: Border.all(color: purplePrimary().withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: purplePrimary().withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: purplePrimary().withOpacity(0.1),
                borderRadius: borderRadius(radius: 10),
              ),
              child: Icon(
                Icons.quiz_outlined,
                color: purplePrimary(),
                size: 24,
              ),
            ),
            space(0, width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz.title,
                    style: style14Bold(),
                  ),
                  space(4),
                  Row(
                    children: [
                      Icon(Icons.help_outline, size: 14, color: greyText()),
                      space(0, width: 4),
                      Text(
                        '${quiz.totalQuestions} Questions',
                        style: style12Regular().copyWith(color: greyText()),
                      ),
                      space(0, width: 10),
                      Icon(Icons.access_time, size: 14, color: greyText()),
                      space(0, width: 4),
                      Text(
                        '${quiz.timeLimit} mins',
                        style: style12Regular().copyWith(color: greyText()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: purplePrimary(),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _startQuiz(int quizId) {
    Navigator.pushNamed(
      context,
      TextbookQuizPage.pageName,
      arguments: {'quizId': quizId},
    );
  }

  Widget _buildAssignmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assignments',
          style: style18Bold(),
        ),
        space(12),
        ...chapterContent!.assignments.map((assignment) => _buildAssignmentCard(assignment)).toList(),
      ],
    );
  }

  Widget _buildAssignmentCard(TextbookAssignmentModel assignment) {
    return GestureDetector(
      onTap: () {
        // Navigate to assignment page
        _viewAssignment(assignment.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: padding(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: borderRadius(radius: 12),
          border: Border.all(color: bluePrimary().withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: bluePrimary().withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: bluePrimary().withOpacity(0.1),
                borderRadius: borderRadius(radius: 10),
              ),
              child: Icon(
                Icons.assignment_outlined,
                color: bluePrimary(),
                size: 24,
              ),
            ),
            space(0, width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    assignment.title,
                    style: style14Bold(),
                  ),
                  space(4),
                  Row(
                    children: [
                      Icon(Icons.grade_outlined, size: 14, color: greyText()),
                      space(0, width: 4),
                      Text(
                        'Max Grade: ${assignment.maxGrade}',
                        style: style12Regular().copyWith(color: greyText()),
                      ),
                      if (assignment.deadline != null) ...[
                        space(0, width: 10),
                        Icon(Icons.calendar_today, size: 14, color: greyText()),
                        space(0, width: 4),
                        Text(
                          'Due Soon',
                          style: style12Regular().copyWith(color: greyText()),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: bluePrimary(),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _viewAssignment(int assignmentId) {
    Navigator.pushNamed(
      context,
      TextbookAssignmentDetailPage.pageName,
      arguments: {'assignmentId': assignmentId},
    );
  }

  Widget _buildCompleteButton() {
    return SizedBox(
      width: double.infinity,
      child: button(
        onTap: () async {
          await _updateProgress(100, 'completed');
          if (mounted) {
            showSnackBar(ErrorEnum.success, 'Chapter marked as complete!');
            setState(() {
              if (chapterContent!.progress != null) {
                chapterContent!.progress!.status = 'completed';
                chapterContent!.progress!.percentage = 100;
              }
            });
          }
        },
        width: getSize().width,
        height: 50,
        text: 'Mark as Complete',
        bgColor: green77(),
        textColor: Colors.white,
        borderColor: Colors.transparent,
        raduis: 12,
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: greyE7,
      highlightColor: greyF8,
      child: Padding(
        padding: padding(horizontal: 20, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 12),
              ),
            ),
            space(20),
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 12),
              ),
            ),
            space(20),
            Container(
              width: double.infinity,
              height: 100,
              decoration: BoxDecoration(
                color: greyF0,
                borderRadius: borderRadius(radius: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Video Player Page for textbook videos
class _TextbookVideoPlayer extends StatefulWidget {
  final List<String> videoUrls;
  final List<String> videoDurations;
  final List<ExternalVideo> externalLinks;
  final String title;
  final VoidCallback? onVideoCompleted;

  const _TextbookVideoPlayer({
    required this.videoUrls,
    required this.videoDurations,
    this.externalLinks = const [],
    required this.title,
    this.onVideoCompleted,
  });

  @override
  State<_TextbookVideoPlayer> createState() => _TextbookVideoPlayerState();
}

class _TextbookVideoPlayerState extends State<_TextbookVideoPlayer> {
  late VideoPlayerController _videoController;
  ChewieController? _chewieController;
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _completionTriggered = false;

  @override
  void initState() {
    super.initState();
    _initVideo(0);
  }

  Future<void> _initVideo(int index) async {
    setState(() {
      _isLoading = true;
      _currentIndex = index;
    });

    _chewieController?.dispose();

    _videoController = VideoPlayerController.networkUrl(
      Uri.parse(widget.videoUrls[index]),
    );

    await _videoController.initialize();

    // Listen for video completion
    _videoController.addListener(_onVideoPositionChanged);

    _chewieController = ChewieController(
      videoPlayerController: _videoController,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      errorBuilder: (context, errorMessage) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              'Error loading video: $errorMessage',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );

    setState(() {
      _isLoading = false;
    });
  }

  void _onVideoPositionChanged() {
    if (_completionTriggered) return;

    final position = _videoController.value.position;
    final duration = _videoController.value.duration;

    // Mark complete when video reaches 90% or finishes
    if (duration.inSeconds > 0 &&
        position.inSeconds >= (duration.inSeconds * 0.9).round()) {

      // If this is the last video (or only video), trigger completion
      final isLastVideo = _currentIndex >= widget.videoUrls.length - 1;
      if (isLastVideo) {
        _completionTriggered = true;
        widget.onVideoCompleted?.call();
      }
    }
  }

  @override
  void dispose() {
    _videoController.removeListener(_onVideoPositionChanged);
    _videoController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.white))
                : (_chewieController != null
                    ? Chewie(controller: _chewieController!)
                    : const Center(child: Text('Unable to load video', style: TextStyle(color: Colors.white)))),
          ),

          // External links (YouTube/Vimeo) — play in-app
          if (widget.externalLinks.isNotEmpty)
            Container(
              color: Colors.grey.shade900,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: widget.externalLinks.map((ext) {
                  final icon = ext.isYoutube ? Icons.play_arrow : Icons.ondemand_video;
                  final label = ext.isYoutube ? 'YouTube' : 'Vimeo';
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _InAppExternalVideoPlayer(
                            url: ext.url,
                            source: ext.isYoutube ? 'youtube' : 'vimeo',
                            title: '$label Video',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, color: ext.isYoutube ? Colors.red : Colors.blue, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$label Video${ext.durationLabel.isNotEmpty ? ' (${ext.durationLabel})' : ''}',
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ),
                          const Icon(Icons.play_circle_fill, color: Colors.white70, size: 18),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // Video list if multiple videos
          if (widget.videoUrls.length > 1)
            Container(
              color: Colors.grey.shade900,
              height: 80,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: widget.videoUrls.length,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                itemBuilder: (context, index) {
                  final isSelected = index == _currentIndex;
                  final duration = index < widget.videoDurations.length
                      ? widget.videoDurations[index]
                      : '';
                  return GestureDetector(
                    onTap: () {
                      if (index != _currentIndex) _initVideo(index);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withOpacity(0.2) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Video ${index + 1}',
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey.shade400,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                          if (duration.isNotEmpty)
                            Text(
                              duration,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

// Image Gallery Page
class _ImageGalleryPage extends StatelessWidget {
  final List<String> imageUrls;
  final String title;

  const _ImageGalleryPage({
    required this.imageUrls,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: PageView.builder(
        itemCount: imageUrls.length,
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                imageUrls[index],
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stack) {
                  return const Center(
                    child: Icon(Icons.broken_image, color: Colors.grey, size: 60),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Plays YouTube/Vimeo videos inside the app using PodVideoPlayerDev
class _InAppExternalVideoPlayer extends StatefulWidget {
  final String url;
  final String source; // 'youtube' or 'vimeo'
  final String title;
  final VoidCallback? onVideoCompleted;

  const _InAppExternalVideoPlayer({
    required this.url,
    required this.source,
    required this.title,
    this.onVideoCompleted,
  });

  @override
  State<_InAppExternalVideoPlayer> createState() => _InAppExternalVideoPlayerState();
}

class _InAppExternalVideoPlayerState extends State<_InAppExternalVideoPlayer> {
  bool _completionTriggered = false;

  @override
  void dispose() {
    // When user finishes watching external video and goes back, mark complete
    if (!_completionTriggered) {
      _completionTriggered = true;
      widget.onVideoCompleted?.call();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: const TextStyle(fontSize: 16)),
      ),
      body: Center(
        child: PodVideoPlayerDev(
          widget.url,
          widget.source,
          Constants.contentRouteObserver,
        ),
      ),
    );
  }
}
