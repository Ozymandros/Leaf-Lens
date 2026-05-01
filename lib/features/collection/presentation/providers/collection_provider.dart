import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/scan_result.dart';
import '../../domain/repositories/collection_repository.dart';
import '../../data/repositories/collection_repository_impl.dart';

/// Provides the [CollectionRepository] singleton.
final collectionRepositoryProvider = Provider<CollectionRepository>((ref) {
  return CollectionRepositoryImpl();
});

/// Provides the list of all saved [ScanResult]s, reactively updated.
final scanResultsProvider = FutureProvider<List<ScanResult>>((ref) async {
  final repository = ref.watch(collectionRepositoryProvider);
  return repository.getAll();
});

/// Provides the count of saved scans.
final scanCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(collectionRepositoryProvider);
  return repository.count;
});
