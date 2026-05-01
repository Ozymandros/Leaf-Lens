import '../../domain/entities/plant.dart';

/// Data-layer model for deserializing the PlantNet API v2 response.
///
/// Transforms raw JSON into a [Plant] domain entity.
/// The PlantNet API returns results in a nested structure:
/// ```json
/// {
///   "results": [
///     {
///       "score": 0.85,
///       "species": {
///         "scientificNameWithoutAuthor": "...",
///         "commonNames": ["Dandelion"],
///         "family": { "scientificNameWithoutAuthor": "Asteraceae" }
///       }
///     }
///   ]
/// }
/// ```
final class PlantModel {
  final String commonName;
  final String scientificName;
  final String family;
  final double confidence;

  const PlantModel({
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.confidence,
  });

  /// Creates a [PlantModel] from a raw JSON map from the PlantNet API.
  factory PlantModel.fromJson(Map<String, dynamic> json) {
    final species = json['species'] as Map<String, dynamic>;
    final commonNames = species['commonNames'] as List<dynamic>?;
    final familyData = species['family'] as Map<String, dynamic>?;

    return PlantModel(
      commonName: (commonNames != null && commonNames.isNotEmpty)
          ? commonNames.first as String
          : 'Unknown',
      scientificName:
          species['scientificNameWithoutAuthor'] as String? ?? 'Unknown',
      family: familyData?['scientificNameWithoutAuthor'] as String? ??
          'Unknown',
      confidence: (json['score'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Converts this model to a domain [Plant] entity.
  Plant toEntity({String? imagePath}) => Plant(
        commonName: commonName,
        scientificName: scientificName,
        family: family,
        description: PlantModel._generateDescription(
          commonName: commonName,
          scientificName: scientificName,
          family: family,
        ),
        confidence: confidence,
        imagePath: imagePath,
      );

  /// Generates a multi-paragraph plant description.
  ///
  /// In a production app, this data would come from the API or a local
  /// encyclopedia. This placeholder generates a template description
  /// using the available metadata.
  static String _generateDescription({
    required String commonName,
    required String scientificName,
    required String family,
  }) {
    return 'Known scientifically as $scientificName, '
        '$commonName is a member of the $family family. '
        'This family includes a diverse range of species found across '
        'various habitats worldwide.\n\n'
        '$commonName is commonly found in temperate and subtropical regions. '
        'It thrives in well-drained soil and can often be seen in meadows, '
        'gardens, and along roadsides. The plant has adapted to a wide range '
        'of environmental conditions, making it resilient and widespread.\n\n'
        'This species plays an important ecological role by providing nectar '
        'for pollinators and serving as a food source for various herbivores. '
        'In traditional medicine and culinary applications, parts of the plant '
        'have been used for their purported health benefits. Always consult '
        'a qualified expert before using any wild plant for consumption or '
        'medicinal purposes.';
  }
}
