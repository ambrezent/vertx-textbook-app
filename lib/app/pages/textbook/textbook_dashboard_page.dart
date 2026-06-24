import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/locator.dart';

/// Student dashboard — redesigned to mirror the new textbook detail page:
///   • purple gradient hero with greeting + overall progress
///   • 4 stat cards
///   • quick action tiles (Textbooks / Assignments / Quizzes / Progress Report)
///   • recent chapters / quiz results / assignments sections
class TextbookDashboardPage extends StatefulWidget {
  static const String pageName = '/textbook_dashboard';

  const TextbookDashboardPage({super.key});

  @override
  State<TextbookDashboardPage> createState() => _TextbookDashboardPageState();
}

class _TextbookDashboardPageState extends State<TextbookDashboardPage> {
  Map<String, dynamic>? progressReport;
  bool isLoading = false;
  String studentName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadProgressReport();
  }

  Future<void> _loadUser() async {
    final userData = await AppData.getTextbookUser();
    if (userData.isNotEmpty) {
      try {
        final userJson = jsonDecode(userData);
        final name = userJson['name'] ??
            userJson['full_name'] ??
            userJson['student_temp_full_name'];
        if (name != null && name.toString().isNotEmpty) {
          setState(() => studentName = name.toString());
        }
      } catch (_) {}
    }
  }

  Future<void> _loadProgressReport() async {
    setState(() => isLoading = true);
    try {
      final report = await TextbookService.getProgressReport();
      setState(() {
        progressReport = report;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading progress report: $e');
      setState(() => isLoading = false);
    }
  }

  // ─────────── Derived stats ───────────
  Map<String, dynamic> get _stats =>
      Map<String, dynamic>.from(progressReport?['overall_stats'] ?? {});
  List<dynamic> get _chapters =>
      List<dynamic>.from(progressReport?['chapter_progress'] ?? []);
  List<dynamic> get _quizzes =>
      List<dynamic>.from(progressReport?['quiz_results'] ?? []);
  List<dynamic> get _assignments =>
      List<dynamic>.from(progressReport?['assignment_submissions'] ?? []);

  int get _totalChapters => (_stats['total_chapters'] ?? 0) as int;
  int get _completedChapters => (_stats['completed_chapters'] ?? 0) as int;
  int get _inProgressChapters => (_stats['in_progress_chapters'] ?? 0) as int;
  double get _overallPercentage =>
      ((_stats['overall_percentage'] ?? 0) as num).toDouble();
  int get _remainingChapters {
    final remaining = _totalChapters - _completedChapters - _inProgressChapters;
    return remaining < 0 ? 0 : remaining;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: isLoading && progressReport == null
            ? _buildShimmerLoading()
            : RefreshIndicator(
                onRefresh: _loadProgressReport,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _topBar()),
                    SliverToBoxAdapter(child: _hero()),
                    SliverToBoxAdapter(child: _statsRow()),
                    SliverToBoxAdapter(child: _quickActions()),
                    SliverToBoxAdapter(child: _recentChaptersSection()),
                    SliverToBoxAdapter(child: _recentQuizzesSection()),
                    SliverToBoxAdapter(child: _recentAssignmentsSection()),
                    const SliverToBoxAdapter(child: SizedBox(height: 32)),
                  ],
                ),
              ),
      ),
    );
  }

  // ─────────── Top bar ───────────
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, size: 28),
            onPressed: () => drawerController.showDrawer(),
          ),
          const SizedBox(width: 4),
          Text('Dashboard', style: style18Bold().copyWith(fontSize: 20)),
          const Spacer(),
          GestureDetector(
            onTap: () => locator<TextbookPageProvider>().goToNotices(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.notifications_none,
                  color: Color(0xFF6366F1), size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── Hero ───────────
  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
              color: const Color(0xFF6366F1).withOpacity(0.22),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar circle with initial
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  studentName.isNotEmpty
                      ? studentName.substring(0, 1).toUpperCase()
                      : 'S',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Welcome back',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(studentName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${_overallPercentage.toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const Text('Overall',
                      style:
                          TextStyle(color: Colors.white70, fontSize: 10)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$_completedChapters of $_totalChapters chapters completed',
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 11)),
              if (_inProgressChapters > 0)
                Text('$_inProgressChapters in progress',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (_overallPercentage / 100).clamp(0.0, 1.0),
              backgroundColor: Colors.white.withOpacity(0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  // ─────────── Stats row (4 cards) ───────────
  Widget _statsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
              child: _statCard('$_totalChapters', 'Total\nChapters',
                  Icons.list_alt, const Color(0xFF6366F1))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$_completedChapters', 'Completed',
                  Icons.check_circle, const Color(0xFF10B981))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$_inProgressChapters', 'In Progress',
                  Icons.play_circle, const Color(0xFFF59E0B))),
          const SizedBox(width: 8),
          Expanded(
              child: _statCard('$_remainingChapters', 'Remaining',
                  Icons.pending_outlined, Colors.grey)),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(value, style: style18Bold().copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(label,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  // ─────────── Quick actions ───────────
  Widget _quickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quick Actions', style: style16Bold().copyWith(fontSize: 15)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                  child: _actionTile(
                'Textbooks',
                Icons.menu_book,
                const Color(0xFF6366F1),
                () => locator<TextbookPageProvider>().goToTextbookList(),
              )),
              const SizedBox(width: 8),
              Expanded(
                  child: _actionTile(
                'Assignments',
                Icons.assignment,
                const Color(0xFFF59E0B),
                () => locator<TextbookPageProvider>().goToAssignments(),
              )),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                  child: _actionTile(
                'Quizzes',
                Icons.quiz,
                const Color(0xFF3B82F6),
                () => locator<TextbookPageProvider>().goToQuizzes(),
              )),
              const SizedBox(width: 8),
              Expanded(
                  child: _actionTile(
                'Progress',
                Icons.analytics_outlined,
                const Color(0xFF10B981),
                () => locator<TextbookPageProvider>().goToProgressReport(),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionTile(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(label,
                  style: style14Bold().copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  // ─────────── Recent chapters ───────────
  Widget _recentChaptersSection() {
    if (_chapters.isEmpty) return const SizedBox.shrink();
    final recent = _chapters.take(4).toList();
    return _section(
      title: 'Recent Chapters',
      viewAll: () => locator<TextbookPageProvider>().goToProgressReport(),
      child: Column(
        children: recent.map((c) => _chapterRow(c)).toList(),
      ),
    );
  }

  Widget _chapterRow(dynamic c) {
    final title = (c['chapter_title'] ?? '').toString();
    final textbook = (c['textbook_title'] ?? '').toString();
    final percentage = ((c['percentage'] ?? 0) as num).toDouble();
    final status = (c['status'] ?? '').toString();
    final chapterId = c['chapter_id'];
    final textbookId = c['textbook_id'];

    Color statusColor;
    IconData statusIcon;
    if (status == 'completed') {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle;
    } else if (status == 'in-progress') {
      statusColor = const Color(0xFFF59E0B);
      statusIcon = Icons.play_circle;
    } else {
      statusColor = Colors.grey;
      statusIcon = Icons.circle_outlined;
    }

    return GestureDetector(
      onTap: () {
        if (chapterId != null && textbookId != null) {
          nextRoute('/chapter_content', arguments: {
            'textbookId': textbookId,
            'chapterId': chapterId,
            'chapterTitle': title,
          });
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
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
                Icon(statusIcon, size: 18, color: statusColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: style14Bold().copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      if (textbook.isNotEmpty)
                        Text(textbook,
                            style: style12Regular().copyWith(
                                color: Colors.grey[600], fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                Text('${percentage.toStringAsFixed(0)}%',
                    style: style14Bold()
                        .copyWith(color: statusColor, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (percentage / 100).clamp(0.0, 1.0),
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                minHeight: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────── Recent quizzes ───────────
  Widget _recentQuizzesSection() {
    if (_quizzes.isEmpty) return const SizedBox.shrink();
    final recent = _quizzes.take(3).toList();
    return _section(
      title: 'Recent Quiz Results',
      viewAll: () => locator<TextbookPageProvider>().goToQuizzes(),
      child: Column(children: recent.map((q) => _quizRow(q)).toList()),
    );
  }

  Widget _quizRow(dynamic q) {
    final title = (q['quiz_title'] ?? '').toString();
    final chapter = (q['chapter_title'] ?? '').toString();
    final pct = ((q['percentage'] ?? 0) as num).toDouble();
    final userGrade = q['user_grade'] ?? 0;
    final totalGrade = q['total_grade'] ?? 0;
    final passed = pct >= 50;
    final statusColor =
        passed ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.quiz,
                color: Color(0xFF3B82F6), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: style14Bold().copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (chapter.isNotEmpty)
                  Text(chapter,
                      style: style12Regular().copyWith(
                          color: Colors.grey[600], fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('$userGrade/$totalGrade',
                  style: style14Bold()
                      .copyWith(color: statusColor, fontSize: 13)),
              Text('${pct.toStringAsFixed(0)}%',
                  style: style12Regular().copyWith(
                      color: statusColor, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────── Recent assignments ───────────
  Widget _recentAssignmentsSection() {
    if (_assignments.isEmpty) return const SizedBox.shrink();
    final recent = _assignments.take(3).toList();
    return _section(
      title: 'Recent Assignments',
      viewAll: () => locator<TextbookPageProvider>().goToAssignments(),
      child: Column(children: recent.map((a) => _assignmentRow(a)).toList()),
    );
  }

  Widget _assignmentRow(dynamic a) {
    final title = (a['assignment_title'] ?? '').toString();
    final chapter = (a['chapter_title'] ?? '').toString();
    final status = (a['status'] ?? '').toString().toLowerCase();
    final grade = a['grade'];

    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    switch (status) {
      case 'passed':
        statusColor = const Color(0xFF10B981);
        statusLabel = 'Passed';
        statusIcon = Icons.check_circle;
        break;
      case 'failed':
        statusColor = const Color(0xFFEF4444);
        statusLabel = 'Failed';
        statusIcon = Icons.cancel;
        break;
      case 'resubmit':
        statusColor = const Color(0xFFF59E0B);
        statusLabel = 'Resubmit';
        statusIcon = Icons.replay;
        break;
      default:
        statusColor = const Color(0xFF3B82F6);
        statusLabel = status.isEmpty
            ? 'Submitted'
            : status[0].toUpperCase() + status.substring(1);
        statusIcon = Icons.upload_file;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.assignment,
                color: Color(0xFFF59E0B), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: style14Bold().copyWith(fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (chapter.isNotEmpty)
                  Text(chapter,
                      style: style12Regular().copyWith(
                          color: Colors.grey[600], fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 10, color: statusColor),
                    const SizedBox(width: 3),
                    Text(statusLabel,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              if (grade != null) ...[
                const SizedBox(height: 4),
                Text('Grade: $grade',
                    style: style12Bold()
                        .copyWith(color: statusColor, fontSize: 11)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ─────────── Section scaffold ───────────
  Widget _section(
      {required String title,
      required VoidCallback viewAll,
      required Widget child}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: style16Bold().copyWith(fontSize: 15)),
              const Spacer(),
              GestureDetector(
                onTap: viewAll,
                child: Row(
                  children: [
                    Text('View All',
                        style: style12Bold()
                            .copyWith(color: const Color(0xFF6366F1))),
                    const Icon(Icons.chevron_right,
                        size: 16, color: Color(0xFF6366F1)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  // ─────────── Shimmer ───────────
  Widget _buildShimmerLoading() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[200]!,
      highlightColor: Colors.grey[100]!,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 24),
          Container(
              height: 110,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                  child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12)))),
              const SizedBox(width: 8),
              Expanded(
                  child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12)))),
              const SizedBox(width: 8),
              Expanded(
                  child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12)))),
              const SizedBox(width: 8),
              Expanded(
                  child: Container(
                      height: 90,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12)))),
            ],
          ),
          const SizedBox(height: 20),
          Container(
              height: 80,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12))),
          const SizedBox(height: 10),
          Container(
              height: 80,
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12))),
        ],
      ),
    );
  }
}
