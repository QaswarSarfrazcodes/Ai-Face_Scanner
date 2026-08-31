import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException, Supabase;

import '../config.dart';
import '../providers.dart';
import '../utils/input_sanitizer.dart';
import 'widgets/common_widgets.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _errorText;
  bool _isSaving = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final currentPassword = _currentPasswordController.text;
    final newPassword = _newPasswordController.text;
    final confirm = _confirmPasswordController.text;

    if (currentPassword.isEmpty) {
      setState(() => _errorText = 'Please enter your current password.');
      return;
    }

    final passwordError = InputSanitizer.validatePassword(newPassword, minLength: 6);
    if (passwordError != null) {
      setState(() => _errorText = passwordError);
      return;
    }

    if (newPassword != confirm) {
      setState(() => _errorText = 'Passwords do not match.');
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    try {
      // Step 1: Re-authenticate with current password
      final email = ref.read(authProvider)?.email ?? '';
      if (email.isNotEmpty) {
        await Supabase.instance.client.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
      }

      // Step 2: Update to new password
      await ref.read(apiServiceProvider).changePassword(newPassword);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Password updated successfully'),
            backgroundColor: AppColors.primaryTeal,
          ),
        );
        Navigator.of(context).maybePop();
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() => _errorText = e.message.toLowerCase().contains('invalid')
            ? 'Current password is incorrect.'
            : e.message);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = 'Failed to update password: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Change Password'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Current Password'),
            _PasswordField(
              controller: _currentPasswordController,
              obscureText: _obscureCurrent,
              onToggle: () =>
                  setState(() => _obscureCurrent = !_obscureCurrent),
            ),
            const SizedBox(height: AppSpacing.space20),
            const SectionLabel('New Password'),
            _PasswordField(
              controller: _newPasswordController,
              obscureText: _obscureNew,
              onToggle: () => setState(() => _obscureNew = !_obscureNew),
            ),
            const SizedBox(height: AppSpacing.space20),
            const SectionLabel('Confirm New Password'),
            _PasswordField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirm,
              onToggle: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: AppSpacing.space12),
              Text(
                _errorText!,
                style: AppTextStyles.body.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.space32),
            PrimaryButton(
              label: _isSaving ? 'Updating...' : 'Update Password',
              onPressed: _isSaving ? null : _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscureText;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.controller,
    required this.obscureText,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Enter password',
        hintStyle: AppTextStyles.body,
        filled: true,
        fillColor: AppColors.rowBackground,
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.textMuted,
            size: 20,
          ),
          onPressed: onToggle,
        ),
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
