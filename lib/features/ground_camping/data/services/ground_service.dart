import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_config.dart';

class GroundService {
  final http.Client _client;

  GroundService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil data mentah zona ground camping dari endpoint GET /api/grounds
  Future<List<Map<String, dynamic>>> fetchRawGrounds() async {
    try {
      final uri = Uri.parse(ApiConfig.groundsEndpoint);
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal memuat data ground camping (HTTP ${response.statusCode}).',
        );
      }

      final jsonResponse = json.decode(response.body);
      final dynamic rawData =
          jsonResponse is Map ? jsonResponse['data'] : jsonResponse;

      List<dynamic> groundsList = [];
      if (rawData is Map && rawData['grounds'] is List) {
        groundsList = rawData['grounds'] as List<dynamic>;
      } else if (rawData is List) {
        groundsList = rawData;
      }

      return groundsList
          .whereType<Map>()
          .map((item) => item.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    } on TimeoutException {
      throw Exception('Koneksi ke server habis waktu saat memuat zona ground.');
    } on SocketException {
      throw Exception('Tidak ada koneksi internet untuk memuat zona ground.');
    } on http.ClientException {
      throw Exception('Gagal menghubungi server Bedengan Xplore.');
    }
  }
}
