import 'package:flutter/foundation.dart';
import '../enums/app_enums.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';
import '../services/course_api_service.dart';

/// State manager for the courses screen.
///
/// Talks ONLY to [CourseRepository] — never to the API service or local
/// storage directly. Owns:
/// - the current visible list ([courses]) and an unfiltered version
/// - the list status ([status])
/// - search state ([searchQuery])
/// - data source ([dataSource]) so the UI can show an offline banner
/// - last sync time
/// - a per-mutation `isMutating` flag for in-flight create/update/delete
///
/// **Optimistic updates with rollback:**
/// For create / update / delete, the in-memory list is changed FIRST and
/// notified to the UI; only then does the repository call go out. On
/// failure the previous state is restored and an error message surfaces.
class CourseController extends ChangeNotifier {
  CourseController(this._repository);

  final CourseRepository _repository;

  // ── List state ────────────────────────────────────────────────────────
  CourseListStatus _status = CourseListStatus.idle;
  List<Course> _allCourses = const [];
  String _searchQuery = '';
  DataSource _dataSource = DataSource.none;
  DateTime? _lastSync;
  String? _errorMessage;
  String? _warningMessage;

  // ── Mutation state ────────────────────────────────────────────────────
  bool _isMutating = false;

  // Local id counter for newly created courses (kept above the API's range).
  int _nextLocalId = 1000;

  // ── Getters ───────────────────────────────────────────────────────────
  CourseListStatus get status => _status;
  String get searchQuery => _searchQuery;
  DataSource get dataSource => _dataSource;
  DateTime? get lastSync => _lastSync;
  String? get errorMessage => _errorMessage;
  String? get warningMessage => _warningMessage;
  bool get isMutating => _isMutating;
  bool get isLoading => _status == CourseListStatus.loading;
  bool get hasError => _status == CourseListStatus.error;
  bool get isFromCache => _dataSource == DataSource.cache;
  bool get hasData => _allCourses.isNotEmpty;
  int get totalCount => _allCourses.length;

  /// The list the UI should render. Applies the current search filter; falls
  /// back to the unfiltered list when the query is blank.
  List<Course> get courses {
    if (_searchQuery.trim().isEmpty) return List.unmodifiable(_allCourses);
    final q = _searchQuery.toLowerCase().trim();
    return _allCourses
        .where((c) =>
            c.title.toLowerCase().contains(q) ||
            c.description.toLowerCase().contains(q))
        .toList(growable: false);
  }

  /// Whether the search has produced zero results (distinct from "no data at all").
  bool get hasSearchNoMatches =>
      _searchQuery.trim().isNotEmpty &&
      _allCourses.isNotEmpty &&
      courses.isEmpty;

  // ── Public actions ────────────────────────────────────────────────────

  /// Initial / subsequent load. Idempotent — does nothing if data already
  /// loaded unless [force] is true.
  Future<void> load({bool force = false}) async {
    if (!force && _allCourses.isNotEmpty) return;

    _warningMessage = null;
    _errorMessage = null;
    _setStatus(CourseListStatus.loading);

    try {
      final result = await _repository.getCourses(forceRefresh: force);
      _allCourses = List.of(result.courses);
      _dataSource = result.source;
      _lastSync = result.lastSync;
      _warningMessage = result.warning;
      _nextLocalId = _calcNextLocalId();
      _setStatus(_allCourses.isEmpty
          ? CourseListStatus.empty
          : CourseListStatus.success);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setStatus(CourseListStatus.error);
    } catch (e) {
      _errorMessage = 'Something went wrong while loading courses.';
      _setStatus(CourseListStatus.error);
    }
  }

  /// Pull-to-refresh.
  Future<void> refresh() => load(force: true);

  /// Update the search filter. Does not hit the repository — it's a pure
  /// client-side filter over the already-loaded list.
  void setSearchQuery(String query) {
    if (query == _searchQuery) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() => setSearchQuery('');

  void dismissWarning() {
    if (_warningMessage == null) return;
    _warningMessage = null;
    notifyListeners();
  }

  // ── Optimistic CRUD ────────────────────────────────────────────────────

  /// Add a course optimistically. Returns true on confirmed success.
  Future<bool> addCourse({
    required String title,
    required String description,
  }) async {
    final tempId = _nextLocalId++;
    final optimistic = Course(
      id: tempId,
      userId: 1,
      title: title.trim(),
      description: description.trim(),
    );

    // Optimistic insert at the top.
    _allCourses = [optimistic, ..._allCourses];
    _setMutating(true);
    if (_status != CourseListStatus.success) {
      _status = CourseListStatus.success;
    }
    notifyListeners();

    try {
      final confirmed = await _repository.createCourse(
        title: optimistic.title,
        description: optimistic.description,
        localId: tempId,
      );
      // Replace the optimistic placeholder with the confirmed entry (same id).
      final idx = _allCourses.indexWhere((c) => c.id == tempId);
      if (idx != -1) {
        final next = List<Course>.of(_allCourses);
        next[idx] = confirmed;
        _allCourses = next;
      }
      _setMutating(false);
      return true;
    } catch (e) {
      // Rollback: remove the optimistic entry.
      _allCourses = _allCourses.where((c) => c.id != tempId).toList();
      _errorMessage = _humanError(e, fallback: 'Failed to create course');
      _setMutating(false);
      return false;
    }
  }

  /// Update a course optimistically. Returns true on confirmed success.
  Future<bool> updateCourse({
    required int id,
    required String title,
    required String description,
  }) async {
    final index = _allCourses.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final original = _allCourses[index];
    final optimistic = original.copyWith(
      title: title.trim(),
      description: description.trim(),
    );

    // Optimistic replace.
    final swapped = List<Course>.of(_allCourses);
    swapped[index] = optimistic;
    _allCourses = swapped;
    _setMutating(true);
    notifyListeners();

    try {
      await _repository.updateCourse(optimistic);
      _setMutating(false);
      return true;
    } catch (e) {
      // Rollback to the original snapshot.
      final restored = List<Course>.of(_allCourses);
      final i = restored.indexWhere((c) => c.id == id);
      if (i != -1) restored[i] = original;
      _allCourses = restored;
      _errorMessage = _humanError(e, fallback: 'Failed to update course');
      _setMutating(false);
      return false;
    }
  }

  /// Delete a course optimistically. Returns true on confirmed success.
  Future<bool> deleteCourse(int id) async {
    final index = _allCourses.indexWhere((c) => c.id == id);
    if (index == -1) return false;

    final removed = _allCourses[index];

    // Optimistic remove.
    _allCourses = _allCourses.where((c) => c.id != id).toList();
    _setMutating(true);
    // If we just removed the last item, drop to empty state.
    if (_allCourses.isEmpty) _status = CourseListStatus.empty;
    notifyListeners();

    try {
      await _repository.deleteCourse(id);
      _setMutating(false);
      return true;
    } catch (e) {
      // Rollback: re-insert at the original position.
      final restored = List<Course>.of(_allCourses);
      final insertAt = index.clamp(0, restored.length);
      restored.insert(insertAt, removed);
      _allCourses = restored;
      _status = CourseListStatus.success;
      _errorMessage = _humanError(e, fallback: 'Failed to delete course');
      _setMutating(false);
      return false;
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  // ── Internals ──────────────────────────────────────────────────────────

  int _calcNextLocalId() {
    if (_allCourses.isEmpty) return 1000;
    final maxLocal = _allCourses
        .where((c) => c.isLocalOnly)
        .map((c) => c.id)
        .fold<int>(999, (a, b) => a > b ? a : b);
    return maxLocal + 1;
  }

  String _humanError(Object e, {required String fallback}) {
    if (e is ApiException) return e.message;
    return fallback;
  }

  void _setStatus(CourseListStatus s) {
    _status = s;
    notifyListeners();
  }

  void _setMutating(bool v) {
    _isMutating = v;
    notifyListeners();
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
