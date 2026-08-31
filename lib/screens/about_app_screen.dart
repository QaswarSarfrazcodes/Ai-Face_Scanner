import 'package:flutter/material.dart';

import '../config.dart';
import 'widgets/common_widgets.dart';
import 'widgets/legal_page_widgets.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  static const _features = [
    (Icons.star_outline, 'Celebrity Look Alike', 'Find which celebrity you resemble most.'),
    (Icons.favorite_outline, 'Beauty Score', 'Get a fun composite score out of 5.'),
    (Icons.face_outlined, 'Face Shape', 'Discover your face shape category.'),
    (Icons.people_outline, 'Face Resemblance', 'Compare similarity between two photos.'),
    (Icons.person_outline, 'Age & Gender', 'An AI estimate from your photo.'),
    (Icons.balance_outlined, 'Facial Symmetry', 'See how symmetric your features are.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'About App'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryTeal, AppColors.primaryDark],
                    ),
                  ),
                  child: const Icon(Icons.face_retouching_natural,
                      color: Colors.white, size: 44),
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              const Center(
                child: Text('AI Face Analyzer', style: AppTextStyles.h3),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text('Version 1.0.0', style: AppTextStyles.caption),
              ),
              const SizedBox(height: AppSpacing.space24),

              Text(
                'Welcome to AI Face Analyzer — your personal AI-powered aesthetics and facial analysis engine. '
                'Leveraging cutting-edge neural networks, we provide instant, deep insights into your facial symmetry, resemblance, and aesthetic proportions. '
                'Discover your unique metrics in seconds with enterprise-grade privacy.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: AppSpacing.space20),

              Text('Core Capabilities', style: AppTextStyles.h4.copyWith(fontSize: 15)),
              const SizedBox(height: AppSpacing.space8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    for (final feature in _features)
                      ListTile(
                        leading: Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.chipTeal,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(feature.$1, color: AppColors.primaryDark, size: 18),
                        ),
                        title: Text(feature.$2,
                            style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                        subtitle: Text(feature.$3, style: AppTextStyles.caption),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.space16),

              const LegalSectionCard(
                icon: Icons.shield_outlined,
                chipColor: AppColors.chipBlue,
                title: 'Enterprise-Grade Privacy',
                body: 'Your biometric data is ephemeral. Photos are processed exclusively for your session '
                    'and are immediately purged. We never sell your data or train external models on your face.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.handshake_outlined,
                chipColor: AppColors.chipPurple,
                title: 'Acknowledgements',
                body: 'Built with Flutter. Ads served via Google AdMob.',
              ),
              const SizedBox(height: AppSpacing.space12),

              const LegalSectionCard(
                icon: Icons.email_outlined,
                chipColor: AppColors.chipOrange,
                title: 'Dedicated Support',
                body: 'Encountered an issue or have a feature request? Our dedicated AI support team '
                    'is available at support@aifaceanalyzer.app.',
              ),
              const SizedBox(height: AppSpacing.space16),
            ],
          ),
        ),
      ),
    );
  }
}
