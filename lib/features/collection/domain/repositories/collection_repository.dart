import '../entities/scan_result.dart';

/// Abstract repository contract for the scan collection feature.
///
/// Provides operations to persist, retrieve, and delete plant
/// scans stored locally via Hive.
abstract interface class CollectionRepository {
  /// Saves a [ScanResult] to local storage.
  Future<void> save(ScanResult scan);

  /// Returns all saved scans, ordered by most recent first.
  Future<List<ScanResult>> getAll();

  /// Deletes a scan by its [imagePath].
  Future<void> delete(String imagePath);

  /// Returns the total number of saved scans.
  Future<int> get count;
}
