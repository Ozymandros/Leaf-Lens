import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/collection_repository.dart';

/// Concrete implementation of [CollectionRepository] using Hive.
///
/// Stores [ScanResult] objects in a Hive box named 'scans'.
/// Operations are synchronous since Hive reads are instantaneous
/// on non-web platforms.
final class CollectionRepositoryImpl implements CollectionRepository {
  static const String _boxName = 'scans';

  Box<ScanResult> get _box => Hive.box<ScanResult>(_boxName);

  @override
  Future<void> save(ScanResult scan) async {
    await _box.put(scan.imagePath, scan);
  }

  @override
  Future<List<ScanResult>> getAll() async {
    final scans = _box.values.toList();
    scans.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return scans;
  }

  @override
  Future<void> delete(String imagePath) async {
    await _box.delete(imagePath);
  }

  @override
  Future<int> get count async => _box.length;
}
