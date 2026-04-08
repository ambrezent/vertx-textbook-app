import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:shimmer/shimmer.dart';

class TextbookQuizPage extends StatefulWidget {
  static const String pageName = '/textbook-quiz';
  const TextbookQuizPage({super.key});

  @override
  State<TextbookQuizPage> createState() => _TextbookQuizPageState();
}

class _TextbookQuizPageState extends State<TextbookQuizPage> {
  int? quizId;
  Map<String, dynamic>? quizDetails;
  bool isLoading = true;

  // Quiz attempt state
  bool isAttempting = false;
  int? resultId;
  List<dynamic> questions = [];
  int currentQuestionIndex = 0;
  Map<String, List<int>> selectedAnswers = {};
  Timer? quizTimer;
  int remainingSeconds = 0;
  int totalTimeSeconds = 0;

  // Result state
  bool showResult = false;
  Map<String, dynamic>? quizResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      quizId = args['quizId'];
      _loadQuizDetails();
    });
  }

  @override
  void dispose() {
    quizTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadQuizDetails() async {
    if (quizId == null) return;
    setState(() => isLoading = true);

    try {
      final response = await TextbookService.getQuizDetails(quizId!);
      if (response != null && response['success'] == true) {
        setState(() {
          quizDetails = response['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showSnackBar(ErrorEnum.error, 'Failed to load quiz');
      }
    } catch (e) {
      setState(() => isLoading = false);
      showSnackBar(ErrorEnum.error, 'Error: $e');
    }
  }

  Future<void> _startQuizAttempt() async {
    setState(() => isLoading = true);

    try {
      final response = await TextbookService.startQuiz(quizId!);
      if (response != null && response['success'] == true) {
        final data = response['data'];
        setState(() {
          isAttempting = true;
          resultId = data['result_id'];
          questions = data['questions'] ?? [];
          currentQuestionIndex = 0;
          selectedAnswers = {};
          isLoading = false;

          // Start timer
          final timeLimit = quizDetails?['time_limit'] ?? 0;
          if (timeLimit > 0) {
            totalTimeSeconds = timeLimit * 60;
            remainingSeconds = totalTimeSeconds;
            _startTimer();
          }
        });
      } else {
        setState(() => isLoading = false);
        showSnackBar(ErrorEnum.error, response?['message'] ?? 'Cannot start quiz');
      }
    } catch (e) {
      setState(() => isLoading = false);
      showSnackBar(ErrorEnum.error, 'Error: $e');
    }
  }

  void _startTimer() {
    quizTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds <= 0) {
        timer.cancel();
        _submitQuiz(); // Auto-submit when time runs out
      } else {
        setState(() => remainingSeconds--);
      }
    });
  }

  void _selectAnswer(int questionId, int answerId) {
    setState(() {
      final key = questionId.toString();
      selectedAnswers[key] = [answerId];
    });
  }

  Future<void> _submitQuiz() async {
    quizTimer?.cancel();
    setState(() => isLoading = true);

    try {
      final timeTaken = totalTimeSeconds - remainingSeconds;
      final response = await TextbookService.submitQuiz(
        quizId!,
        resultId!,
        selectedAnswers,
        timeTaken,
      );

      if (response != null && response['success'] == true) {
        setState(() {
          isAttempting = false;
          showResult = true;
          quizResult = response['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showSnackBar(ErrorEnum.error, response?['message'] ?? 'Submission failed');
      }
    } catch (e) {
      setState(() => isLoading = false);
      showSnackBar(ErrorEnum.error, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (isAttempting) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Leave Quiz?'),
              content: const Text('Your progress will be lost. Are you sure?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text('Leave', style: TextStyle(color: Colors.red[600])),
                ),
              ],
            ),
          );
          return confirm ?? false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () async {
              if (isAttempting) {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Leave Quiz?'),
                    content: const Text('Your progress will be lost.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text('Leave', style: TextStyle(color: Colors.red[600])),
                      ),
                    ],
                  ),
                );
                if (confirm == true && mounted) Navigator.pop(context);
              } else {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            isAttempting ? 'Question ${currentQuestionIndex + 1}/${questions.length}' : 'Quiz',
            style: style16Bold().copyWith(color: Colors.black87),
          ),
          centerTitle: true,
          actions: [
            if (isAttempting && totalTimeSeconds > 0)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: remainingSeconds < 60 ? Colors.red[50] : Colors.blue[50],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer,
                          size: 16,
                          color: remainingSeconds < 60 ? Colors.red : bluePrimary(),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${(remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(remainingSeconds % 60).toString().padLeft(2, '0')}',
                          style: style14Bold().copyWith(
                            color: remainingSeconds < 60 ? Colors.red : bluePrimary(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: isLoading
            ? _buildShimmer()
            : isAttempting
                ? _buildQuizAttempt()
                : showResult
                    ? _buildResult()
                    : _buildQuizInfo(),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: padding(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(5, (i) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            height: i == 0 ? 30 : 18,
            width: i == 0 ? 250 : double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: borderRadius(radius: 8),
            ),
          )),
        ),
      ),
    );
  }

  Widget _buildQuizInfo() {
    if (quizDetails == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            space(12),
            Text('Failed to load quiz', style: style14Regular().copyWith(color: greyText())),
            space(16),
            GestureDetector(
              onTap: _loadQuizDetails,
              child: Text('Tap to retry', style: style14Bold().copyWith(color: bluePrimary())),
            ),
          ],
        ),
      );
    }

    final totalQuestions = quizDetails!['total_questions'] ?? 0;
    final totalMarks = quizDetails!['total_marks'] ?? 0;
    final passMark = quizDetails!['pass_mark'] ?? 0;
    final timeLimit = quizDetails!['time_limit'] ?? 0;
    final attemptsUsed = quizDetails!['attempts_used'] ?? 0;
    final attemptsAllowed = quizDetails!['attempts_allowed'];
    final previousAttempts = quizDetails!['previous_attempts'] as List? ?? [];
    final canAttempt = quizDetails!['can_attempt'] ?? true;

    return SingleChildScrollView(
      padding: padding(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quiz title
          Text(quizDetails!['title'] ?? 'Quiz', style: style20Bold()),
          space(20),

          // Info cards
          Row(
            children: [
              Expanded(child: _buildInfoCard(Icons.help_outline, 'Questions', '$totalQuestions', bluePrimary())),
              space(0, width: 10),
              Expanded(child: _buildInfoCard(Icons.grade_outlined, 'Total Marks', '$totalMarks', Colors.orange)),
            ],
          ),
          space(10),
          Row(
            children: [
              Expanded(child: _buildInfoCard(Icons.check_circle_outline, 'Pass Mark', '$passMark', green77())),
              space(0, width: 10),
              Expanded(child: _buildInfoCard(
                Icons.timer_outlined,
                'Time Limit',
                timeLimit > 0 ? '$timeLimit min' : 'No limit',
                Colors.purple,
              )),
            ],
          ),
          space(10),
          Row(
            children: [
              Expanded(child: _buildInfoCard(
                Icons.repeat,
                'Attempts',
                attemptsAllowed != null ? '$attemptsUsed / $attemptsAllowed' : '$attemptsUsed / ∞',
                Colors.teal,
              )),
              space(0, width: 10),
              const Expanded(child: SizedBox()),
            ],
          ),
          space(24),

          // Previous attempts
          if (previousAttempts.isNotEmpty) ...[
            Text('Previous Attempts', style: style16Bold()),
            space(12),
            ...previousAttempts.map((attempt) => _buildAttemptCard(attempt)).toList(),
            space(20),
          ],

          // Start button
          if (canAttempt)
            SizedBox(
              width: double.infinity,
              child: button(
                onTap: _startQuizAttempt,
                width: getSize().width,
                height: 50,
                text: previousAttempts.isNotEmpty ? 'Retry Quiz' : 'Start Quiz',
                bgColor: bluePrimary(),
                textColor: Colors.white,
                borderColor: Colors.transparent,
                raduis: 12,
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: padding(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: borderRadius(radius: 12),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 22),
                  space(0, width: 10),
                  Expanded(
                    child: Text(
                      'Maximum attempts reached',
                      style: style14Bold().copyWith(color: Colors.orange[700]),
                    ),
                  ),
                ],
              ),
            ),

          space(40),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: padding(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          space(0, width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: style16Bold().copyWith(color: color)),
                Text(label, style: style10Regular().copyWith(color: greyText())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttemptCard(dynamic attempt) {
    final status = attempt['status'] ?? 'unknown';
    final isPassed = status == 'passed';
    final color = isPassed ? green77() : Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: padding(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            isPassed ? Icons.check_circle : Icons.cancel,
            color: color,
            size: 20,
          ),
          space(0, width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Score: ${attempt['user_grade'] ?? 0}/${attempt['total_grade'] ?? 0} (${attempt['percentage'] ?? 0}%)',
                  style: style14Bold(),
                ),
                if (attempt['attempted_at'] != null)
                  Text(
                    attempt['attempted_at'],
                    style: style10Regular().copyWith(color: greyText()),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: borderRadius(radius: 12),
            ),
            child: Text(
              status.toString().toUpperCase(),
              style: style10Regular().copyWith(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizAttempt() {
    if (questions.isEmpty) {
      return Center(child: Text('No questions available', style: style14Regular()));
    }

    final question = questions[currentQuestionIndex];
    final questionId = question['id'].toString();
    final answers = question['answers'] as List? ?? [];

    return Column(
      children: [
        // Progress bar
        LinearProgressIndicator(
          value: (currentQuestionIndex + 1) / questions.length,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(bluePrimary()),
          minHeight: 4,
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: padding(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question text
                Container(
                  width: double.infinity,
                  padding: padding(horizontal: 18, vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: borderRadius(radius: 14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    question['title'] ?? 'Question',
                    style: style16Bold().copyWith(height: 1.5),
                  ),
                ),
                space(20),

                // Answer options
                ...List.generate(answers.length, (index) {
                  final answer = answers[index];
                  final answerId = answer['id'];
                  final isSelected = selectedAnswers[questionId]?.contains(answerId) ?? false;

                  return GestureDetector(
                    onTap: () => _selectAnswer(question['id'], answerId),
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: padding(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? bluePrimary().withOpacity(0.08) : Colors.white,
                        borderRadius: borderRadius(radius: 12),
                        border: Border.all(
                          color: isSelected ? bluePrimary() : Colors.grey[300]!,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? bluePrimary() : Colors.transparent,
                              border: Border.all(
                                color: isSelected ? bluePrimary() : Colors.grey[400]!,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, color: Colors.white, size: 16)
                                : null,
                          ),
                          space(0, width: 12),
                          Expanded(
                            child: Text(
                              answer['title'] ?? '',
                              style: style14Medium().copyWith(
                                color: isSelected ? bluePrimary() : Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),

        // Navigation buttons
        Container(
          padding: padding(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              if (currentQuestionIndex > 0)
                Expanded(
                  child: button(
                    onTap: () => setState(() => currentQuestionIndex--),
                    width: getSize().width / 2 - 30,
                    height: 48,
                    text: 'Previous',
                    bgColor: Colors.white,
                    textColor: bluePrimary(),
                    borderColor: bluePrimary(),
                    raduis: 12,
                  ),
                )
              else
                const Expanded(child: SizedBox()),
              space(0, width: 12),
              Expanded(
                child: button(
                  onTap: () {
                    if (currentQuestionIndex < questions.length - 1) {
                      setState(() => currentQuestionIndex++);
                    } else {
                      _confirmSubmit();
                    }
                  },
                  width: getSize().width / 2 - 30,
                  height: 48,
                  text: currentQuestionIndex < questions.length - 1 ? 'Next' : 'Finish',
                  bgColor: currentQuestionIndex < questions.length - 1 ? bluePrimary() : green77(),
                  textColor: Colors.white,
                  borderColor: Colors.transparent,
                  raduis: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmSubmit() {
    final answered = selectedAnswers.length;
    final total = questions.length;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Submit Quiz?'),
        content: Text('You have answered $answered out of $total questions.\n\nAre you sure you want to submit?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Review')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _submitQuiz();
            },
            child: Text('Submit', style: TextStyle(color: green77())),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    if (quizResult == null) {
      return Center(child: Text('No result data', style: style14Regular()));
    }

    final userGrade = quizResult!['user_grade'] ?? 0;
    final totalGrade = quizResult!['total_grade'] ?? 0;
    final percentage = quizResult!['percentage'] ?? 0;
    final status = quizResult!['status'] ?? 'unknown';
    final isPassed = status == 'passed';
    final canRetry = quizResult!['can_retry'] == true;

    return SingleChildScrollView(
      padding: padding(horizontal: 20, vertical: 30),
      child: Column(
        children: [
          // Result icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isPassed ? green77().withOpacity(0.1) : Colors.red.withOpacity(0.1),
            ),
            child: Icon(
              isPassed ? Icons.emoji_events : Icons.refresh,
              size: 50,
              color: isPassed ? green77() : Colors.red,
            ),
          ),
          space(20),

          Text(
            isPassed ? 'Congratulations!' : 'Keep Trying!',
            style: style20Bold().copyWith(
              color: isPassed ? green77() : Colors.red,
            ),
          ),
          space(8),
          Text(
            isPassed ? 'You passed the quiz' : 'You did not pass this time',
            style: style14Regular().copyWith(color: greyText()),
          ),
          space(30),

          // Score card
          Container(
            width: double.infinity,
            padding: padding(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: borderRadius(radius: 16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Percentage circle
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: (percentage is int ? percentage.toDouble() : (percentage as double)) / 100,
                          strokeWidth: 10,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isPassed ? green77() : Colors.red,
                          ),
                        ),
                      ),
                      Text(
                        '$percentage%',
                        style: style20Bold().copyWith(
                          color: isPassed ? green77() : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                space(20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text('$userGrade', style: style20Bold().copyWith(color: bluePrimary())),
                        Text('Your Score', style: style12Regular().copyWith(color: greyText())),
                      ],
                    ),
                    Container(width: 1, height: 40, color: Colors.grey[300]),
                    Column(
                      children: [
                        Text('$totalGrade', style: style20Bold()),
                        Text('Total', style: style12Regular().copyWith(color: greyText())),
                      ],
                    ),
                    Container(width: 1, height: 40, color: Colors.grey[300]),
                    Column(
                      children: [
                        Text(
                          status.toString().toUpperCase(),
                          style: style16Bold().copyWith(color: isPassed ? green77() : Colors.red),
                        ),
                        Text('Status', style: style12Regular().copyWith(color: greyText())),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          space(30),

          // Action buttons
          SizedBox(
            width: double.infinity,
            child: button(
              onTap: () => Navigator.pop(context),
              width: getSize().width,
              height: 50,
              text: 'Back to Chapter',
              bgColor: bluePrimary(),
              textColor: Colors.white,
              borderColor: Colors.transparent,
              raduis: 12,
            ),
          ),
          if (canRetry) ...[
            space(12),
            SizedBox(
              width: double.infinity,
              child: button(
                onTap: () {
                  setState(() {
                    showResult = false;
                    isAttempting = false;
                    quizResult = null;
                  });
                  _loadQuizDetails();
                },
                width: getSize().width,
                height: 50,
                text: 'Retry Quiz',
                bgColor: Colors.white,
                textColor: bluePrimary(),
                borderColor: bluePrimary(),
                raduis: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
