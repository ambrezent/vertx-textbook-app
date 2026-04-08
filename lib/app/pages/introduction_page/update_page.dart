import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webinar/common/common.dart';
import 'package:webinar/common/utils/app_text.dart';
import 'package:webinar/config/colors.dart';
import 'package:webinar/config/styles.dart';

class ForceUpdatePage extends StatelessWidget {
  static const String pageName = '/force-update';

  final String latestVersion;
  final String releaseNotes;
  final String updateUrl;

  const ForceUpdatePage({
    super.key,
    required this.latestVersion,
    required this.releaseNotes,
    required this.updateUrl,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Update icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: purplePrimary().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Icon(
                    Icons.system_update,
                    size: 60,
                    color: purplePrimary(),
                  ),
                ),

                space(32),

                Text(
                  'Update Required',
                  style: style16Bold().copyWith(fontSize: 22),
                ),

                space(12),

                Text(
                  'A new version ($latestVersion) is available. Please update the app to continue using it.',
                  textAlign: TextAlign.center,
                  style: style14Regular().copyWith(color: greyB2),
                ),

                if (releaseNotes.isNotEmpty) ...[
                  space(24),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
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
                ],

                const Spacer(),

                // Update button
                SizedBox(
                  width: double.infinity,
                  height: 52,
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

                space(40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
