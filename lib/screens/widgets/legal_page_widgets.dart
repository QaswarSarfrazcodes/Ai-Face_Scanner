import 'package:flutter/material.dart';
import '../../config.dart';

/// Gradient header banner used at the top of Privacy Policy / Terms of
/// Service / About App — shared so all "content" pages look consistent.
class LegalPageHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const LegalPageHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryTeal, AppColors.primaryDark],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppRadius.row),
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: AppSpacing.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.h3.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.body
                      .copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One section of legal/info copy as a card with a leading icon-chip,
/// matching the icon-chip visual language already used for settings rows
/// (see SettingsTile/_IconChip in common_widgets.dart).
class LegalSectionCard extends StatelessWidget {
  final IconData icon;
  final Color chipColor;
  final Color iconColor;
  final String title;
  final String body;

  const LegalSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.chipColor = AppColors.chipTeal,
    this.iconColor = AppColors.primaryDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: chipColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Text(title, style: AppTextStyles.h4.copyWith(fontSize: 15)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(body, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
