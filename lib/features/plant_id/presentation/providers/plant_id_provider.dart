import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../data/datasources/plantnet_api_datasource.dart';
import '../../data/datasources/tflite_fallback_datasource.dart';
import '../../data/repositories/plant_repository_impl.dart';
import '../../domain/entities/plant.dart';
import '../../domain/repositories/plant_repository.dart';
import 'package:permission_handler/permission_handler.dart';

/// Provides the list of available cameras on the device.
final availableCamerasProvider = FutureProvider<List<CameraDescription>>(
  (ref) async {
    try {
      return await availableCameras();
    } on CameraException catch (e) {
      throw CameraInitException(e.description ?? 'Failed to access cameras.');
    }
  },
);

/// Provides the [PlantRepository] singleton.
final plantRepositoryProvider = Provider<PlantRepository>((ref) {
  return const PlantRepositoryImpl(
    apiDatasource: PlantNetApiDatasource(),
    fallbackDatasource: TfliteFallbackDatasource(),
  );
});

/// Provides the [CameraController] for the back camera, initialized on demand.
final cameraControllerProvider =
    FutureProvider.family<CameraController, ResolutionPreset>(
  (ref, resolution) async {
    final cameras = await ref.watch(availableCamerasProvider.future);

    if (cameras.isEmpty) {
      throw const CameraInitException('No cameras available on this device.');
    }

    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );

    final controller = CameraController(backCamera, resolution);
    await controller.initialize();
    ref.onDispose(() => controller.dispose());
    return controller;
  },
);

/// Manages the plant identification workflow state.
///
/// Holds the current [Plant] result, loading state, and any error.
/// Exposes methods to trigger identification and reset state.
final class PlantIdState {
  final Plant? plant;
  final bool isLoading;
  final Failure? failure;
  final String? capturedImagePath;

  const PlantIdState({
    this.plant,
    this.isLoading = false,
    this.failure,
    this.capturedImagePath,
  });

  PlantIdState copyWith({
    Plant? plant,
    bool? isLoading,
    Failure? failure,
    String? capturedImagePath,
    bool clearPlant = false,
    bool clearFailure = false,
    bool clearImagePath = false,
  }) {
    return PlantIdState(
      plant: clearPlant ? null : (plant ?? this.plant),
      isLoading: isLoading ?? this.isLoading,
      failure: clearFailure ? null : (failure ?? this.failure),
      capturedImagePath:
          clearImagePath ? null : (capturedImagePath ?? this.capturedImagePath),
    );
  }
}

/// Notifier that drives the plant identification workflow.
final class PlantIdNotifier extends Notifier<PlantIdState> {
  @override
  PlantIdState build() => const PlantIdState();

  /// Captures a photo from the given [controller] and stores the path.
  Future<void> capturePhoto(CameraController controller) async {
    try {
      state = state.copyWith(
        isLoading: true,
        clearFailure: true,
        clearPlant: true,
      );

      final file = await controller.takePicture();
      state = state.copyWith(capturedImagePath: file.path);
    } on CameraException catch (_) {
      state = state.copyWith(
        isLoading: false,
        failure: const CameraPermissionFailure(),
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        failure: const ServerFailure(),
      );
    }
  }

  /// Identifies the plant in the captured image.
  Future<void> identifyImage() async {
    final imagePath = state.capturedImagePath;
    if (imagePath == null) return;

    state = state.copyWith(isLoading: true, clearFailure: true);

    try {
      final permissionStatus = await Permission.camera.status;
      if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
        state = state.copyWith(
          isLoading: false,
          failure: const CameraPermissionFailure(),
        );
        return;
      }

      if (!await File(imagePath).exists()) {
        state = state.copyWith(
          isLoading: false,
          failure: const ServerFailure(),
        );
        return;
      }

      final repository = ref.read(plantRepositoryProvider);
      final plant = await repository.identifyPlant(imagePath);

      state = state.copyWith(
        plant: plant,
        isLoading: false,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        failure: failure,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        failure: const ServerFailure(),
      );
    }
  }

  /// Resets the state for a new scan.
  void reset() {
    state = const PlantIdState();
  }
}

/// Provider for the [PlantIdNotifier].
final plantIdProvider =
    NotifierProvider.autoDispose<PlantIdNotifier, PlantIdState>(
  PlantIdNotifier.new,
);
