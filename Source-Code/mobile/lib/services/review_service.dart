import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'api_config.dart';
import '../models/station.dart';

class ReviewService {
  Future<StationReview> addReview({
    required String stationId,
    required String author,
    required int rating,
    required String comment,
  }) async {
    final client = HttpClient();
    final uri = Uri.parse('$apiBaseUrl/stations/$stationId/reviews');
    try {
      final request = await client
          .postUrl(uri)
          .timeout(const Duration(seconds: 10));
      request.headers.contentType = ContentType.json;
      request.write(
        jsonEncode({
          'author': author.trim(),
          'rating': rating,
          'comment': comment.trim(),
        }),
      );
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      final body = await utf8.decoder
          .bind(response)
          .join()
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(body);
      if (response.statusCode != HttpStatus.created) {
        throw HttpException(
          decoded is Map<String, dynamic>
              ? decoded['error'] as String? ?? 'Could not submit review.'
              : 'Could not submit review.',
          uri: uri,
        );
      }
      if (decoded is! Map<String, dynamic> ||
          decoded['review'] is! Map<String, dynamic>) {
        throw const FormatException('The review API returned invalid data.');
      }
      return StationReview.fromJson(decoded['review'] as Map<String, dynamic>);
    } on SocketException {
      throw Exception(
        'Could not reach the API. Check that the server is running.',
      );
    } on TimeoutException {
      throw Exception('Review request timed out. Please try again.');
    } finally {
      client.close(force: true);
    }
  }
}
