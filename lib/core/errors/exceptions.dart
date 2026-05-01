/// Base class for all application-specific exceptions.
sealed class AppException implements Exception {
  /// A human-readable error message for UI display.
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Thrown when the device has no internet connectivity.
final class ConnectivityException extends AppException {
  const ConnectivityException()
      : super(
          'No internet connection. Please check your network and try again.',
        );
}

/// Thrown when the camera permission is denied by the user.
final class CameraPermissionException extends AppException {
  const CameraPermissionException()
      : super(
          'Camera permission denied. Please grant camera access in Settings.',
        );
}

/// Thrown when the PlantNet API returns no matches for an image.
final class PlantNotFoundException extends AppException {
  const PlantNotFoundException()
      : super(
          'No plant could be identified from this image. Try a clearer photo.',
        );
}

/// Thrown when the PlantNet API call fails for reasons other than 404.
final class PlantNetApiException extends AppException {
  const PlantNetApiException(super.message);
}

/// Thrown when an unexpected error occurs during camera initialization.
final class CameraInitException extends AppException {
  const CameraInitException(super.message);
}
