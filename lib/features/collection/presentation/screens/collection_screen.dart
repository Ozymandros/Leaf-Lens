import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/scan_result.dart';
import '../providers/collection_provider.dart';
import '../widgets/scan_result_tile.dart';

/// Screen that displays the user's saved plant scans.
///
/// Shows a list of [ScanResult] entries, ordered by most recent first.
/// Supports pull-to-refresh and empty-state handling.
final class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scansAsync = ref.watch(scanResultsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Collection'),
      ),
      body: switch (scansAsync) {
        AsyncData(:final value) when value.isEmpty => _buildEmptyState(theme),
        AsyncData(:final value) => _buildScanList(value, ref),
        AsyncError(:final error) => _buildErrorState(context, error),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildScanList(List<ScanResult> scans, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(scanResultsProvider);
        return ref.read(scanResultsProvider.future);
      },
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: scans.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return ScanResultTile(
            scan: scans[index],
            onDelete: () => _deleteScan(scan: scans[index], ref: ref),
            key: ValueKey(scans[index].imagePath),
          );
        },
      ),
    );
  }

  Future<void> _deleteScan({
    required ScanResult scan,
    required WidgetRef ref,
  }) async {
    final repository = ref.read(collectionRepositoryProvider);
    await repository.delete(scan.imagePath);
    ref.invalidate(scanResultsProvider);
    ref.invalidate(scanCountProvider);
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.eco_outlined,
              size: 80,
              color: theme.colorScheme.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No plants scanned yet',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Start scanning plants to build your collection.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, Object error) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Could not load collection',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
