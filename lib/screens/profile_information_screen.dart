import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../providers.dart';
import '../utils/input_sanitizer.dart';
import 'widgets/common_widgets.dart';

class ProfileInformationScreen extends ConsumerStatefulWidget {
  const ProfileInformationScreen({super.key});

  @override
  ConsumerState<ProfileInformationScreen> createState() =>
      _ProfileInformationScreenState();
}

class _ProfileInformationScreenState
    extends ConsumerState<ProfileInformationScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider);
    _nameController = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final name = InputSanitizer.sanitizeName(_nameController.text);

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    try {
      await ref.read(apiServiceProvider).updateProfile(name: name);
      final currentUser = ref.read(authProvider);
      if (currentUser != null) {
        ref.read(authProvider.notifier).setUser(currentUser.copyWith(name: name));
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Profile updated successfully'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update profile: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider);
    final email = user?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Profile Information'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Name'),
            _ProfileInputField(
              controller: _nameController,
              hint: 'Enter your name',
            ),
            const SizedBox(height: AppSpacing.space20),
            const SectionLabel('Email Address'),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space16,
                vertical: AppSpacing.space12,
              ),
              decoration: BoxDecoration(
                color: AppColors.rowBackground,
                borderRadius: BorderRadius.circular(AppRadius.row),
                border: Border.all(color: AppColors.divider.withValues(alpha: 0.5)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      email.isNotEmpty ? email : 'No email associated',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: email.isNotEmpty ? AppColors.textPrimary : AppColors.textMuted,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Email is managed securely by your auth provider.',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.space32),
            PrimaryButton(label: 'Save Changes', onPressed: _handleSave),
          ],
        ),
      ),
    );
  }
}

class _ProfileInputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _ProfileInputField({
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.body,
        filled: true,
        fillColor: AppColors.rowBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.row),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
