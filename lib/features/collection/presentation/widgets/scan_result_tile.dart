import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/scan_result.dart';

/// A list tile widget for displaying a saved [ScanResult].
///
/// Shows the plant name, scientific name, date, and location (if available).
/// Includes a delete action via a trailing icon button.
final class ScanResultTile extends StatelessWidget {
  /// The scan result to display.
  final ScanResult scan;

  /// Called when the user requests deletion of this scan.
  final VoidCallback? onDelete;

  const ScanResultTile({
    super.key,
    required this.scan,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formattedDate = _formatDate(scan.timestamp);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            _buildImage(),
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 56,
              height: 56,
              color: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.eco,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
        title: Text(
          scan.plantName,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              scan.scientificName,
              style: theme.textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  formattedDate,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                if (scan.latitude != null && scan.longitude != null) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.location_on, size: 12, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    '${scan.latitude!.toStringAsFixed(2)}, '
                    '${scan.longitude!.toStringAsFixed(2)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: onDelete != null
            ? IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: onDelete,
                tooltip: 'Delete scan',
              )
            : null,
      ),
    );
  }

  File _buildImage() {
    // ignore: avoid_dynamic_calls
    return File(scan.imagePath);
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return DateFormat.yMMMd().format(date);
    } catch (_) {
      return isoDate;
    }
  }
}
