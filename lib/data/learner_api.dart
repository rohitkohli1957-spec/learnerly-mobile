import 'dart:convert';
import 'dart:io';

import 'auth_store.dart';

class LearnerApi {
  LearnerApi({required this.baseUrl, AuthStore? authStore})
    : _authStore = authStore ?? const AuthStore();

  final String baseUrl;
  final AuthStore _authStore;

  Future<void> login({required String email, required String password}) async {
    final response = await _request(
      'POST',
      '/api/v1/auth/login',
      authenticated: false,
      body: {'email': email, 'password': password},
    );
    await _authStore.saveTokens(
      accessToken: response['access_token'] as String,
      refreshToken: response['refresh_token'] as String,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _request(
      'POST',
      '/api/v1/auth/register',
      authenticated: false,
      body: {'display_name': name, 'email': email, 'password': password},
    );
    await _authStore.saveTokens(
      accessToken: response['access_token'] as String,
      refreshToken: response['refresh_token'] as String,
    );
  }

  Future<void> logout() => _authStore.clear();

  Future<Map<String, dynamic>> currentUser() =>
      _request('GET', '/api/v1/auth/me');

  Future<Map<String, dynamic>> enroll(String courseId) async {
    return _request(
      'POST',
      '/api/v1/courses/$courseId/enroll',
      headers: {'Idempotency-Key': 'mobile-$courseId'},
    );
  }

  Future<List<Map<String, dynamic>>> enrollments() async {
    final response = await _request('GET', '/api/v1/me/enrollments');
    final items = response['items'];
    if (items is List<dynamic>) return items.cast<Map<String, dynamic>>();
    return response.isEmpty ? const [] : [response];
  }

  Future<List<String>> recommendations() async {
    final response = await _request('GET', '/api/v1/me/recommendations');
    return (response['items'] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList();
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
  }) async => _request(
    'POST',
    '/api/v1/me/goals',
    body: {'goal_type': type, 'title': title, 'description': description},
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
  }) async => _request(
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
    bool authenticated = true,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.openUrl(method, Uri.parse('$baseUrl$path'));
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set(HttpHeaders.contentTypeHeader, 'application/json');
      if (authenticated) {
        final token = await _authStore.accessToken();
        if (token != null) {
          request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
        }
      }
      headers.forEach(request.headers.set);
      if (body != null) request.write(jsonEncode(body));
      final response = await request.close().timeout(
        const Duration(seconds: 12),
      );
      final payload = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'Learner API request failed (${response.statusCode}): $payload',
        );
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
