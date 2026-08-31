import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Notifications'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Preferences'),
            SettingsGroupCard(children: [
              _NotificationToggleRow(
                icon: Icons.notifications_none_rounded,
                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                title: 'Push Notifications',
                subtitle: 'Get alerts about new features and scan results',
                value: prefs.pushNotificationsEnabled,
                onChanged: notifier.togglePushNotifications,
              ),
              _NotificationToggleRow(
                icon: Icons.mail_outline_rounded,
                iconColor: AppColors.secondaryBlue,
                chipColor: AppColors.chipBlue,
                title: 'Email Notifications',
                subtitle: 'Receive updates and offers via email',
                value: prefs.emailNotificationsEnabled,
                onChanged: notifier.toggleEmailNotifications,
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _NotificationToggleRow extends StatelessWidget {
  final dynamic icon;
  final Color iconColor;
  final Color chipColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationToggleRow({
    required this.icon,
    required this.iconColor,
    required this.chipColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: chipColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: DynamicIcon(icon: icon, color: iconColor, size: 20),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge
                      .copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primaryTeal,
          ),
        ],
      ),
    );
  }
}
