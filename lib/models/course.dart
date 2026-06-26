/// Represents a course retrieved from the JSONPlaceholder API.
///
/// JSONPlaceholder's `/posts` endpoint returns objects shaped like:
/// ```json
/// { "id": 1, "userId": 1, "title": "...", "body": "..." }
/// ```
///
/// We treat each "post" as a Course, where `title` is the course name and
/// `body` is the description. `userId` represents the instructor.
class Course {
  final int id;
  final int userId;
  final String title;
  final String description;

  const Course({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as int,
      userId: json['userId'] as int? ?? 1,
      title: json['title'] as String? ?? '',
      description: json['body'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': description,
      };

  Course copyWith({
    int? id,
    int? userId,
    String? title,
    String? description,
  }) {
    return Course(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
    );
  }

  /// Courses we generate locally use ids >= 1000 so they don't collide with
  /// JSONPlaceholder's 1-100 range.
  bool get isLocalOnly => id >= 1000;

  @override
  bool operator ==(Object other) => other is Course && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
