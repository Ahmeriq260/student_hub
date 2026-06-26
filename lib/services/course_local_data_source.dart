import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/course.dart';

/// Local storage layer for courses. Backed by [SharedPreferences] for
/// simplicity — the repository depends only on this abstraction, so it could
/// be swapped for Hive or Sqflite later without touching anything else.
///
/// Stores three things:
/// - `cache:courses`     — the current visible list (JSON-encoded)
/// - `cache:tombstones`  — ids of remote courses the user has deleted, so they
///                         don't reappear when we sync from the API
/// - `cache:last_sync`   — millis-since-epoch of the last successful API fetch
class CourseLocalDataSource {
  static const _kCoursesKey = 'cache:courses';
  static const _kTombstonesKey = 'cache:tombstones';
  static const _kLastSyncKey = 'cache:last_sync';

  /// Read the cached list (empty if there's no cache yet).
  Future<List<Course>> getCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kCoursesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Course.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Corrupt cache — wipe it and start fresh.
      await prefs.remove(_kCoursesKey);
      return [];
    }
  }

  /// Replace the whole cached list and stamp the last-sync time.
  Future<void> saveCourses(List<Course> courses) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(courses.map((c) => c.toJson()).toList());
    await prefs.setString(_kCoursesKey, json);
    await prefs.setInt(
      _kLastSyncKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Insert or replace a single course in the cache (preserving order).
  Future<void> upsertCourse(Course course) async {
    final courses = await getCourses();
    final index = courses.indexWhere((c) => c.id == course.id);
    if (index == -1) {
      courses.insert(0, course);
    } else {
      courses[index] = course;
    }
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(courses.map((c) => c.toJson()).toList());
    await prefs.setString(_kCoursesKey, json);
  }

  /// Remove a single course from the cache (no-op if absent).
  Future<void> removeCourse(int id) async {
    final courses = await getCourses();
    final next = courses.where((c) => c.id != id).toList();
    if (next.length == courses.length) return;
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(next.map((c) => c.toJson()).toList());
    await prefs.setString(_kCoursesKey, json);
  }

  /// Ids of remote courses the user has deleted. Used during sync to filter
  /// them out of fresh API responses so they don't reappear.
  Future<Set<int>> getTombstones() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kTombstonesKey) ?? <String>[];
    return list.map(int.parse).toSet();
  }

  Future<void> addTombstone(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_kTombstonesKey) ?? <String>[])
        .map(int.parse)
        .toSet()
      ..add(id);
    await prefs.setStringList(
      _kTombstonesKey,
      set.map((e) => e.toString()).toList(),
    );
  }

  /// Last time we successfully synced from the API.
  Future<DateTime?> getLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_kLastSyncKey);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Wipe everything (used by tests / a hypothetical "Reset cache" button).
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCoursesKey);
    await prefs.remove(_kTombstonesKey);
    await prefs.remove(_kLastSyncKey);
  }
}
