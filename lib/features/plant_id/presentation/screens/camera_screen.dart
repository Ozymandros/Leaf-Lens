import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/plant_id_provider.dart';
import '../widgets/camera_shutter.dart';
import '../widgets/result_sheet.dart';

/// Full-screen camera overlay for capturing plant photos.
///
/// Displays a live camera preview with a circular shutter button
/// and a minimal UI overlay. Handles permission errors, camera
/// initialization failures, and the identification workflow.
final class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    final cameraAsync = ref.read(
      cameraControllerProvider(ResolutionPreset.medium),
    );
    final controller = cameraAsync.value;

    if (controller == null || !controller.value.isInitialized) return;

    if (appState == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (appState == AppLifecycleState.resumed) {
      ref.invalidate(cameraControllerProvider(ResolutionPreset.medium));
    }
  }

  Future<void> _onCapture() async {
    final controllerAsync = ref.read(
      cameraControllerProvider(ResolutionPreset.medium),
    );

    if (!controllerAsync.hasValue) return;

    final notifier = ref.read(plantIdProvider.notifier);
    await notifier.capturePhoto(controllerAsync.value!);
    await notifier.identifyImage();
  }

  @override
  Widget build(BuildContext context) {
    final cameraAsync = ref.watch(
      cameraControllerProvider(ResolutionPreset.medium),
    );

    ref.listen(plantIdProvider, (prev, next) {
      if (next.plant != null && prev?.plant == null) {
        _showResultSheet(context);
      }
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: switch (cameraAsync) {
        AsyncData(:final value) => _buildCameraPreview(value),
        AsyncError(:final error) => _buildError(error.toString()),
        _ => _buildLoading(),
      },
    );
  }

  Widget _buildCameraPreview(CameraController controller) {
    if (!controller.value.isInitialized) {
      return _buildLoading();
    }

    final size = MediaQuery.of(context).size;
    final aspectRatio = controller.value.aspectRatio;
    final previewHeight = size.width * aspectRatio;

    return Stack(
      fit: StackFit.expand,
      children: [
        SizedBox(
          width: size.width,
          height: previewHeight.clamp(0, size.height),
          child: CameraPreview(controller),
        ),
        _buildOverlay(),
        _buildTopBar(),
        _buildShutterButton(),
        if (ref.watch(plantIdProvider).isLoading) _buildProcessingIndicator(),
      ],
    );
  }

  Widget _buildOverlay() {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.3),
              Colors.transparent,
              Colors.transparent,
              Colors.black.withValues(alpha: 0.4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white, size: 28),
            onPressed: () {
              ref.read(plantIdProvider.notifier).reset();
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Point at a plant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildShutterButton() {
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 40,
      left: 0,
      right: 0,
      child: Center(
        child: CameraShutter(
          onPressed: _onCapture,
          isEnabled: !ref.watch(plantIdProvider).isLoading,
        ),
      ),
    );
  }

  Widget _buildProcessingIndicator() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Identifying plant...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            'Initializing camera...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white70, size: 64),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(
                  cameraControllerProvider(ResolutionPreset.medium),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _showResultSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ResultSheet(),
    );
  }
}