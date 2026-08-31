// TODO: implement
// TODO(refactor): belongs in features/history/presentation/screens/ later

import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config.dart';
import '../models.dart';
import '../providers.dart';
import '../storage_service.dart';
import 'widgets/common_widgets.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        ref.read(historySearchQueryProvider.notifier).state = query;
      }
    });
  }

  void _showDateFilterSheet(BuildContext context, WidgetRef ref) {
    const options = [
      ('all', 'All Time'),
      ('today', 'Today'),
      ('week', 'Last 7 Days'),
      ('month', 'Last 30 Days'),
    ];
    final current = ref.read(historyDateFilterProvider);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: RadioGroup<String>(
            groupValue: current,
            onChanged: (value) {
              if (value != null) {
                ref.read(historyDateFilterProvider.notifier).state = value;
              }
              Navigator.of(sheetContext).pop();
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.space16),
                  child: Text('Filter by Date', style: AppTextStyles.h4),
                ),
                ...options.map((opt) {
                  final (val, label) = opt;
                  return RadioListTile<String>(
                    title: Text(label, style: AppTextStyles.body),
                    value: val,
                    activeColor: AppColors.primaryTeal,
                  );
                }),
                const SizedBox(height: AppSpacing.space8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(historyProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.space16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Scan History', style: AppTextStyles.h2),
                  IconButton(
                    icon: const Icon(Icons.filter_list_rounded, color: AppColors.textPrimary),
                    onPressed: () => _showDateFilterSheet(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by scan ID',
                  hintStyle: AppTextStyles.body,
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                  filled: true,
                  fillColor: AppColors.rowBackground,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.row),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space8),
              Expanded(
                child: historyAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Couldn\'t load history: $err')),
                  data: (entries) {
                    if (entries.isEmpty) {
                      return const Center(child: Text('No scans yet.', style: AppTextStyles.body));
                    }
                    return ListView.separated(
                      itemCount: entries.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, color: AppColors.divider),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return HistoryRow(
                          thumbnailPath: entry.thumbnailPath,
                          scanId: entry.id,
                          formattedDateTime:
                              ref.watch(settingsProvider).formatDate(entry.scannedAt),
                          matchConfidence: entry.matchConfidence,
                          onTap: () {
                            final rawData = StorageService.instance.getScanReport(entry.id);
                            if (rawData != null) {
                              try {
                                final report = ScanReport.fromJson(Map<String, dynamic>.from(rawData));
                                ref.read(scanProvider.notifier).setReport(report);
                              } catch (_) {}
                            }
                            context.push('/result', extra: {
                              'featureType': '',
                              'scanId': entry.id,
                            });
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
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

class HistoryRow extends StatelessWidget {
  final String thumbnailPath;
  final String scanId;
  final String formattedDateTime;
  final double matchConfidence;
  final VoidCallback onTap;

  const HistoryRow({
    super.key,
    required this.thumbnailPath,
    required this.scanId,
    required this.formattedDateTime,
    required this.matchConfidence,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocal = !thumbnailPath.startsWith('http');
    // Decode at the resolution it's actually displayed at (52x52 logical
    // px) instead of the source photo's full camera resolution — a phone
    // photo can be 3000px+ wide, so this avoids decoding/holding ~99% of
    // pixels in memory that are immediately thrown away by the resize.
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final thumbCachePx = (52 * devicePixelRatio).round();
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.row),
              child: isLocal
                  ? Image.file(
                      File(thumbnailPath),
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      cacheWidth: thumbCachePx,
                      cacheHeight: thumbCachePx,
                      errorBuilder: (_, _, _) => Container(
                        width: 52,
                        height: 52,
                        color: AppColors.chipPurple,
                        child: const Icon(Icons.broken_image, color: AppColors.primaryDark),
                      ),
                    )
                  : Image.network(
                      thumbnailPath,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      cacheWidth: thumbCachePx,
                      cacheHeight: thumbCachePx,
                      errorBuilder: (_, _, _) => Container(
                        width: 52,
                        height: 52,
                        color: AppColors.chipPurple,
                        child: const Icon(Icons.broken_image, color: AppColors.primaryDark),
                      ),
                    ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(scanId, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(formattedDateTime, style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.chipGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${matchConfidence.toStringAsFixed(0)}%',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}