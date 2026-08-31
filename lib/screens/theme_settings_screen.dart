import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../models.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  static const _themes = [
    ThemeSetting.light,
    ThemeSetting.dark,
    ThemeSetting.system,
  ];

  static const _icons = {
    ThemeSetting.light: Icons.light_mode_outlined,
    ThemeSetting.dark: Icons.dark_mode_outlined,
    ThemeSetting.system: Icons.brightness_auto_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Theme'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Appearance'),
            SettingsGroupCard(
              children: _themes
                  .map(
                    (theme) => _ThemeRow(
                      icon: _icons[theme]!,
                      label: theme.label,
                      selected: prefs.theme == theme,
                      onTap: () => notifier.setTheme(theme),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space16,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primaryTeal : AppColors.textMuted,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected
                      ? AppColors.primaryTeal
                      : AppColors.textPrimary,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.primaryTeal, size: 20)
            else
              const Icon(Icons.circle_outlined,
                  color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
