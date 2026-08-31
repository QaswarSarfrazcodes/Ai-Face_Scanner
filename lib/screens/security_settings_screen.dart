import 'package:flutter/material.dart';

import '../config.dart';
import '../storage_service.dart';
import 'widgets/common_widgets.dart';

class SecuritySettingsScreen extends StatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  State<SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<SecuritySettingsScreen> {
  static const _keyBiometricLock = 'security_biometric_lock';
  static const _keyTwoFactor = 'security_two_factor';

  late bool _biometricLock;
  late bool _twoFactor;

  @override
  void initState() {
    super.initState();
    _biometricLock =
        StorageService.instance.get<bool>(_keyBiometricLock, defaultValue: false) ??
            false;
    _twoFactor =
        StorageService.instance.get<bool>(_keyTwoFactor, defaultValue: false) ??
            false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Security'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Login Security'),
            SettingsGroupCard(children: [
              _ToggleRow(
                icon: Icons.fingerprint_rounded,
                iconColor: AppColors.primaryDark,
                chipColor: AppColors.chipTeal,
                title: 'Biometric Lock',
                subtitle: 'Use Face ID / Fingerprint to unlock the app',
                value: _biometricLock,
                onChanged: (value) {
                  setState(() => _biometricLock = value);
                  StorageService.instance.put(_keyBiometricLock, value);
                },
              ),
              _ToggleRow(
                icon: Icons.verified_user_outlined,
                iconColor: AppColors.secondaryBlue,
                chipColor: AppColors.chipBlue,
                title: 'Two-Factor Authentication',
                subtitle: 'Add an extra layer of security to your account',
                value: _twoFactor,
                onChanged: (value) {
                  setState(() => _twoFactor = value);
                  StorageService.instance.put(_keyTwoFactor, value);
                },
              ),
            ]),
            const SizedBox(height: AppSpacing.space24),
            const SectionLabel('Devices'),
            SettingsGroupCard(children: [
              SettingsTile(
                icon: Icons.devices_other_outlined,
                iconColor: AppColors.warning,
                chipColor: AppColors.chipOrange,
                title: 'Active Sessions',
                subtitle: 'Manage devices signed into your account',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Coming soon')),
                  );
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final dynamic icon;
  final Color iconColor;
  final Color chipColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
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
