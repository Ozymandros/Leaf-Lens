import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:leaf_lens/features/collection/data/repositories/collection_repository_impl.dart';
import 'package:leaf_lens/features/collection/domain/entities/scan_result.dart';

void main() {
  late CollectionRepositoryImpl repository;

  setUpAll(() {
    Hive.init('test/hive_test_data');
    Hive.registerAdapter(ScanResultAdapter());
  });

  setUp(() async {
    await Hive.deleteBoxFromDisk('scans');
    await Hive.openBox<ScanResult>('scans');
    repository = CollectionRepositoryImpl();
  });

  tearDown(() async {
    await Hive.close();
  });

  tearDownAll(() async {
    await Hive.deleteBoxFromDisk('scans');
  });

  const testScan = ScanResult(
    imagePath: '/photos/dandelion.jpg',
    plantName: 'Dandelion',
    scientificName: 'Taraxacum officinale',
    timestamp: '2025-01-15T10:30:00.000Z',
  );

  const secondScan = ScanResult(
    imagePath: '/photos/daisy.jpg',
    plantName: 'Common Daisy',
    scientificName: 'Bellis perennis',
    timestamp: '2025-06-20T14:00:00.000Z',
  );

  group('CollectionRepositoryImpl', () {
    test('count should be 0 when empty', () async {
      expect(await repository.count, 0);
    });

    test('save should persist a ScanResult', () async {
      await repository.save(testScan);

      expect(await repository.count, 1);
      final all = await repository.getAll();
      expect(all, hasLength(1));
      expect(all.first.plantName, 'Dandelion');
    });

    test('getAll should return scans ordered by most recent first', () async {
      await repository.save(testScan);
      await repository.save(secondScan);

      final results = await repository.getAll();

      expect(results, hasLength(2));
      expect(results.first.plantName, 'Common Daisy');
      expect(results.last.plantName, 'Dandelion');
    });

    test('save should overwrite when same imagePath is used', () async {
      await repository.save(testScan);

      const updated = ScanResult(
        imagePath: '/photos/dandelion.jpg',
        plantName: 'Updated Dandelion',
        scientificName: 'Taraxacum officinale',
        timestamp: '2025-03-01T08:00:00.000Z',
      );
      await repository.save(updated);

      expect(await repository.count, 1);
      final all = await repository.getAll();
      expect(all.first.plantName, 'Updated Dandelion');
    });

    test('delete should remove a scan by imagePath', () async {
      await repository.save(testScan);
      await repository.save(secondScan);

      await repository.delete(testScan.imagePath);

      expect(await repository.count, 1);
      final remaining = await repository.getAll();
      expect(remaining.first.plantName, 'Common Daisy');
    });

    test('delete should be no-op for nonexistent imagePath', () async {
      await repository.save(testScan);

      await repository.delete('/nonexistent/path.jpg');

      expect(await repository.count, 1);
    });
  });
}
