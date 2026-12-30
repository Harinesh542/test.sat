import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api_config.dart';
import 'auth_session.dart';

class AuthService {
  AuthService({HttpClient? client, String? baseUrl})
    : _client = client ?? HttpClient(),
      _baseUrl = baseUrl ?? apiBaseUrl;

  final HttpClient _client;
  final String _baseUrl;

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/auth/register');
    try {
      final result = await _post(uri, {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
      });
      await _saveToken(result);
    } finally {
      _client.close(force: true);
    }
  }

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl/auth/login');
    try {
      final result = await _post(uri, {
        'identifier': identifier.trim(),
        'password': password,
      });
      await _saveToken(result);
    } finally {
      _client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _post(
    Uri uri,
    Map<String, String> requestBody,
  ) async {
    try {
      final request = await _client
          .postUrl(uri)
          .timeout(const Duration(seconds: 10));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(requestBody));

      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final responseBody = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 10));
      final result = jsonDecode(responseBody);

      final success =
          response.statusCode == HttpStatus.created ||
          response.statusCode == HttpStatus.ok;
      if (!success) {
        final message = result is Map<String, dynamic>
            ? result['error'] as String? ?? 'Authentication failed.'
            : 'Authentication failed.';
        throw HttpException(message, uri: uri);
      }
      if (result is! Map<String, dynamic>) {
        throw const FormatException(
          'The authentication API returned invalid data.',
        );
      }
      return result;
    } on SocketException {
      throw Exception(
        'Could not reach the API. Check that the server is running.',
      );
    } on TimeoutException {
      throw Exception('Authentication request timed out. Please try again.');
    }
  }

  Future<void> _saveToken(Map<String, dynamic> result) async {
    final token = result['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException(
        'The authentication API did not return a token.',
      );
    }
    await AuthSession.saveToken(token);
  }
}
