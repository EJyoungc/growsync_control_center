import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import 'api_config.dart';

class PlantNetException implements Exception {
  PlantNetException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// PlantNet free plant identification API (my.plantnet.org).
class PlantNetService {
  PlantNetService();

  Future<PlantScanResult> identifyPlant(File imageFile) async {
    final key = await ApiConfig.instance.plantNetApiKey();
    if (key == null || key.isEmpty) {
      throw PlantNetException(
        'PlantNet API key missing. Add it in Menu → API Settings (free at my.plantnet.org).',
      );
    }

    final uri = Uri.parse(
      'https://my-api.plantnet.org/v2/identify/all?api-key=$key&include-related-images=false',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['organs'] = 'leaf'
      ..files.add(
        await http.MultipartFile.fromPath('images', imageFile.path),
      );

    final streamed = await request.send().timeout(const Duration(seconds: 45));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode == 401 || streamed.statusCode == 403) {
      throw PlantNetException('Invalid PlantNet API key.');
    }
    if (streamed.statusCode != 200) {
      throw PlantNetException('PlantNet error ${streamed.statusCode}: $body');
    }

    final map = jsonDecode(body) as Map<String, dynamic>;
    final results = (map['results'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    if (results.isEmpty) {
      return PlantScanResult(
        imagePath: imageFile.path,
        detections: const [
          ScanDetection(
            title: 'NO MATCH',
            detail: 'No confident plant match found',
            iconName: 'bug',
          ),
        ],
      );
    }

    final detections = <ScanDetection>[];
    for (final r in results.take(2)) {
      final score = ((r['score'] as num?)?.toDouble() ?? 0) * 100;
      final species = r['species'] as Map<String, dynamic>? ?? {};
      final scientific =
          species['scientificNameWithoutAuthor'] as String? ?? 'Unknown';
      final common = (species['commonNames'] as List?)?.cast<String>();
      final commonName =
          (common != null && common.isNotEmpty) ? common.first : scientific;
      detections.add(
        ScanDetection(
          title: commonName.toUpperCase(),
          detail: '${score.toStringAsFixed(0)}% · $scientific',
          iconName: detections.isEmpty ? 'bug' : 'bacteria',
        ),
      );
    }

    return PlantScanResult(
      imagePath: imageFile.path,
      detections: detections,
    );
  }
}
