import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:webinar/app/models/textbook_model.dart';
import 'package:webinar/app/pages/textbook/text_home_page/search_page/suggested_search_page.dart';
import 'package:webinar/app/pages/textbook/text_home_page/textbook_course_page.dart';
import 'package:webinar/app/providers/textbook_page_provider.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/common/utils/object_instance.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:webinar/locator.dart';

/// Student "My Textbooks" page — redesigned to match the new textbook detail
/// page visual language (purple gradient hero, subject filter chips, modern
/// two-column card grid).
class TextbookHomePage extends StatefulWidget {
  static const String pageName = '/textbook_home';

  const TextbookHomePage({super.key});

  @override
  State<TextbookHomePage> createState() => _TextbookHomePageState();
}

class _TextbookHomePageState extends State<TextbookHomePage> {
  bool isLoadingTextbooks = false;
  List<TextbookModel> textbooks = [];
  List<TextbookModel> filteredTextbooks = [];
  List<SubjectModel> subjects = [];
  SubjectModel? selectedSubject;
  String studentName = 'Student';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _getData();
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

  Future<void> _getData() async {
    setState(() => isLoadingTextbooks = true);
    try {
      final textbooksData = await TextbookService.getTextbooksWithProgress();
      final subjectsData = await TextbookService.getSubjects();
      setState(() {
        textbooks = textbooksData;
        filteredTextbooks = textbooksData;
        subjects = subjectsData;
        isLoadingTextbooks = false;
      });
    } catch (e) {
      debugPrint('Error loading textbooks: $e');
      setState(() => isLoadingTextbooks = false);
    }
  }

  void _filterBySubject(SubjectModel? subject) {
    setState(() {
      selectedSubject = subject;
      if (subject == null) {
        filteredTextbooks = textbooks;
      } else {
        filteredTextbooks =
            textbooks.where((t) => t.subjectId == subject.id).toList();
      }
    });
  }

  // ─── Aggregated progress across the student's textbooks ───
  double get _overallProgress {
    if (textbooks.isEmpty) return 0;
    double sum = 0;
    int count = 0;
    for (final t in textbooks) {
      if (t.progressPercentage != null) {
        sum += t.progressPercentage!;
        count++;
      }
    }
    if (count == 0) return 0;
    return sum / count;
  }

  @override
  Widget build(BuildContext context) {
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
              SliverToBoxAdapter(child: _searchBar()),
              if (subjects.isNotEmpty)
                SliverToBoxAdapter(child: _subjectFilter()),
              if (isLoadingTextbooks)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (filteredTextbooks.isEmpty)
                SliverFillRemaining(
                    hasScrollBody: false, child: _emptyState())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.66,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => _textbookCard(filteredTextbooks[i]),
                      childCount: filteredTextbooks.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Top bar ───
  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, size: 26),
            onPressed: () =>
                locator<TextbookPageProvider>().goToDashboard(),
          ),
          const SizedBox(width: 4),
          Text('My Textbooks',
              style: style18Bold().copyWith(fontSize: 20)),
          const Spacer(),
          Container(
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
        ],
      ),
    );
  }

  // ─── Purple hero ───
  Widget _hero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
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
            child: const Icon(Icons.menu_book,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hi, $studentName',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${textbooks.length} Textbooks',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    '${_overallProgress.toStringAsFixed(0)}% average progress',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${_overallProgress.toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const Text('Progress',
                  style: TextStyle(color: Colors.white70, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Search ───
  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: GestureDetector(
        onTap: () => nextRoute(SuggestedSearchPage.pageName),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Icon(Icons.search, color: Colors.grey[500], size: 20),
              const SizedBox(width: 8),
              Text('Search textbooks…',
                  style: style14Regular()
                      .copyWith(color: Colors.grey[500])),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Subject filter chips ───
  Widget _subjectFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Categories', style: style16Bold().copyWith(fontSize: 15)),
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              children: [
                _filterChip(
                  label: 'All (${textbooks.length})',
                  selected: selectedSubject == null,
                  onTap: () => _filterBySubject(null),
                ),
                ...subjects.map((s) {
                  final count = textbooks
                      .where((t) => t.subjectId == s.id)
                      .length;
                  return _filterChip(
                    label: '${s.title} ($count)',
                    selected: selectedSubject?.id == s.id,
                    onTap: () => _filterBySubject(s),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF6366F1) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected
                  ? const Color(0xFF6366F1)
                  : Colors.grey[300]!),
        ),
        alignment: Alignment.center,
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.white : Colors.grey[700],
                fontSize: 12,
                fontWeight: FontWeight.w600)),
      ),
    );
  }

  // ─── Textbook card ───
  Widget _textbookCard(TextbookModel t) {
    final progress = (t.progressPercentage ?? 0).clamp(0, 100).toDouble();
    final isFree = t.price == '0.00';
    final cleanDescription = HtmlUtils.stripAndLimit(t.description, maxLength: 40);

    return GestureDetector(
      onTap: () {
        nextRoute(TextbookCoursePage.pageName, arguments: t);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover / thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14)),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: t.imageCover.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: t.imageCover,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => _coverFallback(t),
                        errorWidget: (_, __, ___) => _coverFallback(t),
                      )
                    : _coverFallback(t),
              ),
            ),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subject pill (if present) — top of body
                    if ((t.subjectName ?? '').isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t.subjectName!,
                          style: const TextStyle(
                              color: Color(0xFF6366F1),
                              fontSize: 9,
                              fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    if ((t.subjectName ?? '').isNotEmpty)
                      const SizedBox(height: 6),
                    // Title
                    Text(
                      t.title,
                      style: style14Bold().copyWith(fontSize: 13, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    // Standard / description
                    Text(
                      t.standardName.isNotEmpty
                          ? t.standardName
                          : cleanDescription,
                      style: style12Regular().copyWith(
                          color: Colors.grey[600], fontSize: 10),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // Progress bar + %
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (progress / 100).clamp(0.0, 1.0),
                        backgroundColor: Colors.grey[200],
                        valueColor: AlwaysStoppedAnimation<Color>(
                            progress >= 100
                                ? const Color(0xFF10B981)
                                : const Color(0xFF6366F1)),
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isFree ? 'Free' : '\$${t.price}',
                          style: TextStyle(
                              color: isFree
                                  ? const Color(0xFF10B981)
                                  : Colors.grey[700],
                              fontSize: 10,
                              fontWeight: FontWeight.w600),
                        ),
                        Text('${progress.toStringAsFixed(0)}%',
                            style: TextStyle(
                                color: progress >= 100
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF6366F1),
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverFallback(TextbookModel t) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEDE9FE), Color(0xFFDBEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book,
                size: 34, color: Color(0xFF6366F1)),
            const SizedBox(height: 6),
            Text(
              t.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF4F46E5),
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF6366F1).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.menu_book,
                  color: Color(0xFF6366F1), size: 40),
            ),
            const SizedBox(height: 14),
            Text('No Textbooks',
                style: style16Bold().copyWith(fontSize: 16)),
            const SizedBox(height: 6),
            Text('No textbooks match this category.',
                textAlign: TextAlign.center,
                style:
                    style12Regular().copyWith(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}

// Unused by the new layout but kept to preserve any dependent imports.
// ignore: unused_element
Widget _shimmerCard() => Shimmer.fromColors(
    baseColor: const Color(0xFFE5E7EB),
    highlightColor: const Color(0xFFF3F4F6),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
    ));
