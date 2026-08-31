import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';

import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    const navIndex = 2;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Profile'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.space8),

              ProfileHeaderCard(
                name: user?.name.isNotEmpty == true ? user!.name : 'User',
                email: user?.email ?? '',
                avatarUrl: user?.avatarUrl,
                onTap: () => context.push('/settings/profile-information'),
              ),

              const SizedBox(height: AppSpacing.space24),

              MenuTile(
                icon: Icons.star_border_rounded,
                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                label: 'Rate Us',
                onTap: () => InAppReview.instance.requestReview(),
              ),
              MenuTile(
                icon: Icons.feedback_outlined,
                iconColor: AppColors.primaryTeal,
                chipColor: AppColors.chipTeal,
                label: 'Send Feedback',
                onTap: () => showFeedbackSheet(context),
              ),
              MenuTile(
                icon: AssetConstants.profilePrivacyPolicy,

                iconColor: AppColors.secondaryBlue,
                chipColor: AppColors.chipBlue,
                label: 'Privacy policy',
                onTap: () => context.push('/privacy-policy'),
              ),
              MenuTile(
                icon: AssetConstants.profileTermsOfService,

                iconColor: AppColors.primaryDark,
                chipColor: AppColors.chipPurple,
                label: 'Terms of Services',
                onTap: () => context.push('/terms'),
              ),
              MenuTile(
                icon: AssetConstants.profileAboutApp,

                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                label: 'About App',
                onTap: () => context.push('/about-app'),
              ),
              MenuTile(
                icon: Icons.settings_outlined,
                iconColor: AppColors.primaryTeal,
                chipColor: AppColors.chipTeal,
                label: 'Settings',
                onTap: () => context.push('/settings'),
              ),

              const SizedBox(height: AppSpacing.space24),

              LogoutButton(onTap: () => _confirmLogout(context, ref)),

              const SizedBox(height: AppSpacing.space24),
            ],
          ),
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

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You\'ll need to sign in again to use the app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
