// TODO: implement — settings + feedback + privacy + terms links
// TODO(refactor): belongs in features/settings/presentation/screens/ later

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(settingsProvider);
    const navIndex = 3;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: ScreenHeader(
        title: 'Settings',
        onBack: () {
          // Settings is a root GoRoute — Navigator.pop() has no effect.
          // Go back to home in all scenarios (bottom nav, deep link, etc.).
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Account'),
            SettingsGroupCard(children: [
              SettingsTile(
                icon: AssetConstants.settingsProfileInfo,

                iconColor: AppColors.secondaryBlue,
                chipColor: AppColors.chipBlue,
                title: 'Profile Information',
                subtitle: 'View and edit your profile details',
                onTap: () => context.push('/settings/profile-information'),
              ),
              SettingsTile(
                icon: AssetConstants.settingsChangePassword,

                iconColor: AppColors.success,
                chipColor: AppColors.chipGreen,
                title: 'Change Password',
                subtitle: 'Update your account password',
                onTap: () => context.push('/settings/change-password'),
              ),
              SettingsTile(
                icon: AssetConstants.settingsSecurityShield,

                iconColor: AppColors.primaryDark,
                chipColor: AppColors.chipPurple,
                title: 'Security',
                subtitle: 'Manage 2FA and login security',
                onTap: () => context.push('/settings/security'),
              ),
            ]),

            const SizedBox(height: AppSpacing.space24),

            const SectionLabel('Preferences'),
            SettingsGroupCard(children: [
              SettingsTile(
                icon: AssetConstants.settingsNotifications,
                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                title: 'Notification Settings',
                subtitle: 'Manage email and push notifications',
                onTap: () => context.push('/settings/notifications'),
              ),
              SettingsTile(
                icon: Icons.language_rounded,
                iconColor: AppColors.secondaryBlue,
                chipColor: AppColors.chipBlue,
                title: 'Language',
                subtitle: 'Change app language',
                trailingText: prefs.language,
                onTap: () => context.push('/settings/language'),
              ),
              SettingsTile(
                icon: AssetConstants.settingsDateTime,
                iconColor: AppColors.primaryDark,
                chipColor: AppColors.chipPurple,
                title: 'Date and Time',
                subtitle: 'Set your preferred date and time format',
                onTap: () => context.push('/settings/date-time'),
              ),
            ]),
            const SizedBox(height: AppSpacing.space24),

            const SectionLabel('Support & Feedback'),
            SettingsGroupCard(children: [
              SettingsTile(
                icon: Icons.feedback_outlined,
                iconColor: AppColors.primaryTeal,
                chipColor: AppColors.chipTeal,
                title: 'Send Feedback',
                subtitle: 'Rate your experience or request a feature',
                onTap: () => showFeedbackSheet(context),
              ),
              SettingsTile(
                icon: AssetConstants.profileAboutApp,
                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                title: 'About App',
                subtitle: 'App version and information',
                onTap: () => context.push('/about-app'),
              ),
            ]),

            const SizedBox(height: AppSpacing.space24),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: navIndex,
        onTap: (index) {
          ref.read(bottomNavIndexProvider.notifier).state = index;
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/history');
              break;
            case 2:
              context.go('/profile');
              break;
            case 3:
              context.go('/settings');
              break;
          }
        },
      ),
    );
  }
}