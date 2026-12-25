import 'dart:convert';
import 'dart:io';

class LearnerApi {
  LearnerApi({required this.baseUrl, required this.learnerId});

  final String baseUrl;
  final String learnerId;

  Future<Map<String, dynamic>> enroll(String courseId) async {
    return _request('POST', '/api/v1/courses/$courseId/enroll', headers: {
      'Idempotency-Key': 'mobile-$learnerId-$courseId',
    });
  }

  Future<List<Map<String, dynamic>>> enrollments() async {
    final response = await _request('GET', '/api/v1/me/enrollments');
    return (response['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<void> updateProgress({
    required String enrollmentId,
    required String lessonId,
    required String clientEventId,
    required int clientVersion,
    required int positionSeconds,
    required double percentComplete,
    required bool isComplete,
  }) async {
    await _request(
      'PUT',
      '/api/v1/me/enrollments/$enrollmentId/lessons/$lessonId/progress',
      body: {
        'client_event_id': clientEventId,
        'client_version': clientVersion,
        'position_seconds': positionSeconds,
        'percent_complete': percentComplete,
        'is_complete': isComplete,
      },
    );
  }

  Future<List<Map<String, dynamic>>> goals() async {
    final response = await _request('GET', '/api/v1/me/goals');
    return (response['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> addGoal({
    required String type,
    required String title,
    String description = '',
  }) async =>
      _request(
        'POST',
        '/api/v1/me/goals',
        body: {
          'goal_type': type,
          'title': title,
          'description': description,
        },
      );

  Future<void> bookmark(String courseId) async =>
      _request('POST', '/api/v1/courses/$courseId/bookmark');

  Future<void> removeBookmark(String courseId) async =>
      _request('DELETE', '/api/v1/courses/$courseId/bookmark');

  Future<List<String>> bookmarks() async {
    final response = await _request('GET', '/api/v1/me/bookmarks');
    return (response['items'] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList();
  }

  Future<Map<String, dynamic>> addReview({
    required String courseId,
    required int rating,
    String reviewText = '',
  }) async =>
      _request(
        'POST',
        '/api/v1/courses/$courseId/reviews',
        body: {'rating': rating, 'review_text': reviewText},
      );

  Future<List<Map<String, dynamic>>> certificates() async {
    final response = await _request('GET', '/api/v1/me/certificates');
    return (response['items'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> issueCertificate(String courseId) async =>
      _request('POST', '/api/v1/courses/$courseId/certificate');

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String> headers = const {},
    Map<String, dynamic>? body,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(method, Uri.parse('$baseUrl$path'));
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set(HttpHeaders.contentTypeHeader, 'application/json')
        ..set('X-Learner-Id', learnerId);
      headers.forEach(request.headers.set);
      if (body != null) request.write(jsonEncode(body));
      final response = await request.close().timeout(const Duration(seconds: 12));
      final payload = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Learner API request failed (${response.statusCode}): $payload');
      }
      if (payload.isEmpty) return <String, dynamic>{};
      final decoded = jsonDecode(payload);
      return decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'items': decoded};
    } finally {
      client.close();
    }
  }
}
