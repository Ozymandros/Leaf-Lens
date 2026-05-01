import '../../../../core/errors/failures.dart';
import '../entities/plant.dart';

/// Abstract repository contract for plant identification.
///
/// Defines the operations that any plant identification data source
/// must implement, regardless of whether it uses a remote API,
/// local ML model, or mock data.
abstract interface class PlantRepository {
  /// Identifies a plant from the image at [imagePath].
  ///
  /// Returns a [Plant] on success.
  /// Throws a [Failure] subclass on error.
  ///
  /// The implementation should:
  /// 1. Check internet connectivity.
  /// 2. Call the PlantNet API if online.
  /// 3. Fall back to a local TFLite model if offline.
  Future<Plant> identifyPlant(String imagePath);
}
