import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/station.dart';
import 'api_config.dart';
import 'auth_session.dart';

class FavoritesService {
  Future<bool> isFavorite(String stationId) async {
    final token = await AuthSession.readToken();
    if (token == null) return false;
    final client = HttpClient();
    final uri = Uri.parse('$apiBaseUrl/favorites/$stationId');
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await utf8.decoder.bind(response).join();
      final decoded = jsonDecode(body);
      if (response.statusCode != HttpStatus.ok ||
          decoded is! Map<String, dynamic> ||
          decoded['favorite'] is! bool) {
        throw HttpException('Could not check favorite status.', uri: uri);
      }
      return decoded['favorite'] as bool;
    } on SocketException {
      throw Exception(
        'Could not reach the API. Check that the server is running.',
      );
    } on TimeoutException {
      throw Exception('Favorite request timed out. Please try again.');
    } finally {
      client.close(force: true);
    }
  }

  Future<List<Station>> fetchFavorites() async {
    final token = await AuthSession.readToken();
    if (token == null) throw Exception('Sign in to view your favorites.');
    final client = HttpClient();
    final uri = Uri.parse('$apiBaseUrl/favorites');
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await utf8.decoder.bind(response).join();
      final decoded = jsonDecode(body);
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          decoded is Map<String, dynamic>
              ? decoded['error'] as String? ?? 'Could not load favorites.'
              : 'Could not load favorites.',
          uri: uri,
        );
      }
      if (decoded is! List<dynamic>) {
        throw const FormatException('The favorites API returned invalid data.');
      }
      return decoded
          .map(
            (item) => Station.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on SocketException {
      throw Exception(
        'Could not reach the API. Check that the server is running.',
      );
    } on TimeoutException {
      throw Exception('Loading favorites timed out. Please try again.');
    } finally {
      client.close(force: true);
    }
  }

  Future<void> setFavorite(String stationId, {required bool favorite}) async {
    final token = await AuthSession.readToken();
    if (token == null) throw Exception('Sign in to save favorite stations.');
    final client = HttpClient();
    final uri = Uri.parse('$apiBaseUrl/favorites/$stationId');
    try {
      final request = favorite
          ? await client.postUrl(uri)
          : await client.deleteUrl(uri);
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode != HttpStatus.noContent) {
        final decoded = jsonDecode(body);
        throw HttpException(
          decoded is Map<String, dynamic>
              ? decoded['error'] as String? ?? 'Could not update favorite.'
              : 'Could not update favorite.',
          uri: uri,
        );
      }
    } on SocketException {
      throw Exception(
        'Could not reach the API. Check that the server is running.',
      );
    } on TimeoutException {
      throw Exception('Updating favorite timed out. Please try again.');
    } finally {
      client.close(force: true);
    }
  }
}
