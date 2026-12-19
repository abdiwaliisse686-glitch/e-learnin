import 'package:flutter/material.dart';
import 'package:flutter_application_4/main.dart';
import 'package:flutter_application_4/models/course.dart';
import 'package:flutter_application_4/services/local_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('sample content and account data persist locally', () async {
    final store = LocalStore();
    await store.initialize();

    expect(store.courses, hasLength(5));
    expect(
      store.courses
          .firstWhere((course) => course.id == 'course-flutter')
          .lessons,
      hasLength(5),
    );

    final learner = await store.register(
      'Taylor Student',
      'taylor@example.com',
      'learning123',
    );
    await store.toggleEnrollment('course-flutter');
    final flutterCourse = store.courses.firstWhere(
      (course) => course.id == 'course-flutter',
    );
    await store.toggleLessonComplete(
      flutterCourse.id,
      flutterCourse.lessons.first.id,
    );

    final restored = LocalStore();
    await restored.initialize();
    expect(restored.currentLearner?.email, learner.email);
    expect(restored.isEnrolled('course-flutter'), isTrue);
    expect(
      restored.isLessonComplete(
        'course-flutter',
        flutterCourse.lessons.first.id,
      ),
      isTrue,
    );

    await restored.logout();
    expect(await restored.login('taylor@example.com', 'incorrect'), isNull);
    expect(
      (await restored.login('taylor@example.com', 'learning123'))?.name,
      'Taylor Student',
    );
  });

  test('adding and saving a course retains user content', () async {
    final store = LocalStore();
    await store.initialize();
    store.courses = [
      ...store.courses,
      const Course(
        id: 'my-course',
        title: 'My course',
        description: 'A locally created course.',
        instructor: 'Me',
        category: 'Design',
        duration: '2 weeks',
        lessons: [],
      ),
    ];
    await store.saveCourses();

    final restored = LocalStore();
    await restored.initialize();
    expect(restored.courses.any((course) => course.id == 'my-course'), isTrue);
    expect(restored.courses, hasLength(6));
  });

  testWidgets('registration opens the learning dashboard', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MustafLearningApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Create account').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextFormField).at(0), 'Taylor Student');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'taylor@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'learning123');
    await tester.enterText(find.byType(TextFormField).at(3), 'learning123');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Taylor!'), findsOneWidget);
    expect(find.text('Explore popular courses'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
