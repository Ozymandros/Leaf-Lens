import 'package:flutter_test/flutter_test.dart';
import 'package:leaf_lens/core/errors/exceptions.dart';
import 'package:leaf_lens/core/errors/failures.dart';
import 'package:leaf_lens/features/plant_id/data/datasources/plantnet_api_datasource.dart';
import 'package:leaf_lens/features/plant_id/data/datasources/tflite_fallback_datasource.dart';
import 'package:leaf_lens/features/plant_id/data/models/plant_model.dart';
import 'package:leaf_lens/features/plant_id/data/repositories/plant_repository_impl.dart';

/// Configurable fake for testing the API path.
class _StubApiDatasource implements PlantNetApiDatasource {
  final PlantModel Function(String)? onIdentify;
  final Exception Function(String)? throwOnIdentify;

  const _StubApiDatasource({this.onIdentify, this.throwOnIdentify});

  @override
  Future<PlantModel> identify(String imagePath) async {
    if (throwOnIdentify != null) throw throwOnIdentify!(imagePath);
    if (onIdentify != null) return onIdentify!(imagePath);
    return const PlantModel(commonName: '', scientificName: '', family: '', confidence: 0.0);
  }
}

/// Configurable fake for testing the fallback path.
class _StubFallbackDatasource implements TfliteFallbackDatasource {
  final PlantModel Function(String)? onIdentify;

  const _StubFallbackDatasource({this.onIdentify});

  @override
  Future<PlantModel> identify(String imagePath) async {
    if (onIdentify != null) return onIdentify!(imagePath);
    return const PlantModel(commonName: '', scientificName: '', family: '', confidence: 0.0);
  }
}

Future<bool> _online() async => true;
Future<bool> _offline() async => false;

void main() {
  const testImagePath = '/test/path/plant.jpg';

  group('PlantRepositoryImpl', () {
    group('identifyPlant', () {
      test('should return a Plant when the API call is successful', () async {
        const testModel = PlantModel(
          commonName: 'Dandelion',
          scientificName: 'Taraxacum officinale',
          family: 'Asteraceae',
          confidence: 0.85,
        );
        final repo = PlantRepositoryImpl(
          apiDatasource: _StubApiDatasource(onIdentify: (_) => testModel),
          fallbackDatasource: const _StubFallbackDatasource(),
          isConnected: _online,
        );

        final result = await repo.identifyPlant(testImagePath);

        expect(result.commonName, 'Dandelion');
        expect(result.scientificName, 'Taraxacum officinale');
        expect(result.family, 'Asteraceae');
        expect(result.confidence, 0.85);
        expect(result.imagePath, testImagePath);
      });

      test('should throw PlantNotFoundFailure when the API returns no results', () async {
        final repo = PlantRepositoryImpl(
          apiDatasource: _StubApiDatasource(
            throwOnIdentify: (_) => const PlantNotFoundException(),
          ),
          fallbackDatasource: const _StubFallbackDatasource(),
          isConnected: _online,
        );

        expect(
          () => repo.identifyPlant(testImagePath),
          throwsA(isA<PlantNotFoundFailure>()),
        );
      });

      test('should throw ServerFailure when the API returns an error', () async {
        final repo = PlantRepositoryImpl(
          apiDatasource: _StubApiDatasource(
            throwOnIdentify: (_) => const PlantNetApiException('Server error'),
          ),
          fallbackDatasource: const _StubFallbackDatasource(),
          isConnected: _online,
        );

        expect(
          () => repo.identifyPlant(testImagePath),
          throwsA(isA<ServerFailure>()),
        );
      });

      test('should return a Plant from fallback when offline', () async {
        const fallbackModel = PlantModel(
          commonName: 'Common Daisy',
          scientificName: 'Bellis perennis',
          family: 'Asteraceae',
          confidence: 0.82,
        );
        final repo = PlantRepositoryImpl(
          apiDatasource: const _StubApiDatasource(),
          fallbackDatasource: _StubFallbackDatasource(onIdentify: (_) => fallbackModel),
          isConnected: _offline,
        );

        final result = await repo.identifyPlant(testImagePath);

        expect(result.commonName, 'Common Daisy');
      });

      test('should map the PlantModel confidence score correctly', () async {
        const testModel = PlantModel(
          commonName: 'Test Plant',
          scientificName: 'Testus plantus',
          family: 'Testaceae',
          confidence: 0.42,
        );
        final repo = PlantRepositoryImpl(
          apiDatasource: _StubApiDatasource(onIdentify: (_) => testModel),
          fallbackDatasource: const _StubFallbackDatasource(),
          isConnected: _online,
        );

        final result = await repo.identifyPlant(testImagePath);

        expect(result.confidence, 0.42);
      });

      test('should include the image path in the returned Plant', () async {
        const testModel = PlantModel(
          commonName: 'Test',
          scientificName: 'Testus',
          family: 'Testaceae',
          confidence: 1.0,
        );
        final repo = PlantRepositoryImpl(
          apiDatasource: _StubApiDatasource(onIdentify: (_) => testModel),
          fallbackDatasource: const _StubFallbackDatasource(),
          isConnected: _online,
        );

        final result = await repo.identifyPlant(testImagePath);

        expect(result.imagePath, testImagePath);
      });
    });
  });
}
