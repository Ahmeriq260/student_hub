import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/course_controller.dart';
import '../enums/app_enums.dart';
import '../models/course.dart';
import '../utils/app_theme.dart';
import 'course_form_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CourseController>().load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openAddForm() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CourseFormScreen()),
    );
    if (result == true && mounted) {
      _showSuccess('Course created successfully');
    }
  }

  Future<void> _openEditForm(Course course) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CourseFormScreen(existing: course)),
    );
    if (result == true && mounted) {
      _showSuccess('Course updated successfully');
    }
  }

  Future<void> _confirmDelete(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete course?'),
        content: Text(
          'Are you sure you want to delete "${course.title}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            style: TextButton.styleFrom(
                foregroundColor: AppTheme.textSecondary),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final controller = context.read<CourseController>();
    final ok = await controller.deleteCourse(course.id);

    if (!mounted) return;
    if (ok) {
      _showSuccess('Course deleted');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Failed to delete course'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF001318)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF001318),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.neonGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CourseController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Courses'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.isLoading || controller.isMutating
                ? null
                : () => controller.refresh(),
          ),
        ],
      ),
      body: _buildBody(controller),
      floatingActionButton: _shouldShowFab(controller)
          ? Container(
              decoration: BoxDecoration(
                gradient: AppTheme.neonGradient,
                shape: BoxShape.circle,
                boxShadow: AppTheme.glow(AppTheme.neonCyan, intensity: 0.6),
              ),
              child: FloatingActionButton(
                onPressed: controller.isMutating ? null : _openAddForm,
                backgroundColor: Colors.transparent,
                elevation: 0,
                tooltip: 'Add a new course',
                child: const Icon(Icons.add_rounded,
                    color: Color(0xFF001318), size: 28),
              ),
            )
          : null,
    );
  }

  bool _shouldShowFab(CourseController c) {
    return c.status == CourseListStatus.success ||
        c.status == CourseListStatus.empty;
  }

  Widget _buildBody(CourseController controller) {
    switch (controller.status) {
      case CourseListStatus.idle:
      case CourseListStatus.loading:
        return const _LoadingView();
      case CourseListStatus.error:
        return _ErrorView(
          message: controller.errorMessage ?? 'Something went wrong',
          onRetry: () => controller.load(force: true),
        );
      case CourseListStatus.empty:
        return _EmptyView(onRefresh: () => controller.refresh());
      case CourseListStatus.success:
        return _SuccessView(
          controller: controller,
          searchCtrl: _searchCtrl,
          onEdit: _openEditForm,
          onDelete: _confirmDelete,
        );
    }
  }
}

/// Loading state — centered spinner with the brand gradient glow.
class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: AppTheme.neonGradient,
              shape: BoxShape.circle,
              boxShadow: AppTheme.glow(AppTheme.neonCyan, intensity: 0.5),
            ),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(
                color: Color(0xFF001318),
                strokeWidth: 2.5,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Fetching courses...',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Error state — message + retry button.
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: AppTheme.error.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.error.withOpacity(0.4), width: 1),
              ),
              child: const Icon(Icons.error_outline_rounded,
                  color: AppTheme.error, size: 36),
            ),
            const SizedBox(height: 18),
            const Text(
              'Something went wrong',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.neonCyan,
                side: BorderSide(
                    color: AppTheme.neonCyan.withOpacity(0.6), width: 1.2),
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state — no courses yet, but the screen is functional.
class _EmptyView extends StatelessWidget {
  final Future<void> Function() onRefresh;
  const _EmptyView({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppTheme.neonCyan,
      backgroundColor: AppTheme.surface,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 56,
                    color: AppTheme.textMuted.withOpacity(0.8),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No courses yet',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap the + button to create your first course',
                    style:
                        TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Loaded state — search bar, offline banner, list of cards.
class _SuccessView extends StatelessWidget {
  final CourseController controller;
  final TextEditingController searchCtrl;
  final Future<void> Function(Course) onEdit;
  final Future<void> Function(Course) onDelete;

  const _SuccessView({
    required this.controller,
    required this.searchCtrl,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: _SearchBar(
            controller: searchCtrl,
            onChanged: controller.setSearchQuery,
            onClear: () {
              searchCtrl.clear();
              controller.clearSearch();
            },
          ),
        ),

        // Offline banner
        if (controller.isFromCache)
          _OfflineBanner(
            lastSync: controller.lastSync,
            warning: controller.warningMessage,
          ),

        // Optimistic-write progress strip
        if (controller.isMutating)
          const LinearProgressIndicator(
            color: AppTheme.neonCyan,
            backgroundColor: AppTheme.surfaceElevated,
            minHeight: 2,
          ),

        // List or search-empty state
        Expanded(
          child: controller.hasSearchNoMatches
              ? _SearchNoMatches(query: controller.searchQuery)
              : RefreshIndicator(
                  onRefresh: () => controller.refresh(),
                  color: AppTheme.neonCyan,
                  backgroundColor: AppTheme.surface,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding:
                        const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: controller.courses.length,
                    itemBuilder: (context, index) {
                      final course = controller.courses[index];
                      return _CourseCard(
                        course: course,
                        onEdit: () => onEdit(course),
                        onDelete: () => onDelete(course),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14.5),
          cursorColor: AppTheme.neonCyan,
          decoration: InputDecoration(
            hintText: 'Search courses...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: value.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: onClear,
                  )
                : null,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        );
      },
    );
  }
}

class _SearchNoMatches extends StatelessWidget {
  final String query;
  const _SearchNoMatches({required this.query});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 52,
              color: AppTheme.textMuted.withOpacity(0.8),
            ),
            const SizedBox(height: 14),
            const Text(
              'No matches found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Nothing matched "$query".\nTry a different search.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  final DateTime? lastSync;
  final String? warning;

  const _OfflineBanner({required this.lastSync, required this.warning});

  String _formatRelative(DateTime when) {
    final diff = DateTime.now().difference(when);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final tail = lastSync == null
        ? 'Showing cached data'
        : 'Last synced ${_formatRelative(lastSync!)}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.neonAmber.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.neonAmber.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded,
              color: AppTheme.neonAmber, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              warning ?? 'Showing cached data · $tail',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.neonAmber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card for a single course — shows title, id, description + edit/delete.
class _CourseCard extends StatelessWidget {
  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({
    required this.course,
    required this.onEdit,
    required this.onDelete,
  });

  Color get _accent {
    final palette = [
      AppTheme.neonCyan,
      AppTheme.neonMagenta,
      AppTheme.neonPurple,
      AppTheme.neonGreen,
      AppTheme.neonOrange,
    ];
    return palette[course.id % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: _accent,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                boxShadow: AppTheme.glow(_accent, intensity: 0.3),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: _accent.withOpacity(0.4), width: 1),
                        ),
                        child: Text(
                          '#${course.id}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _accent,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      if (course.isLocalOnly) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.neonGreen.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            'LOCAL',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.neonGreen,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _capitalize(course.title),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _capitalize(course.description),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Instructor #${course.userId}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined, size: 19),
                        color: AppTheme.neonCyan,
                        visualDensity: VisualDensity.compact,
                        onPressed: onEdit,
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 19),
                        color: AppTheme.error,
                        visualDensity: VisualDensity.compact,
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}
