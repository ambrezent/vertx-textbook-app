import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

/// Student Progress Report page — mirrors the web student progress-report.
///
/// Shows:
///   - 4 overall stat cards
///   - Chapter progress list (title, textbook, status, %)
///   - Quiz results list (title, grade, percentage, pass/fail)
///   - Assignment submissions list (title, status, grade)
class TextbookProgressReportPage extends StatefulWidget {
  const TextbookProgressReportPage({super.key});

  @override
  State<TextbookProgressReportPage> createState() =>
      _TextbookProgressReportPageState();
}

class _TextbookProgressReportPageState
    extends State<TextbookProgressReportPage> {
  bool isLoading = true;
  Map<String, dynamic>? data;

  // 0 = Chapters, 1 = Quizzes, 2 = Assignments
  int activeTab = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    try {
      data = await TextbookService.getProgressReport();
    } catch (e) {
      debugPrint('Error loading progress report: $e');
    }
    setState(() => isLoading = false);
  }

  Map<String, dynamic> get _stats =>
      Map<String, dynamic>.from(data?['overall_stats'] ?? {});
  List<dynamic> get _chapterProgress =>
      List<dynamic>.from(data?['chapter_progress'] ?? []);
  List<dynamic> get _quizResults =>
      List<dynamic>.from(data?['quiz_results'] ?? []);
  List<dynamic> get _assignments =>
      List<dynamic>.from(data?['assignment_submissions'] ?? []);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(child: _header()),
                    SliverToBoxAdapter(child: _overallStats()),
                    SliverToBoxAdapter(child: _tabs()),
                    if (activeTab == 0)
                      SliverPadding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        sliver: _chapterProgressSliver(),
                      ),
                    if (activeTab == 1)
                      SliverPadding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        sliver: _quizResultsSliver(),
                      ),
                    if (activeTab == 2)
                      SliverPadding(
                        padding:
                            const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        sliver: _assignmentsSliver(),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  // ─────────── Header ───────────
  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, size: 28),
            onPressed: () => drawerController.showDrawer(),
          ),
          const SizedBox(width: 4),
          Text('Progress Report',
              style: style18Bold().copyWith(fontSize: 20)),
        ],
      ),
    );
  }

  // ─────────── Overall stats ───────────
  Widget _overallStats() {
    final total = _stats['total_chapters'] ?? 0;
    final completed = _stats['completed_chapters'] ?? 0;
    final inProgress = _stats['in_progress_chapters'] ?? 0;
    final overall = (_stats['overall_percentage'] ?? 0).toDouble();

    return Column(
      children: [
        // Hero card
        Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Overall Progress',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('${overall.toStringAsFixed(0)}%',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('$completed of $total chapters completed',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 11)),
                  ],
                ),
              ),
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 70,
                      height: 70,
                      child: CircularProgressIndicator(
                        value: (overall / 100).clamp(0.0, 1.0),
                        backgroundColor: Colors.white.withOpacity(0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white),
                        strokeWidth: 6,
                      ),
                    ),
                    const Icon(Icons.trending_up,
                        color: Colors.white, size: 28),
                  ],
                ),
              ),
            ],
          ),
        ),

        // 3-up stat row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                  child: _miniStat('$total', 'Total\nChapters',
                      const Color(0xFF6366F1), Icons.list_alt)),
              const SizedBox(width: 8),
              Expanded(
                  child: _miniStat('$completed', 'Completed',
                      const Color(0xFF10B981), Icons.check_circle)),
              const SizedBox(width: 8),
              Expanded(
                  child: _miniStat('$inProgress', 'In Progress',
                      const Color(0xFFF59E0B), Icons.play_circle)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniStat(String value, String label, Color color, IconData icon) {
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
          Text(value, style: style16Bold().copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(label,
              style: style12Regular()
                  .copyWith(color: Colors.grey[600], fontSize: 10)),
        ],
      ),
    );
  }

  // ─────────── Tabs ───────────
  Widget _tabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Row(
        children: [
          Expanded(
              child: _tabButton(
                  'Chapters (${_chapterProgress.length})', 0)),
          const SizedBox(width: 8),
          Expanded(
              child:
                  _tabButton('Quizzes (${_quizResults.length})', 1)),
          const SizedBox(width: 8),
          Expanded(
              child: _tabButton(
                  'Assignments (${_assignments.length})', 2)),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = activeTab == index;
    return GestureDetector(
      onTap: () => setState(() => activeTab = index),
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color:
                  selected ? const Color(0xFF6366F1) : Colors.grey[300]!),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : Colors.grey[700],
                fontSize: 11,
                fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis),
      ),
    );
  }

  // ─────────── Chapter progress list ───────────
  Widget _chapterProgressSliver() {
    if (_chapterProgress.isEmpty) {
      return SliverToBoxAdapter(
          child: _emptyState(Icons.list_alt, 'No chapter activity yet'));
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final c = _chapterProgress[i];
          final status = (c['status'] ?? '').toString();
          final pct = (c['percentage'] ?? 0);
          Color statusColor;
          String statusLabel;
          IconData statusIcon;
          if (status == 'completed') {
            statusColor = const Color(0xFF10B981);
            statusLabel = 'Completed';
            statusIcon = Icons.check_circle;
          } else if (status == 'in-progress') {
            statusColor = const Color(0xFFF59E0B);
            statusLabel = 'In Progress';
            statusIcon = Icons.play_circle;
          } else {
            statusColor = Colors.grey;
            statusLabel = 'Not Started';
            statusIcon = Icons.circle_outlined;
          }

          return Container(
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
                          Text((c['chapter_title'] ?? '').toString(),
                              style: style14Bold().copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text(
                              (c['textbook_title'] ?? '').toString(),
                              style: style12Regular().copyWith(
                                  color: Colors.grey[600], fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(statusLabel,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value:
                        ((pct is num ? pct.toDouble() : 0) / 100)
                            .clamp(0.0, 1.0),
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    minHeight: 5,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                      '${(pct is num ? pct : 0).toStringAsFixed(0)}%',
                      style: style12Regular().copyWith(
                          color: Colors.grey[600], fontSize: 11)),
                ),
              ],
            ),
          );
        },
        childCount: _chapterProgress.length,
      ),
    );
  }

  // ─────────── Quiz results list ───────────
  Widget _quizResultsSliver() {
    if (_quizResults.isEmpty) {
      return SliverToBoxAdapter(
          child: _emptyState(Icons.quiz, 'No quiz attempts yet'));
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final q = _quizResults[i];
          final pct = (q['percentage'] ?? 0);
          final status = (q['status'] ?? '').toString().toLowerCase();
          final passed = status == 'pass' || status == 'passed';
          final statusColor =
              passed ? const Color(0xFF10B981) : const Color(0xFFEF4444);
          final statusLabel = passed ? 'Passed' : 'Failed';

          return Container(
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
                          Text((q['quiz_title'] ?? '').toString(),
                              style: style14Bold().copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text((q['chapter_title'] ?? '').toString(),
                              style: style12Regular().copyWith(
                                  color: Colors.grey[600], fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(statusLabel,
                          style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _metric(Icons.star,
                        '${q['user_grade'] ?? 0}/${q['total_grade'] ?? 0}',
                        'Score', const Color(0xFFF59E0B)),
                    const SizedBox(width: 14),
                    _metric(Icons.percent,
                        '${(pct is num ? pct : 0).toStringAsFixed(0)}%',
                        'Percentage', const Color(0xFF6366F1)),
                    const Spacer(),
                    if (q['attempted_at'] != null)
                      Text(_formatDate(q['attempted_at']),
                          style: style12Regular().copyWith(
                              color: Colors.grey[500], fontSize: 10)),
                  ],
                ),
              ],
            ),
          );
        },
        childCount: _quizResults.length,
      ),
    );
  }

  // ─────────── Assignment submissions list ───────────
  Widget _assignmentsSliver() {
    if (_assignments.isEmpty) {
      return SliverToBoxAdapter(
          child:
              _emptyState(Icons.assignment, 'No assignment submissions yet'));
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final a = _assignments[i];
          final status = (a['status'] ?? '').toString().toLowerCase();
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                          Text((a['assignment_title'] ?? '').toString(),
                              style: style14Bold().copyWith(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text((a['chapter_title'] ?? '').toString(),
                              style: style12Regular().copyWith(
                                  color: Colors.grey[600], fontSize: 11),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 11, color: statusColor),
                          const SizedBox(width: 3),
                          Text(statusLabel,
                              style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (a['grade'] != null)
                      _metric(Icons.star, '${a['grade']}', 'Grade',
                          const Color(0xFFF59E0B)),
                    const Spacer(),
                    if (a['submitted_at'] != null)
                      Text(_formatDate(a['submitted_at']),
                          style: style12Regular().copyWith(
                              color: Colors.grey[500], fontSize: 10)),
                  ],
                ),
              ],
            ),
          );
        },
        childCount: _assignments.length,
      ),
    );
  }

  Widget _metric(
      IconData icon, String value, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(value,
            style: style14Bold().copyWith(color: color, fontSize: 12)),
        const SizedBox(width: 4),
        Text(label,
            style: style12Regular()
                .copyWith(color: Colors.grey[600], fontSize: 10)),
      ],
    );
  }

  Widget _emptyState(IconData icon, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(icon, size: 56, color: Colors.grey[300]),
          const SizedBox(height: 10),
          Text(message,
              style: style14Regular().copyWith(color: Colors.grey[600])),
        ],
      ),
    );
  }

  String _formatDate(dynamic iso) {
    if (iso == null) return '';
    try {
      final d = DateTime.parse(iso.toString()).toLocal();
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return iso.toString();
    }
  }
}
