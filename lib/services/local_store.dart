import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_application_4/models/course.dart';
import 'package:flutter_application_4/models/learner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  static const _coursesKey = 'mustaf.courses';
  static const _learnersKey = 'mustaf.learners';
  static const _enrollmentsKey = 'mustaf.enrollments';
  static const _completedKey = 'mustaf.completed';
  static const _sessionKey = 'mustaf.session';

  late SharedPreferences _preferences;
  List<Course> courses = [];
  List<Learner> learners = [];
  Set<String> enrollments = {};
  Set<String> completedLessons = {};
  Learner? currentLearner;

  Future<void> initialize() async {
    _preferences = await SharedPreferences.getInstance();
    final savedCourses = _preferences.getString(_coursesKey);
    if (savedCourses == null) {
      courses = sampleCourses();
      await saveCourses();
    } else {
      courses = _decodeList(savedCourses, Course.fromJson);
    }

    learners = _decodeList(
      _preferences.getString(_learnersKey) ?? '[]',
      Learner.fromJson,
    );
    enrollments = (_preferences.getStringList(_enrollmentsKey) ?? []).toSet();
    completedLessons = (_preferences.getStringList(_completedKey) ?? [])
        .toSet();
    final sessionEmail = _preferences.getString(_sessionKey);
    if (sessionEmail != null) {
      for (final learner in learners) {
        if (learner.email == sessionEmail) {
          currentLearner = learner;
          break;
        }
      }
    }
    _removeOrphanedProgress();
  }

  List<T> _decodeList<T>(
    String encoded,
    T Function(Map<String, dynamic>) decode,
  ) {
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded.map((item) => decode(item as Map<String, dynamic>)).toList();
  }

  Future<void> saveCourses() async {
    await _preferences.setString(
      _coursesKey,
      jsonEncode(courses.map((course) => course.toJson()).toList()),
    );
  }

  Future<void> saveProgress() async {
    await _preferences.setStringList(_enrollmentsKey, enrollments.toList());
    await _preferences.setStringList(_completedKey, completedLessons.toList());
  }

  Future<void> _saveLearners() async {
    await _preferences.setString(
      _learnersKey,
      jsonEncode(learners.map((learner) => learner.toJson()).toList()),
    );
  }

  Future<Learner> register(String name, String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (learners.any((learner) => learner.email == normalizedEmail)) {
      throw StateError('An account with this email already exists.');
    }
    final salt = _newSalt();
    final learner = Learner(
      name: name.trim(),
      email: normalizedEmail,
      passwordHash: _passwordHash(password, salt),
      salt: salt,
    );
    learners = [...learners, learner];
    currentLearner = learner;
    await _saveLearners();
    await _preferences.setString(_sessionKey, learner.email);
    return learner;
  }

  Future<Learner?> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    for (final learner in learners) {
      if (learner.email == normalizedEmail &&
          learner.passwordHash == _passwordHash(password, learner.salt)) {
        currentLearner = learner;
        await _preferences.setString(_sessionKey, learner.email);
        return learner;
      }
    }
    return null;
  }

  Future<void> updateLearner(Learner updated) async {
    final index = learners.indexWhere(
      (learner) => learner.email == updated.email,
    );
    if (index < 0) throw StateError('Account could not be found.');
    learners[index] = updated;
    currentLearner = updated;
    await _saveLearners();
  }

  Future<String?> changePassword(
    Learner learner,
    String oldPassword,
    String newPassword,
  ) async {
    if (learner.passwordHash != _passwordHash(oldPassword, learner.salt)) {
      return 'Current password is incorrect.';
    }
    final salt = _newSalt();
    await updateLearner(
      learner.copyWith(
        passwordHash: _passwordHash(newPassword, salt),
        salt: salt,
      ),
    );
    return null;
  }

  Future<void> logout() async {
    currentLearner = null;
    await _preferences.remove(_sessionKey);
  }

  bool isEnrolled(String courseId) => enrollments.contains(courseId);

  Future<void> toggleEnrollment(String courseId) async {
    if (!enrollments.add(courseId)) {
      enrollments.remove(courseId);
      completedLessons.removeWhere((key) => key.startsWith('$courseId:'));
    }
    await saveProgress();
  }

  bool isLessonComplete(String courseId, String lessonId) =>
      completedLessons.contains('$courseId:$lessonId');

  Future<void> toggleLessonComplete(String courseId, String lessonId) async {
    final key = '$courseId:$lessonId';
    if (!completedLessons.add(key)) completedLessons.remove(key);
    await saveProgress();
  }

  int completedCount(Course course) => course.lessons
      .where((lesson) => isLessonComplete(course.id, lesson.id))
      .length;

  double progress(Course course) {
    if (course.lessons.isEmpty) return 0;
    return completedCount(course) / course.lessons.length;
  }

  void _removeOrphanedProgress() {
    final courseIds = courses.map((course) => course.id).toSet();
    enrollments.removeWhere((id) => !courseIds.contains(id));
    final lessonKeys = <String>{};
    for (final course in courses) {
      for (final lesson in course.lessons) {
        lessonKeys.add('${course.id}:${lesson.id}');
      }
    }
    completedLessons.removeWhere((key) => !lessonKeys.contains(key));
  }

  static String _passwordHash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  static String _newSalt() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  static List<Course> sampleCourses() => [
    Course(
      id: 'course-computer-science',
      title: 'Introduction to Computer Science',
      description: 'Explore the foundations of computing, problem solving, algorithms, and the ideas behind modern technology.',
      instructor: 'Dr. Alex Morgan',
      category: 'Computer Science',
      duration: '6 weeks',
      lessons: [
        _lesson(
          'cs-1',
          'What is computer science?',
          'A tour of the questions and ideas that shape computer science.',
        ),
        _lesson(
          'cs-2',
          'Thinking computationally',
          'Break complex problems into clear, manageable steps.',
        ),
        _lesson(
          'cs-3',
          'Algorithms and data',
          'Understand how instructions and information work together.',
        ),
        _lesson(
          'cs-4',
          'How computers represent data',
          'Discover bits, numbers, text, and digital media.',
        ),
      ],
    ),
    Course(
      id: 'course-web-development',
      title: 'Web Development with HTML & CSS',
      description: 'Build polished, accessible web pages and learn the essential building blocks of the modern web.',
      instructor: 'Maya Chen',
      category: 'Web Development',
      duration: '5 weeks',
      lessons: [
        _lesson(
          'web-1',
          'How the web works',
          'Learn how browsers, servers, and web pages fit together.',
        ),
        _lesson(
          'web-2',
          'Your first HTML page',
          'Structure a page with meaningful HTML elements.',
        ),
        _lesson(
          'web-3',
          'Styling with CSS',
          'Use selectors, color, spacing, and typography.',
        ),
        _lesson(
          'web-4',
          'Responsive layouts',
          'Make a page adapt gracefully to different screens.',
        ),
      ],
    ),
    Course(
      id: 'course-flutter',
      title: 'Flutter Mobile App Development',
      description: 'Create beautiful cross-platform apps with Dart, reusable widgets, and a practical app-building workflow.',
      instructor: 'Jordan Lee',
      category: 'Mobile Development',
      duration: '8 weeks',
      lessons: [
        _lesson(
          'flutter-1',
          'Introduction to Flutter',
          'Get to know Flutter and its cross-platform approach.',
        ),
        _lesson(
          'flutter-2',
          'Installing Flutter',
          'Set up the Flutter SDK and run your first project.',
        ),
        _lesson(
          'flutter-3',
          'Understanding Widgets',
          'Compose interfaces from small, reusable widgets.',
        ),
        _lesson(
          'flutter-4',
          'Working with Dart',
          'Use Dart variables, functions, classes, and async code.',
        ),
        _lesson(
          'flutter-5',
          'Building Your First App',
          'Bring your Flutter skills together in a complete app.',
        ),
      ],
    ),
    Course(
      id: 'course-networking',
      title: 'Networking Fundamentals',
      description: 'Learn how devices communicate, how networks are designed, and the practical basics of connectivity.',
      instructor: 'Samira Patel',
      category: 'Networking',
      duration: '4 weeks',
      lessons: [
        _lesson(
          'net-1',
          'Introduction to Networking',
          'Understand networks and how connected devices exchange data.',
        ),
        _lesson(
          'net-2',
          'Understanding IP Addresses',
          'Explore IP addresses, subnets, and their purpose.',
        ),
        _lesson(
          'net-3',
          'Introduction to Routers',
          'Learn how routers direct traffic between networks.',
        ),
        _lesson(
          'net-4',
          'Switches and VLANs',
          'Discover switching and the basics of network segmentation.',
        ),
        _lesson(
          'net-5',
          'Basic Network Configuration',
          'Review the settings every connected device needs.',
        ),
      ],
    ),
    Course(
      id: 'course-python',
      title: 'Introduction to Python Programming',
      description: 'Start programming with Python through clear examples, practical exercises, and small projects.',
      instructor: 'Noah Williams',
      category: 'Programming',
      duration: '6 weeks',
      lessons: [
        _lesson(
          'py-1',
          'Meet Python',
          'Write and run your first Python program.',
        ),
        _lesson(
          'py-2',
          'Values and variables',
          'Store information and work with common data types.',
        ),
        _lesson(
          'py-3',
          'Decisions and loops',
          'Control how your program responds and repeats.',
        ),
        _lesson(
          'py-4',
          'Functions and modules',
          'Organize programs into reusable pieces.',
        ),
      ],
    ),
  ];

  static Lesson _lesson(String id, String title, String description) =>
      Lesson(id: id, title: title, description: description);
}
