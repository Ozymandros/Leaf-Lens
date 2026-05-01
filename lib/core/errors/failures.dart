import 'package:equatable/equatable.dart';

/// Represents a failure that can be displayed to the user.
///
/// Failures are UI-friendly wrappers around [AppException] instances.
/// Each failure type maps to a specific error message and optional action.
sealed class Failure extends Equatable {
  /// Human-readable message suitable for a SnackBar or dialog.
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Failure indicating the device is offline.
final class NoInternetFailure extends Failure {
  const NoInternetFailure()
      : super(
          'No internet connection. Please check your network and try again.',
        );
}

/// Failure indicating camera permission was denied.
final class CameraPermissionFailure extends Failure {
  const CameraPermissionFailure()
      : super('Camera access is required. Please enable it in Settings.');
}

/// Failure indicating the plant could not be identified.
final class PlantNotFoundFailure extends Failure {
  const PlantNotFoundFailure()
      : super('Could not identify this plant. Try a clearer, closer photo.');
}

/// Failure indicating the PlantNet API returned an error.
final class ServerFailure extends Failure {
  const ServerFailure() : super('Something went wrong. Please try again.');
}

/// Failure indicating no camera is available on this device.
final class NoCameraFailure extends Failure {
  const NoCameraFailure() : super('No camera found on this device.');
}
