import 'dart:convert';

import 'package:http/http.dart' as http;
import '../../../../core/errors/exceptions.dart';
import '../models/plant_model.dart';

/// Remote data source that communicates with the PlantNet API v2.
///
/// Sends an image for identification and returns a list of possible matches.
/// Requires a valid PlantNet API key (https://my.plantnet.org/).
class PlantNetApiDatasource {
  /// Replace with your PlantNet API key.
  /// Get one at: https://my.plantnet.org/account/apikey
  static const String _apiKey = 'YOUR_PLANTNET_API_KEY';

  static const String _baseUrl = 'https://my-api.plantnet.org/v2';

  /// The project parameter for the "all" identification endpoint.
  static const String _project = 'all';

  const PlantNetApiDatasource();

  /// Sends the image at [imagePath] to PlantNet and returns the top result.
  ///
  /// Throws [PlantNetApiException] on non-200 responses.
  /// Throws [PlantNotFoundException] when no results are returned.
  Future<PlantModel> identify(String imagePath) async {
    final uri = Uri.parse('$_baseUrl/identify/$_project?api-key=$_apiKey');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('images', imagePath));
    request.fields['organs'] = 'leaf';

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final results = decoded['results'] as List<dynamic>?;

      if (results == null || results.isEmpty) {
        throw const PlantNotFoundException();
      }

      return PlantModel.fromJson(results.first as Map<String, dynamic>);
    } else if (response.statusCode == 404) {
      throw const PlantNotFoundException();
    } else {
      throw PlantNetApiException(
        'PlantNet API error: ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }
}
