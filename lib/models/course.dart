class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    this.resourceUrl = '',
  });

  final String id;
  final String title;
  final String description;
  final String resourceUrl;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    resourceUrl: json['resourceUrl'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'resourceUrl': resourceUrl,
  };
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.category,
    required this.duration,
    required this.lessons,
  });

  final String id;
  final String title;
  final String description;
  final String instructor;
  final String category;
  final String duration;
  final List<Lesson> lessons;

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    instructor: json['instructor'] as String,
    category: json['category'] as String,
    duration: json['duration'] as String,
    lessons: (json['lessons'] as List<dynamic>)
        .map((item) => Lesson.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'instructor': instructor,
    'category': category,
    'duration': duration,
    'lessons': lessons.map((lesson) => lesson.toJson()).toList(),
  };

  Course copyWith({
    String? title,
    String? description,
    String? instructor,
    String? category,
    String? duration,
    List<Lesson>? lessons,
  }) => Course(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    instructor: instructor ?? this.instructor,
    category: category ?? this.category,
    duration: duration ?? this.duration,
    lessons: lessons ?? this.lessons,
  );
}
