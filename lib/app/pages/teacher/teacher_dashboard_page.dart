import 'dart:convert';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/teacher_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class TeacherDashboardPage extends StatefulWidget {
  final Function(int)? onNavigate;
  const TeacherDashboardPage({super.key, this.onNavigate});

  @override
  State<TeacherDashboardPage> createState() => _TeacherDashboardPageState();
}

class _TeacherDashboardPageState extends State<TeacherDashboardPage> {
  String teacherName = 'Teacher';
  bool isLoading = true;
  int textbookCount = 0;
  int studentCount = 0;
  int quizCount = 0;
  int assignmentCount = 0;
  List<dynamic> notices = [];
  List<String> chartMonths = [];
  List<int> chaptersCompleted = [];
  List<int> quizAttempts = [];
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    // Load teacher name from local storage
    final userData = await AppData.getTeacherUser();
    if (userData.isNotEmpty) {
      try {
        final userJson = jsonDecode(userData);
        setState(() {
          teacherName = userJson['name'] ?? userJson['full_name'] ?? 'Teacher';
        });
      } catch (e) {}
    }

    // Load dashboard from API
    try {
      final dashData = await TeacherService.getDashboard();
      if (dashData != null) {
        final stats = dashData['stats'] ?? {};
        final teacher = dashData['teacher'] ?? {};
        setState(() {
          if (teacher['name'] != null) teacherName = teacher['name'];
          textbookCount = stats['total_textbooks'] ?? 0;
          studentCount = stats['total_students'] ?? 0;
          quizCount = stats['total_quizzes'] ?? 0;
          assignmentCount = stats['total_assignments'] ?? 0;
          notices = dashData['notices'] ?? [];
          final chart = dashData['chart'];
          if (chart != null) {
            chartMonths = List<String>.from(chart['months'] ?? []);
            chaptersCompleted = List<int>.from((chart['chapters_completed'] ?? []).map((e) => (e is int) ? e : int.tryParse('$e') ?? 0));
            quizAttempts = List<int>.from((chart['quiz_attempts'] ?? []).map((e) => (e is int) ? e : int.tryParse('$e') ?? 0));
          }
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Could not load dashboard data';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundWhite(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu, size: 28),
                        onPressed: () => drawerController.showDrawer(),
                      ),
                      const Spacer(),
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
                        child: const Icon(Icons.person, color: Color(0xFF2E7D32), size: 20),
                      ),
                    ],
                  ),
                ),

                // Welcome banner
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF43A047)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hi $teacherName!', style: style20Bold().copyWith(color: Colors.white)),
                            space(4),
                            Text('Welcome to your teaching dashboard', style: style12Regular().copyWith(color: Colors.white70)),
                          ],
                        ),
                      ),
                      const Icon(Icons.school, color: Colors.white24, size: 60),
                    ],
                  ),
                ),

                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
                          space(8),
                          Text(errorMessage!, style: style14Regular().copyWith(color: Colors.red)),
                          space(12),
                          ElevatedButton(
                            onPressed: _loadData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  // Stats Grid
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _statCard('Textbooks', '$textbookCount', Icons.menu_book, bluePrimary(), () {
                          widget.onNavigate?.call(1);
                        })),
                        const SizedBox(width: 12),
                        Expanded(child: _statCard('Students', '$studentCount', Icons.people, const Color(0xFF2E7D32), () {
                          widget.onNavigate?.call(2);
                        })),
                      ],
                    ),
                  ),
                  space(12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _statCard('Quizzes', '$quizCount', Icons.quiz, Colors.orange, () {
                          widget.onNavigate?.call(3);
                        })),
                        const SizedBox(width: 12),
                        Expanded(child: _statCard('Assignments', '$assignmentCount', Icons.assignment, Colors.purple, () {
                          widget.onNavigate?.call(4);
                        })),
                      ],
                    ),
                  ),

                  // Student Progress Chart
                  if (chartMonths.isNotEmpty) ...[
                    space(24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text('Student Progress', style: style16Bold()),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => widget.onNavigate?.call(6),
                            child: Text('Details', style: style12Bold().copyWith(color: const Color(0xFF2E7D32))),
                          ),
                        ],
                      ),
                    ),
                    space(12),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        children: [
                          // Legend
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _legendDot(const Color(0xFF2E7D32), 'Chapters Completed'),
                              const SizedBox(width: 20),
                              _legendDot(Colors.orange, 'Quiz Attempts'),
                            ],
                          ),
                          space(16),
                          SizedBox(
                            height: 200,
                            child: _buildChart(),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Notices section
                  if (notices.isNotEmpty) ...[
                    space(24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text('Recent Notices', style: style16Bold()),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => widget.onNavigate?.call(5),
                            child: Text('View All', style: style12Bold().copyWith(color: const Color(0xFF2E7D32))),
                          ),
                        ],
                      ),
                    ),
                    space(12),
                    ...notices.take(3).map((notice) => _noticeCard(notice)),
                  ],

                  // Quick Actions
                  space(24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('Quick Actions', style: style16Bold()),
                  ),
                  space(12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _actionCard('View Textbooks', Icons.menu_book, bluePrimary(), () {
                          widget.onNavigate?.call(1);
                        })),
                        const SizedBox(width: 12),
                        Expanded(child: _actionCard('My Students', Icons.people, const Color(0xFF2E7D32), () {
                          widget.onNavigate?.call(2);
                        })),
                      ],
                    ),
                  ),
                ],

                space(40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            space(12),
            Text(value, style: style20Bold()),
            space(2),
            Text(label, style: style12Regular().copyWith(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _noticeCard(dynamic notice) {
    final isPinned = notice['is_pinned'] == true || notice['is_pinned'] == 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isPinned ? Colors.orange.withOpacity(0.3) : Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.campaign, color: Colors.blue[700], size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(notice['title'] ?? '', style: style14Bold(), maxLines: 1, overflow: TextOverflow.ellipsis),
                space(2),
                Text(
                  notice['message'] ?? '',
                  style: style12Regular().copyWith(color: Colors.grey[600]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isPinned)
            Icon(Icons.push_pin, color: Colors.orange[400], size: 16),
        ],
      ),
    );
  }

  Widget _actionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            space(8),
            Text(title, style: style12Bold().copyWith(color: color), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 6),
        Text(label, style: style12Regular().copyWith(color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildChart() {
    final maxChapters = chaptersCompleted.isEmpty ? 0 : chaptersCompleted.reduce(max);
    final maxQuiz = quizAttempts.isEmpty ? 0 : quizAttempts.reduce(max);
    final maxY = max(maxChapters, maxQuiz).toDouble();
    final topY = maxY < 5 ? 5.0 : (maxY * 1.3).ceilToDouble();

    List<FlSpot> chapterSpots = [];
    List<FlSpot> quizSpots = [];
    for (int i = 0; i < chartMonths.length; i++) {
      chapterSpots.add(FlSpot(i.toDouble(), chaptersCompleted.length > i ? chaptersCompleted[i].toDouble() : 0));
      quizSpots.add(FlSpot(i.toDouble(), quizAttempts.length > i ? quizAttempts[i].toDouble() : 0));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: topY > 0 ? (topY / 4).ceilToDouble().clamp(1, double.infinity) : 1,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: topY > 0 ? (topY / 4).ceilToDouble().clamp(1, double.infinity) : 1,
              getTitlesWidget: (value, meta) {
                if (value == meta.max || value < 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    value.toInt().toString(),
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= chartMonths.length) return const SizedBox.shrink();
                // Show short month name (e.g., "Nov" from "Nov 2025")
                final label = chartMonths[idx].split(' ').first;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (chartMonths.length - 1).toDouble(),
        minY: 0,
        maxY: topY,
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final color = spot.barIndex == 0 ? const Color(0xFF2E7D32) : Colors.orange;
                final label = spot.barIndex == 0 ? 'Chapters' : 'Quizzes';
                return LineTooltipItem(
                  '${spot.y.toInt()} $label',
                  TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          // Chapters Completed line
          LineChartBarData(
            spots: chapterSpots,
            isCurved: true,
            color: const Color(0xFF2E7D32),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2.5,
                strokeColor: const Color(0xFF2E7D32),
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2E7D32).withOpacity(0.08),
            ),
          ),
          // Quiz Attempts line
          LineChartBarData(
            spots: quizSpots,
            isCurved: true,
            color: Colors.orange,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2.5,
                strokeColor: Colors.orange,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }
}
