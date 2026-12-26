import 'dart:convert';
import 'dart:io';

import '../models/course.dart';
import 'progress_store.dart';

class CourseRepository {
  CourseRepository({required ProgressStore store, required String baseUrl})
    : _store = store,
      _baseUrl = baseUrl;

  final ProgressStore _store;
  final String _baseUrl;

  Future<List<Course>> loadCourses({String? sort}) async {
    try {
      final client = HttpClient();
      try {
        final request = await client.getUrl(
          Uri.parse(
            '$_baseUrl/api/v1/courses${sort == null ? '' : '?sort=$sort'}',
          ),
        );
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        final response = await request.close().timeout(
          const Duration(seconds: 12),
        );
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw HttpException('Course request failed (${response.statusCode})');
        }
        final payload = jsonDecode(
          await response.transform(utf8.decoder).join(),
        );
        final courses =
            (payload as List<dynamic>)
                .map((item) => Course.fromJson(item as Map<String, dynamic>))
                .toList();
        await _store.cacheCourses(courses);
        return courses;
      } finally {
        client.close();
      }
    } catch (_) {
      return _store.cachedCourses();
    }
  }
}
