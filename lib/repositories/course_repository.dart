import '../enums/app_enums.dart';
import '../models/course.dart';
import '../services/course_api_service.dart';
import '../services/course_local_data_source.dart';

/// Result of a course fetch — bundles the data with metadata about where it
/// came from and (if applicable) why the remote fetch failed.
class CourseFetchResult {
  final List<Course> courses;
  final DataSource source;
  final DateTime? lastSync;
  final String? warning; // populated when API failed and we fell back to cache

  const CourseFetchResult({
    required this.courses,
    required this.source,
    this.lastSync,
    this.warning,
  });
}

/// Repository for courses — the single entry point for the state management
/// layer. It decides between the API and the local cache, applies merge
/// logic, and keeps both stores consistent.
///
/// **Layer responsibility:**
/// ```
/// UI → Controller (state) → Repository → ApiService + LocalDataSource
/// ```
///
/// **Offline strategy:**
/// - First call (no cache): hit API, persist to cache, return remote data.
/// - Cache exists and not forced: return cache immediately (instant offline open).
/// - Force refresh: hit API, merge with cache (preserve local edits and
///   local-only additions, honour tombstones), persist merged result.
/// - API failure with cache: return cache + warning.
/// - API failure without cache: rethrow [ApiException].
class CourseRepository {
  CourseRepository({
    required CourseApiService api,
    required CourseLocalDataSource local,
  })  : _api = api,
        _local = local;

  final CourseApiService _api;
  final CourseLocalDataSource _local;

  /// Default fetch size for the demo screen.
  static const int _defaultLimit = 15;

  /// Get courses with offline-first semantics.
  ///
  /// [forceRefresh] = true bypasses the cache shortcut and always tries the
  /// API. Useful for pull-to-refresh and the explicit refresh button.
  Future<CourseFetchResult> getCourses({bool forceRefresh = false}) async {
    final cached = await _local.getCourses();
    final lastSync = await _local.getLastSync();

    // Fast path: we have a cache and the caller didn't ask for a refresh.
    if (!forceRefresh && cached.isNotEmpty) {
      return CourseFetchResult(
        courses: cached,
        source: DataSource.cache,
        lastSync: lastSync,
      );
    }

    try {
      final remote = await _api.fetchCourses(limit: _defaultLimit);
      final merged = await _mergeWithCache(remote: remote, cached: cached);
      await _local.saveCourses(merged);
      return CourseFetchResult(
        courses: merged,
        source: DataSource.remote,
        lastSync: DateTime.now(),
      );
    } on ApiException catch (e) {
      if (cached.isNotEmpty) {
        // API down but we have something useful to show.
        return CourseFetchResult(
          courses: cached,
          source: DataSource.cache,
          lastSync: lastSync,
          warning: 'You are offline — showing cached data. ${e.message}',
        );
      }
      rethrow;
    }
  }

  /// Merge a fresh API response with the existing cache:
  /// - drop remote items the user has deleted (tombstones)
  /// - prefer the cached version for items the user may have edited locally
  /// - keep all local-only courses (id >= 1000)
  Future<List<Course>> _mergeWithCache({
    required List<Course> remote,
    required List<Course> cached,
  }) async {
    final tombstones = await _local.getTombstones();
    final cachedById = {for (final c in cached) c.id: c};
    final merged = <Course>[];

    for (final r in remote) {
      if (tombstones.contains(r.id)) continue;
      // Cached version wins — it may contain a user's local edits.
      merged.add(cachedById[r.id] ?? r);
    }

    // Keep user-created entries that don't exist on the remote.
    for (final c in cached) {
      if (c.isLocalOnly) merged.add(c);
    }

    return merged;
  }

  /// Create a course: call API, then persist with the controller-supplied
  /// local id (JSONPlaceholder always returns id=101, so the id from the API
  /// would collide for the user's second insert).
  Future<Course> createCourse({
    required String title,
    required String description,
    required int localId,
    int userId = 1,
  }) async {
    final apiResponse = await _api.createCourse(
      title: title,
      description: description,
      userId: userId,
    );
    final course = apiResponse.copyWith(id: localId);
    await _local.upsertCourse(course);
    return course;
  }

  /// Update a course: call API for known remote ids (1-100), otherwise just
  /// persist locally. Then update the cache.
  Future<Course> updateCourse(Course course) async {
    if (course.id <= 100) {
      await _api.updateCourse(course);
    }
    await _local.upsertCourse(course);
    return course;
  }

  /// Delete a course: call API for known remote ids, leave a tombstone so
  /// it doesn't come back on the next refresh, then remove from cache.
  Future<void> deleteCourse(int id) async {
    if (id <= 100) {
      await _api.deleteCourse(id);
      await _local.addTombstone(id);
    }
    await _local.removeCourse(id);
  }

  /// Public helper for tests / a hypothetical "Reset" button.
  Future<void> clearCache() => _local.clear();

  void dispose() => _api.dispose();
}
