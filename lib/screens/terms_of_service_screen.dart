import 'package:flutter/material.dart';

import '../config.dart';
import 'widgets/common_widgets.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Terms of Service'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: TermsOfServiceBody(),
        ),
      ),
    );
  }
}

/// The Terms of Service content — kept concise with only the most essential
/// sections. Reused both in TermsOfServiceScreen (standalone) and
/// TermsAcceptanceScreen (onboarding gate).
class TermsOfServiceBody extends StatelessWidget {
  const TermsOfServiceBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Header Banner ──────────────────────────────────────────────
        _TermsHeader(),
        const SizedBox(height: AppSpacing.space20),

        // ── Compact section list ────────────────────────────────────────
        _CompactSection(
          icon: Icons.fact_check_outlined,
          color: const Color(0xFF0D4F4A),
          title: '1. Terms & Conditions',
          body: 'By downloading or using AI Face Analyzer, these terms will automatically apply to you. You should make sure that you read them carefully before using the app. You are not allowed to copy, modify, or attempt to extract the source code of the app in any way.',
        ),
        _CompactSection(
          icon: Icons.face_retouching_natural,
          color: const Color(0xFF0F766E),
          title: '2. Analysis & Results',
          body: 'AI Face Analyzer uses artificial intelligence to generate results. These results are estimations intended for entertainment and personal use only. They are not to be used for medical, diagnostic, or professional purposes.',
        ),
        _CompactSection(
          icon: Icons.person_outline,
          color: const Color(0xFF7C3AED),
          title: '3. Data & Privacy',
          body: 'We respect your privacy. All biometric data and images processed during your session are ephemeral. We do not store your face data on our servers, nor do we sell it to third parties or use it to train external AI models.',
        ),
        _CompactSection(
          icon: Icons.workspace_premium_outlined,
          color: const Color(0xFFD97706),
          title: '4. Subscriptions & Billing',
          body: 'Premium features require an active subscription. Subscriptions automatically renew unless canceled at least 24 hours before the current period ends. You can manage and cancel your subscriptions in your device\'s account settings.',
        ),
        _CompactSection(
          icon: Icons.shield_outlined,
          color: const Color(0xFF0369A1),
          title: '5. Limitation of Liability',
          body: 'The service is provided on an "as is" and "as available" basis. AI Face Analyzer and its affiliates shall not be held liable for any indirect, incidental, or consequential damages arising from your use of the AI analyses.',
        ),
        _CompactSection(
          icon: Icons.email_outlined,
          color: const Color(0xFF059669),
          title: '6. Contact & Disputes',
          body: 'For legal inquiries or disputes, please contact our legal team at legal@aifaceanalyzer.app. These terms are governed by applicable digital distribution laws.',
        ),

        const SizedBox(height: AppSpacing.space8),
        Center(
          child: Text(
            'Last updated: January 1, 2026',
            style: AppTextStyles.caption.copyWith(color: const Color(0xFF9CA3AF)),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Private widgets — only used inside this file
// ─────────────────────────────────────────────────────────────────────────────

class _TermsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space20,
        vertical: AppSpacing.space24,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D4F4A), Color(0xFF0F766E)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.description_outlined, color: Colors.white, size: 28),
          ),
          const SizedBox(width: AppSpacing.space16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Terms of Service',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Please read before continuing',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSection extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _CompactSection({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Colored icon pill
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: AppSpacing.space12),

          // Text block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1C1C1E),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
