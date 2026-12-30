import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/station.dart';

class StationService {
  StationService({HttpClient? client, String? baseUrl})
    : _client = client ?? HttpClient(),
      _baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_BASE_URL',
            defaultValue: 'http://10.0.2.2:4000/api',
          );

  final HttpClient _client;
  final String _baseUrl;

  Future<List<Station>> fetchStations() async {
    try {
      final request = await _client
          .getUrl(Uri.parse('$_baseUrl/stations'))
          .timeout(const Duration(seconds: 10));
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Station request failed (${response.statusCode}): $body',
        );
      }

      final decoded = jsonDecode(body);
      if (decoded is! List<dynamic>) {
        throw const FormatException(
          'The station API returned an invalid response.',
        );
      }
      return decoded
          .map(
            (station) =>
                Station.fromJson(Map<String, dynamic>.from(station as Map)),
          )
          .toList();
    } on SocketException catch (error) {
      throw Exception('Could not reach the station API: ${error.message}');
    } on TimeoutException {
      throw Exception('The station API request timed out. Please try again.');
    } finally {
      _client.close(force: true);
    }
  }
}
