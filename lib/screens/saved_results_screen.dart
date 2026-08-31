import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../config.dart';
import '../providers.dart';
import '../models.dart';
import '../storage_service.dart';
import 'widgets/common_widgets.dart';
import 'history_screen.dart' show HistoryRow;

class SavedResultsScreen extends ConsumerWidget {
  const SavedResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedAsync = ref.watch(savedResultsProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: const ScreenHeader(title: 'Saved Scans'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Your Saved Results', style: AppTextStyles.h3),
              const SizedBox(height: AppSpacing.space16),
              Expanded(
                child: savedAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Couldn\'t load saved scans: $err')),
                  data: (entries) {
                    if (entries.isEmpty) {
                      return const Center(
                        child: Text(
                          'No saved scans yet.',
                          style: AppTextStyles.body,
                        ),
                      );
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
    );
  }
}
