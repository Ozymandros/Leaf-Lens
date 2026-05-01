import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'scan_result.g.dart';

/// A saved plant scan stored in the local Hive database.
///
/// Records the image path, plant name, timestamp, and optional
/// geographic coordinates for each identification made.
@HiveType(typeId: 0)
final class ScanResult extends Equatable {
  /// The file path to the captured plant image.
  @HiveField(0)
  final String imagePath;

  /// The common name of the identified plant.
  @HiveField(1)
  final String plantName;

  /// The scientific name of the identified plant.
  @HiveField(2)
  final String scientificName;

  /// The timestamp when the scan was taken (ISO 8601).
  @HiveField(3)
  final String timestamp;

  /// Optional latitude of the scan location.
  @HiveField(4)
  final double? latitude;

  /// Optional longitude of the scan location.
  @HiveField(5)
  final double? longitude;

  const ScanResult({
    required this.imagePath,
    required this.plantName,
    required this.scientificName,
    required this.timestamp,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [
        imagePath,
        plantName,
        scientificName,
        timestamp,
        latitude,
        longitude,
      ];
}
