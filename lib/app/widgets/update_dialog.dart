import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/data/app_data.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class UpdateDialog {
  static Future<bool> show(
    BuildContext context, {
    required String latestVersion,
    required String releaseNotes,
    required String updateUrl,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _UpdateBottomSheet(
        latestVersion: latestVersion,
        releaseNotes: releaseNotes,
        updateUrl: updateUrl,
      ),
    );
    return result ?? false;
  }
}

class _UpdateBottomSheet extends StatelessWidget {
  final String latestVersion;
  final String releaseNotes;
  final String updateUrl;

  const _UpdateBottomSheet({
    required this.latestVersion,
    required this.releaseNotes,
    required this.updateUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          space(20),

          // Update icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: purplePrimary().withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              Icons.system_update,
              size: 40,
              color: purplePrimary(),
            ),
          ),

          space(20),

          Text(
            'Update Available',
            style: style16Bold().copyWith(fontSize: 20),
          ),

          space(8),

          Text(
            'Version $latestVersion is available',
            textAlign: TextAlign.center,
            style: style14Regular().copyWith(color: greyB2),
          ),

          if (releaseNotes.isNotEmpty) ...[
            space(16),

            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What's New",
                      style: style14Regular().copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    space(8),
                    Text(
                      releaseNotes,
                      style: style12Regular().copyWith(color: greyB2),
                    ),
                  ],
                ),
              ),
            ),
          ],

          space(24),

          // Update button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () async {
                final uri = Uri.parse(updateUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: purplePrimary(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Update Now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          space(12),

          // Later button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: TextButton(
              onPressed: () async {
                await AppData.saveSkippedVersion(latestVersion);
                if (context.mounted) {
                  Navigator.of(context).pop(false);
                }
              },
              style: TextButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                'Later',
                style: TextStyle(
                  color: greyB2,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          space(16),
        ],
      ),
    );
  }
}
