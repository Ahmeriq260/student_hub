import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

/// Thrown by [CourseService] when a request fails.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() =>
      statusCode != null ? 'ApiException($statusCode): $message' : message;
}

/// Service layer for course CRUD against the JSONPlaceholder fake REST API.
///
/// API: https://jsonplaceholder.typicode.com
/// Docs: https://jsonplaceholder.typicode.com/guide
///
/// We use the `/posts` resource and treat each post as a Course:
/// - `title`  → course title
/// - `body`   → course description
/// - `userId` → instructor id
///
/// All HTTP work lives here — controllers and UI never import `http` directly.
class CourseService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _resource = '/posts';

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  /// Optional injectable client (handy for testing / mocking).
  final http.Client _client;
  CourseService({http.Client? client}) : _client = client ?? http.Client();

  /// GET /posts — fetch all courses.
  Future<List<Course>> fetchCourses({int? limit}) async {
    final uri = Uri.parse('$_baseUrl$_resource');
    try {
      final response = await _client.get(uri).timeout(_timeout);
      _ensureOk(response);
      final decoded = jsonDecode(response.body) as List<dynamic>;
      final all = decoded
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
      return limit != null && limit < all.length ? all.take(limit).toList() : all;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to fetch courses: $e');
    }
  }

  /// GET /posts/{id} — fetch a single course.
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

  /// POST /posts — create a new course.
  /// Note: JSONPlaceholder fakes the create — it returns id=101 but does NOT
  /// persist on the server. The controller is responsible for keeping the new
  /// course in its local list so the UI stays consistent.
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

  /// PUT /posts/{id} — full update of a course.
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
      // For locally-added courses (id > 100), JSONPlaceholder returns 500 on PUT
      // because it doesn't know that id. The controller handles that case.
      return Course.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('Failed to update course ${course.id}: $e');
    }
  }

  /// DELETE /posts/{id} — delete a course.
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
