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
      // JSONPlaceholder uses 'body' for description content.
      description: json['body'] as String? ?? '',
    );
  }

  /// Serialise for POST/PUT/PATCH requests — uses the API's field names.
  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': description,
      };

  /// Convenience helper for partial updates / creating a modified copy.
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

  @override
  bool operator ==(Object other) =>
      other is Course && other.id == id; // identity by id

  @override
  int get hashCode => id.hashCode;
}
