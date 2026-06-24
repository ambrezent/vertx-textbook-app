import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:webinar/app/services/textbook_service/textbook_service.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/components.dart';
import 'package:webinar/common/enums/error_enum.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/common/utils/html_utils.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';
import 'package:shimmer/shimmer.dart';

class TextbookAssignmentDetailPage extends StatefulWidget {
  static const String pageName = '/textbook-assignment-detail';
  const TextbookAssignmentDetailPage({super.key});

  @override
  State<TextbookAssignmentDetailPage> createState() =>
      _TextbookAssignmentDetailPageState();
}

class _TextbookAssignmentDetailPageState
    extends State<TextbookAssignmentDetailPage> {
  int? assignmentId;
  Map<String, dynamic>? assignmentData;
  bool isLoading = true;
  bool isSubmitting = false;
  List<PlatformFile> selectedFiles = [];
  final TextEditingController commentsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      assignmentId = args['assignmentId'];
      _loadAssignment();
    });
  }

  @override
  void dispose() {
    commentsController.dispose();
    super.dispose();
  }

  Future<void> _loadAssignment() async {
    if (assignmentId == null) return;
    setState(() => isLoading = true);

    try {
      final response = await TextbookService.getAssignmentDetails(assignmentId!);
      if (response != null && response['success'] == true) {
        setState(() {
          assignmentData = response['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showSnackBar(ErrorEnum.error, 'Failed to load assignment');
      }
    } catch (e) {
      setState(() => isLoading = false);
      showSnackBar(ErrorEnum.error, 'Error: $e');
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png', 'zip'],
    );

    if (result != null) {
      setState(() {
        selectedFiles.addAll(result.files);
      });
    }
  }

  Future<void> _submitAssignment() async {
    if (selectedFiles.isEmpty) {
      showSnackBar(ErrorEnum.error, 'Please attach at least one file');
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final filePaths = selectedFiles
          .where((f) => f.path != null)
          .map((f) => f.path!)
          .toList();

      final response = await TextbookService.submitAssignment(
        assignmentId!,
        filePaths,
        commentsController.text.isNotEmpty ? commentsController.text : null,
      );

      setState(() => isSubmitting = false);

      if (response != null && response['success'] == true) {
        showSnackBar(ErrorEnum.success, 'Assignment submitted successfully');
        _loadAssignment(); // Reload to show submission
        selectedFiles.clear();
        commentsController.clear();
      } else {
        showSnackBar(ErrorEnum.error, response?['message'] ?? 'Submission failed');
      }
    } catch (e) {
      setState(() => isSubmitting = false);
      showSnackBar(ErrorEnum.error, 'Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Assignment',
          style: style16Bold().copyWith(color: Colors.black87),
        ),
        centerTitle: true,
      ),
      body: isLoading ? _buildShimmer() : _buildContent(),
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

  Widget _buildContent() {
    if (assignmentData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            space(12),
            Text('Failed to load assignment', style: style14Regular().copyWith(color: greyText())),
            space(16),
            GestureDetector(
              onTap: _loadAssignment,
              child: Text('Tap to retry', style: style14Bold().copyWith(color: bluePrimary())),
            ),
          ],
        ),
      );
    }

    final submission = assignmentData!['submission'];
    final canSubmit = assignmentData!['can_submit'] == true;
    final isExpired = assignmentData!['is_expired'] == true;

    return SingleChildScrollView(
      padding: padding(horizontal: 20, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            assignmentData!['title'] ?? 'Untitled',
            style: style20Bold(),
          ),
          space(16),

          // Info cards
          _buildInfoRow(),
          space(20),

          // Description
          if (assignmentData!['description'] != null &&
              assignmentData!['description'].toString().isNotEmpty) ...[
            Text('Description', style: style16Bold()),
            space(8),
            Container(
              width: double.infinity,
              padding: padding(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: borderRadius(radius: 12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Text(
                HtmlUtils.stripTags(assignmentData!['description']),
                style: style14Regular().copyWith(height: 1.5),
              ),
            ),
            space(20),
          ],

          // Attachments from teacher
          if (assignmentData!['attachment_urls'] != null &&
              (assignmentData!['attachment_urls'] as List).isNotEmpty) ...[
            Text('Attachments', style: style16Bold()),
            space(8),
            ...List.generate(
              (assignmentData!['attachment_urls'] as List).length,
              (index) {
                final url = assignmentData!['attachment_urls'][index];
                final filename = url.toString().split('/').last;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: padding(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: borderRadius(radius: 10),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.attach_file, color: bluePrimary(), size: 20),
                      space(0, width: 10),
                      Expanded(
                        child: Text(
                          filename,
                          style: style12Regular(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.download, color: bluePrimary(), size: 20),
                    ],
                  ),
                );
              },
            ),
            space(20),
          ],

          // Status / Submission
          if (submission != null) ...[
            _buildSubmissionCard(submission),
            space(20),
          ],

          // Expired notice
          if (isExpired && submission == null) ...[
            Container(
              width: double.infinity,
              padding: padding(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: borderRadius(radius: 12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.timer_off, color: Colors.red[700], size: 22),
                  space(0, width: 10),
                  Expanded(
                    child: Text(
                      'This assignment has expired',
                      style: style14Bold().copyWith(color: Colors.red[700]),
                    ),
                  ),
                ],
              ),
            ),
            space(20),
          ],

          // Submit section
          if (canSubmit) ...[
            Text('Submit Assignment', style: style16Bold()),
            space(12),
            _buildFileSelector(),
            space(12),
            _buildCommentsField(),
            space(16),
            _buildSubmitButton(),
          ],

          space(40),
        ],
      ),
    );
  }

  Widget _buildInfoRow() {
    return Row(
      children: [
        Expanded(child: _buildInfoCard(
          Icons.grade_outlined,
          'Max Grade',
          '${assignmentData!['max_grade'] ?? '-'}',
          bluePrimary(),
        )),
        space(0, width: 10),
        Expanded(child: _buildInfoCard(
          Icons.check_circle_outline,
          'Pass Grade',
          '${assignmentData!['pass_grade'] ?? '-'}',
          green77(),
        )),
        space(0, width: 10),
        Expanded(child: _buildInfoCard(
          Icons.calendar_today,
          'Days Left',
          assignmentData!['days_remaining'] != null
              ? '${assignmentData!['days_remaining']}'
              : 'No limit',
          Colors.orange,
        )),
      ],
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: padding(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          space(6),
          Text(value, style: style16Bold().copyWith(color: color)),
          space(2),
          Text(label, style: style10Regular().copyWith(color: greyText()),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSubmissionCard(Map<String, dynamic> submission) {
    final status = submission['status'] ?? 'submitted';
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    switch (status) {
      case 'passed':
        statusColor = green77();
        statusIcon = Icons.check_circle;
        statusLabel = 'PASSED';
        break;
      case 'failed':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusLabel = 'FAILED';
        break;
      case 'resubmit':
        statusColor = Colors.orange;
        statusIcon = Icons.replay;
        statusLabel = 'RESUBMIT';
        break;
      case 'submitted':
        statusColor = bluePrimary();
        statusIcon = Icons.access_time;
        statusLabel = 'SUBMITTED';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.info;
        statusLabel = status.toString().toUpperCase();
    }

    return Container(
      width: double.infinity,
      padding: padding(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.05),
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 22),
              space(0, width: 8),
              Text('Your Submission', style: style16Bold().copyWith(color: statusColor)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: borderRadius(radius: 20),
                ),
                child: Text(
                  statusLabel,
                  style: style10Regular().copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          space(12),
          if (submission['grade'] != null) ...[
            Row(
              children: [
                Text('Grade: ', style: style14Regular().copyWith(color: greyText())),
                Text(
                  '${submission['grade']}/${assignmentData!['max_grade'] ?? '-'}',
                  style: style16Bold().copyWith(color: statusColor),
                ),
              ],
            ),
            space(6),
          ],
          if (submission['created_at'] != null) ...[
            Text(
              'Submitted: ${submission['created_at']}',
              style: style12Regular().copyWith(color: greyText()),
            ),
            space(6),
          ],
          if ((submission['teacher_feedback'] ?? submission['feedback']) != null &&
              (submission['teacher_feedback'] ?? submission['feedback']).toString().isNotEmpty) ...[
            space(8),
            Container(
              width: double.infinity,
              padding: padding(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: borderRadius(radius: 8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Feedback', style: style12Bold().copyWith(color: greyText())),
                  space(4),
                  Text(submission['teacher_feedback'] ?? submission['feedback'] ?? '', style: style14Regular()),
                ],
              ),
            ),
          ],
          // Resubmit notice
          if (status == 'resubmit' || status == 'failed') ...[
            space(12),
            Container(
              width: double.infinity,
              padding: padding(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: borderRadius(radius: 8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 20),
                  space(0, width: 8),
                  Expanded(
                    child: Text(
                      status == 'resubmit'
                          ? 'Your teacher has requested you to resubmit this assignment.'
                          : 'You did not pass. You may resubmit your assignment below.',
                      style: style12Regular().copyWith(color: Colors.orange[800]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFileSelector() {
    return Container(
      width: double.infinity,
      padding: padding(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius(radius: 12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          // Selected files
          ...selectedFiles.map((file) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(Icons.insert_drive_file, color: bluePrimary(), size: 18),
                space(0, width: 8),
                Expanded(
                  child: Text(
                    file.name,
                    style: style12Regular(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => selectedFiles.remove(file)),
                  child: Icon(Icons.close, color: Colors.red[400], size: 18),
                ),
              ],
            ),
          )),

          // Add file button
          GestureDetector(
            onTap: _pickFiles,
            child: Container(
              padding: padding(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: bluePrimary().withOpacity(0.3), style: BorderStyle.solid),
                borderRadius: borderRadius(radius: 8),
                color: bluePrimary().withOpacity(0.03),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.upload_file, color: bluePrimary(), size: 22),
                  space(0, width: 8),
                  Text(
                    selectedFiles.isEmpty ? 'Attach Files' : 'Add More Files',
                    style: style14Bold().copyWith(color: bluePrimary()),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentsField() {
    return TextField(
      controller: commentsController,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: 'Add comments (optional)',
        hintStyle: style14Regular().copyWith(color: Colors.grey[400]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: bluePrimary()),
        ),
        contentPadding: const EdgeInsets.all(14),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: button(
        onTap: isSubmitting ? () {} : _submitAssignment,
        width: getSize().width,
        height: 50,
        text: isSubmitting ? 'Submitting...' : 'Submit Assignment',
        bgColor: bluePrimary(),
        textColor: Colors.white,
        borderColor: Colors.transparent,
        raduis: 12,
      ),
    );
  }
}
