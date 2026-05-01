import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/connectivity_utils.dart';
import '../datasources/plantnet_api_datasource.dart';
import '../datasources/tflite_fallback_datasource.dart';
import '../../domain/entities/plant.dart';
import '../../domain/repositories/plant_repository.dart';

/// Concrete implementation of [PlantRepository].
///
/// Orchestrates the identification flow:
/// 1. Checks internet connectivity.
/// 2. Routes to PlantNet API if online.
/// 3. Falls back to local TFLite model if offline.
/// 4. Maps all exceptions to user-friendly [Failure] subtypes.
final class PlantRepositoryImpl implements PlantRepository {
  final PlantNetApiDatasource _apiDatasource;
  final TfliteFallbackDatasource _fallbackDatasource;
  final Future<bool> Function() _isConnected;

  const PlantRepositoryImpl({
    required PlantNetApiDatasource apiDatasource,
    required TfliteFallbackDatasource fallbackDatasource,
    Future<bool> Function()? isConnected,
  })  : _apiDatasource = apiDatasource,
        _fallbackDatasource = fallbackDatasource,
        _isConnected = isConnected ?? _defaultIsConnected;

  static Future<bool> _defaultIsConnected() async {
    return ConnectivityUtils.isConnected;
  }

  @override
  Future<Plant> identifyPlant(String imagePath) async {
    try {
      final isOnline = await _isConnected();

      if (isOnline) {
        final model = await _apiDatasource.identify(imagePath);
        return model.toEntity(imagePath: imagePath);
      } else {
        final model = await _fallbackDatasource.identify(imagePath);
        return model.toEntity(imagePath: imagePath);
      }
    } on ConnectivityException {
      final model = await _fallbackDatasource.identify(imagePath);
      return model.toEntity(imagePath: imagePath);
    } on PlantNotFoundException {
      throw const PlantNotFoundFailure();
    } on PlantNetApiException catch (_) {
      throw const ServerFailure();
    } catch (_) {
      throw const ServerFailure();
    }
  }
}
