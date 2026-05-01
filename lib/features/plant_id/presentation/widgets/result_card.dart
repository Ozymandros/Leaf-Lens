import 'package:flutter/material.dart';
import '../../domain/entities/plant.dart';

/// A card widget that displays a plant's identification details.
///
/// Shows the common name, scientific name, family, confidence score,
/// and a descriptive text block. Used inside [ResultSheet] and
/// potentially in the collection view.
final class ResultCard extends StatelessWidget {
  /// The plant entity to display.
  final Plant plant;

  const ResultCard({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confidencePercent = (plant.confidence * 100).toStringAsFixed(1);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plant.commonName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        key: const Key('result_card_common_name'),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plant.scientificName,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        key: const Key('result_card_scientific_name'),
                      ),
                    ],
                  ),
                ),
                _buildConfidenceBadge(confidencePercent, theme),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.eco,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Family: ${plant.family}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  key: const Key('result_card_family'),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              plant.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                height: 1.6,
                color: theme.colorScheme.onSurface,
              ),
              key: const Key('result_card_description'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceBadge(String percent, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$percent%',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
