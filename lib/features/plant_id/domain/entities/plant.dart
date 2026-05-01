import 'package:equatable/equatable.dart';

/// Core domain entity representing an identified plant.
///
/// This entity is independent of any data layer implementation.
/// It holds the essential information returned by the PlantNet API
/// or the TFLite fallback.
final class Plant extends Equatable {
  /// The commonly used English name of the plant.
  final String commonName;

  /// The binomial scientific name (e.g., "Taraxacum officinale").
  final String scientificName;

  /// The taxonomic family the plant belongs to.
  final String family;

  /// A detailed multi-paragraph description of the plant,
  /// including habitat, uses, and identifying features.
  final String description;

  /// The confidence score (0.0–1.0) of the identification.
  final double confidence;

  /// The local file path to the image used for identification.
  final String? imagePath;

  const Plant({
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.description,
    required this.confidence,
    this.imagePath,
  });

  @override
  List<Object?> get props => [
        commonName,
        scientificName,
        family,
        description,
        confidence,
        imagePath,
      ];
}
