import 'package:flutter/material.dart';

import '../config.dart';
import 'widgets/common_widgets.dart';
import 'widgets/legal_page_widgets.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Privacy Policy'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LegalPageHeader(
                icon: Icons.shield_outlined,
                title: 'Privacy Policy',
                subtitle: 'Last updated: January 1, 2026',
              ),
              const SizedBox(height: AppSpacing.space16),
              Text(
                'This Privacy Policy explains how AI Face Scanner ("we", "our", '
                '"the app") collects, uses, and protects your information when '
                'you use our facial analysis features. This is a placeholder '
                'policy for a project in development and should be reviewed by '
                'legal counsel before the app is published.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.space16),

              const LegalSectionCard(
                icon: Icons.folder_outlined,
                chipColor: AppColors.chipTeal,
                title: 'Information We Collect',
                body: 'We collect the photos and facial images you capture or upload '
                    'for analysis, basic account information (such as your name and '
                    'email address), and usage data (such as which features you use '
                    'and how often) to help us operate and improve the app.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.face_retouching_natural_outlined,
                chipColor: AppColors.chipBlue,
                title: 'How Facial Images Are Processed',
                body: 'When you scan a photo, it is sent securely to our analysis '
                    'backend to generate results for features such as Age & Gender, '
                    'Celebrity Look Alike, Face Shape, Face Resemblance, Facial '
                    'Symmetry, and Beauty Score. Your facial images are not used to '
                    'train third-party AI models. Images are processed only for the '
                    'purpose of generating your results and are not retained beyond '
                    'what is needed to do so, unless you explicitly choose to save a '
                    'result to your history.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.campaign_outlined,
                chipColor: AppColors.chipOrange,
                title: 'Third-Party Services',
                body: 'We use Google AdMob to display advertisements within the app. '
                    'AdMob may collect and process data such as device identifiers '
                    'and advertising interaction data in accordance with its own '
                    'privacy policy. We do not share your facial images with '
                    'advertising partners.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.verified_user_outlined,
                chipColor: AppColors.chipPurple,
                title: 'Your Rights',
                body: 'You can request access to or deletion of your account data at '
                    'any time by contacting us. You can also revoke the app\'s '
                    'camera and photo library permissions at any time from your '
                    'device settings, which will prevent the app from accessing new '
                    'photos.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.child_care_outlined,
                chipColor: AppColors.chipGreen,
                title: 'Children\'s Privacy',
                body: 'AI Face Scanner is not directed at children under the age of '
                    '13, and we do not knowingly collect personal information from '
                    'children under 13. If you believe a child has provided us with '
                    'personal information, please contact us so we can remove it.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.update,
                chipColor: AppColors.chipTeal,
                title: 'Changes to This Policy',
                body: 'We may update this Privacy Policy from time to time. Continued '
                    'use of the app after changes are posted constitutes acceptance '
                    'of the updated policy.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.email_outlined,
                chipColor: AppColors.chipBlue,
                title: 'Contact Us',
                body: 'If you have questions about this Privacy Policy or how your '
                    'data is handled, please contact us at support@aifacescanner.app.',
              ),
              const SizedBox(height: AppSpacing.space16),
            ],
          ),
        ),
      ),
    );
  }
}
