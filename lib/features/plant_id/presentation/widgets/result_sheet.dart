import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/failures.dart';
import '../../../collection/domain/entities/scan_result.dart';
import '../../../collection/presentation/providers/collection_provider.dart';
import '../providers/plant_id_provider.dart';
import 'result_card.dart';
import 'package:permission_handler/permission_handler.dart';

/// A sliding bottom sheet that displays plant identification results.
///
/// Shows the [ResultCard] on success, or appropriate error UI
/// for connectivity, permission, and identification failures.
/// Includes a "Scan Another" button to reset the flow.
final class ResultSheet extends ConsumerWidget {
  const ResultSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(plantIdProvider);
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.65,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 16,
              bottom: bottomPadding + 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHandle(),
                const SizedBox(height: 16),
                if (state.plant != null) ...[
                  ResultCard(plant: state.plant!),
                  const SizedBox(height: 20),
                  _buildActionButtons(context, ref),
                ] else if (state.failure != null) ...[
                  _buildErrorState(context, state.failure!, ref),
                  const SizedBox(height: 20),
                  _buildActionButtons(context, ref),
                ] else if (state.isLoading) ...[
                  _buildLoadingState(context),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade400,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Analyzing your photo...',
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'This may take a few seconds',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    Failure failure,
    WidgetRef ref,
  ) {
    final (icon, title, action) = switch (failure) {
      const NoInternetFailure() => (
          Icons.wifi_off,
          'No Internet Connection',
          'Please check your connection and try again.',
        ),
      const CameraPermissionFailure() => (
          Icons.no_photography,
          'Camera Access Required',
          'Please enable camera permissions in Settings.',
        ),
      const PlantNotFoundFailure() => (
          Icons.search_off,
          'Plant Not Found',
          'Try a clearer photo with the plant centered.',
        ),
      _ => (
          Icons.error_outline,
          'Something Went Wrong',
          'Please try again.',
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        Icon(icon, size: 64, color: Colors.orange.shade300),
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          action,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
          textAlign: TextAlign.center,
        ),
        if (failure is CameraPermissionFailure) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => openAppSettings(),
            icon: const Icon(Icons.settings),
            label: const Text('Open Settings'),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              ref.read(plantIdProvider.notifier).reset();
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Scan Another'),
          ),
        ),
        if (ref.watch(plantIdProvider).plant != null) ...[
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _onSave(context, ref),
              icon: const Icon(Icons.bookmark_outline),
              label: const Text('Save'),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _onSave(BuildContext context, WidgetRef ref) async {
    final state = ref.read(plantIdProvider);
    final plant = state.plant;
    if (plant == null) return;

    final scan = ScanResult(
      imagePath: state.capturedImagePath ?? '',
      plantName: plant.commonName,
      scientificName: plant.scientificName,
      timestamp: DateTime.now().toIso8601String(),
    );

    final repository = ref.read(collectionRepositoryProvider);
    await repository.save(scan);
    ref.invalidate(scanResultsProvider);
    ref.invalidate(scanCountProvider);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved to your collection!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }
}
