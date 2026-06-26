import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

/// Thrown by [CourseApiService] when an HTTP request fails.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : message;
}

/// Pure HTTP layer for the JSONPlaceholder fake REST API.
///
/// **Strict responsibility**: this class makes network requests and returns
/// typed results. It does NOT cache, merge, retry, or know about local
/// storage. All that orchestration lives in [CourseRepository].
///
/// API: https://jsonplaceholder.typicode.com
/// Docs: https://jsonplaceholder.typicode.com/guide
class CourseApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _resource = '/posts';

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  final http.Client _client;
  CourseApiService({http.Client? client}) : _client = client ?? http.Client();

  /// GET /posts
  Future<List<Course>> fetchCourses({int? limit}) async {
    final uri = Uri.parse('$_baseUrl$_resource');
    try {
      final response = await _client.get(uri).timeout(_timeout);
      _ensureOk(response);
      final decoded = jsonDecode(response.body) as List<dynamic>;
      final all = decoded
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
      return limit != null && limit < all.length
          ? all.take(limit).toList()
          : all;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch courses: $e');
    }
  }

  /// GET /posts/{id}
  Future<Course> fetchCourse(int id) async {
    final uri = Uri.parse('$_baseUrl$_resource/$id');
    try {
      final response = await _client.get(uri).timeout(_timeout);
      _ensureOk(response);
      return Course.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch course $id: $e');
    }
  }

  /// POST /posts — note JSONPlaceholder fakes the create and always returns id=101.
  Future<Course> createCourse({
    required String title,
    required String description,
    int userId = 1,
  }) async {
    final uri = Uri.parse('$_baseUrl$_resource');
    try {
      final response = await _client
          .post(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode({
              'title': title,
              'body': description,
              'userId': userId,
            }),
          )
          .timeout(_timeout);
      _ensureOk(response);
      return Course.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to create course: $e');
    }
  }

  /// PUT /posts/{id}
  Future<Course> updateCourse(Course course) async {
    final uri = Uri.parse('$_baseUrl$_resource/${course.id}');
    try {
      final response = await _client
          .put(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode(course.toJson()),
          )
          .timeout(_timeout);
      _ensureOk(response);
      return Course.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to update course ${course.id}: $e');
    }
  }

  /// DELETE /posts/{id}
  Future<void> deleteCourse(int id) async {
    final uri = Uri.parse('$_baseUrl$_resource/$id');
    try {
      final response = await _client.delete(uri).timeout(_timeout);
      _ensureOk(response);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to delete course $id: $e');
    }
  }

  static const Duration _timeout = Duration(seconds: 15);

  void _ensureOk(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }
  }

  void dispose() => _client.close();
}
