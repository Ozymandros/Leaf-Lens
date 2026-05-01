import 'dart:math';

import '../models/plant_model.dart';

/// A placeholder fallback data source that simulates local TFLite inference.
///
/// In a production app, this would be replaced with a real TensorFlow Lite
/// model loaded via `tflite_flutter`. For now, it returns a plausible
/// (but hardcoded) [PlantModel] result to demonstrate the offline fallback
/// architecture.
///
/// This allows the app to function as a demo even without an internet
/// connection or a real ML model.
class TfliteFallbackDatasource {
  /// A pool of common plant results to cycle through, simulating variety.
  static final List<Map<String, dynamic>> _placeholders = [
    {
      'score': 0.78,
      'species': {
        'scientificNameWithoutAuthor': 'Taraxacum officinale',
        'commonNames': ['Dandelion'],
        'family': {'scientificNameWithoutAuthor': 'Asteraceae'},
      },
    },
    {
      'score': 0.82,
      'species': {
        'scientificNameWithoutAuthor': 'Bellis perennis',
        'commonNames': ['Common Daisy'],
        'family': {'scientificNameWithoutAuthor': 'Asteraceae'},
      },
    },
    {
      'score': 0.71,
      'species': {
        'scientificNameWithoutAuthor': 'Trifolium pratense',
        'commonNames': ['Red Clover'],
        'family': {'scientificNameWithoutAuthor': 'Fabaceae'},
      },
    },
    {
      'score': 0.85,
      'species': {
        'scientificNameWithoutAuthor': 'Urtica dioica',
        'commonNames': ['Stinging Nettle'],
        'family': {'scientificNameWithoutAuthor': 'Urticaceae'},
      },
    },
    {
      'score': 0.74,
      'species': {
        'scientificNameWithoutAuthor': 'Plantago major',
        'commonNames': ['Broadleaf Plantain'],
        'family': {'scientificNameWithoutAuthor': 'Plantaginaceae'},
      },
    },
  ];

  static final _random = Random();

  const TfliteFallbackDatasource();

  /// Returns a simulated plant identification result.
  ///
  /// Picks randomly from a pool of common plants to simulate
  /// what a real TFLite model would return.
  Future<PlantModel> identify(String imagePath) async {
    // Simulate processing delay (TFLite inference takes time).
    await Future.delayed(const Duration(milliseconds: 800));

    final index = _random.nextInt(_placeholders.length);
    final raw = Map<String, dynamic>.from(_placeholders[index]);

    return PlantModel.fromJson(raw);
  }
}
