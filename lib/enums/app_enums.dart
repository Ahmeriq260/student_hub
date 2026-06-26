/// Gender options for the registration dropdown.
enum Gender {
  male('Male'),
  female('Female'),
  other('Other'),
  preferNotToSay('Prefer not to say');

  final String label;
  const Gender(this.label);
}

/// Authentication state for the auth controller.
enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

/// Subjects offered in the dashboard (the original hardcoded list from v1).
enum SubjectType {
  mobileAppDev(
    'Mobile App Development',
    'Build cross-platform mobile applications using Flutter and Dart. Learn widgets, state management, and how to ship production-ready apps.',
    'Mon & Wed · 10:00 AM – 11:30 AM',
    'Lab 204, Engineering Block',
  ),
  softwareReengineering(
    'Software Re-engineering',
    'Modernize legacy systems through analysis, refactoring, and re-architecting. Study migration strategies and design patterns for long-lived code.',
    'Tue & Thu · 1:00 PM – 2:30 PM',
    'Room 312, Main Hall',
  ),
  mis(
    'Management Information Systems',
    'Explore how organizations leverage data and information systems for strategic decisions, operations, and competitive advantage.',
    'Fri · 9:00 AM – 12:00 PM',
    'Room 105, Business Block',
  );

  final String title;
  final String description;
  final String schedule;
  final String location;

  const SubjectType(
    this.title,
    this.description,
    this.schedule,
    this.location,
  );
}

/// Generic load state for any async data operation (used by CourseController).
enum LoadState {
  idle,
  loading,
  success,
  error,
}
