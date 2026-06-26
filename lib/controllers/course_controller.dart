import 'package:flutter/foundation.dart';
import '../enums/app_enums.dart';
import '../models/course.dart';
import '../services/course_service.dart';

/// Controller for the course CRUD screens.
///
/// Holds the in-memory list of courses and exposes load/create/update/delete
/// actions. Tracks a generic [LoadState] for the initial fetch and a separate
/// `isMutating` flag for create/update/delete operations.
///
/// JSONPlaceholder fakes mutations server-side, so we keep an authoritative
/// local list and apply changes optimistically once the API confirms success.
/// Without this, refetching would discard every change the user made.
class CourseController extends ChangeNotifier {
  CourseController(this._service);

  final CourseService _service;

  LoadState _loadState = LoadState.idle;
  List<Course> _courses = [];
  String? _errorMessage;
  bool _isMutating = false;

  // For locally-created courses (since JSONPlaceholder always returns id=101
  // for any POST), we generate our own ids starting above the real dataset.
  int _nextLocalId = 1000;

  LoadState get loadState => _loadState;
  List<Course> get courses => List.unmodifiable(_courses);
  String? get errorMessage => _errorMessage;
  bool get isMutating => _isMutating;
  bool get isLoading => _loadState == LoadState.loading;
  bool get hasError => _loadState == LoadState.error;

  /// Initial load. By default we limit to 15 courses so the list is browsable.
  Future<void> loadCourses({int limit = 15, bool force = false}) async {
    // Skip if we already have data and aren't being asked to refresh.
    if (!force && _loadState == LoadState.success && _courses.isNotEmpty) {
      return;
    }
    _setLoadState(LoadState.loading);
    try {
      _courses = await _service.fetchCourses(limit: limit);
      _errorMessage = null;
      _setLoadState(LoadState.success);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setLoadState(LoadState.error);
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _setLoadState(LoadState.error);
    }
  }

  /// Pull-to-refresh handler.
  Future<void> refresh() => loadCourses(force: true);

  /// Create a new course via POST /posts.
  /// Returns the created course on success, or null on failure.
  Future<Course?> addCourse({
    required String title,
    required String description,
  }) async {
    _setMutating(true);
    try {
      final created = await _service.createCourse(
        title: title.trim(),
        description: description.trim(),
      );
      // JSONPlaceholder always returns id=101 — replace with a unique local id
      // so we can edit/delete the new entry independently.
      final localCourse = created.copyWith(id: _nextLocalId++);
      _courses.insert(0, localCourse);
      _errorMessage = null;
      _setMutating(false);
      return localCourse;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setMutating(false);
      return null;
    } catch (e) {
      _errorMessage = 'Failed to create course. Please try again.';
      _setMutating(false);
      return null;
    }
  }

  /// Update an existing course via PUT /posts/{id}.
  /// Returns true on success.
  Future<bool> updateCourse({
    required int id,
    required String title,
    required String description,
  }) async {
    final index = _courses.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    _setMutating(true);
    try {
      final updated = _courses[index].copyWith(
        title: title.trim(),
        description: description.trim(),
      );
      // For courses with id > 100 (locally created), skip the network call —
      // JSONPlaceholder doesn't know that id and would return 500. The local
      // mutation is still authoritative.
      if (id <= 100) {
        await _service.updateCourse(updated);
      }
      _courses[index] = updated;
      _errorMessage = null;
      _setMutating(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setMutating(false);
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update course. Please try again.';
      _setMutating(false);
      return false;
    }
  }

  /// Delete a course via DELETE /posts/{id}.
  /// Returns true on success.
  Future<bool> deleteCourse(int id) async {
    _setMutating(true);
    try {
      if (id <= 100) {
        await _service.deleteCourse(id);
      }
      _courses.removeWhere((c) => c.id == id);
      _errorMessage = null;
      _setMutating(false);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setMutating(false);
      return false;
    } catch (e) {
      _errorMessage = 'Failed to delete course. Please try again.';
      _setMutating(false);
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoadState(LoadState state) {
    _loadState = state;
    notifyListeners();
  }

  void _setMutating(bool value) {
    _isMutating = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }
}
