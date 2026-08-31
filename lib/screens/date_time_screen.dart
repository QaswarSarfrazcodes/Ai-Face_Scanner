import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config.dart';
import '../providers.dart';
import 'widgets/common_widgets.dart';

class DateTimeSettingsScreen extends ConsumerWidget {
  const DateTimeSettingsScreen({super.key});

  static const _dateFormats = [
    'MM/dd/yyyy',
    'dd/MM/yyyy',
    'yyyy-MM-dd',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Date & Time'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            const SectionLabel('Date Format'),
            SettingsGroupCard(
              children: _dateFormats
                  .map(
                    (format) => _DateFormatRow(
                      label: format,
                      selected: prefs.dateFormat == format,
                      onTap: () => notifier.setDateFormat(format),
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

class _DateFormatRow extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DateFormatRow({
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
