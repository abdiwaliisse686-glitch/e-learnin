import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_4/models/course.dart';
import 'package:flutter_application_4/models/learner.dart';
import 'package:flutter_application_4/services/local_store.dart';
import 'package:flutter_application_4/utils/app_theme.dart';

class LearningShell extends StatefulWidget {
  const LearningShell({
    required this.learner,
    required this.store,
    required this.onLogout,
    required this.onLearnerUpdated,
    super.key,
  });

  final Learner learner;
  final LocalStore store;
  final Future<void> Function() onLogout;
  final Future<void> Function(Learner learner) onLearnerUpdated;

  @override
  State<LearningShell> createState() => _LearningShellState();
}

class _LearningShellState extends State<LearningShell> {
  int _selectedIndex = 0;
  String _query = '';
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = [_dashboard(), _courses(), _myLearning(), _profile()];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: wide ? 28 : 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.school_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Mustaf',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'LEARNING',
              style: TextStyle(
                color: AppTheme.blue,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          if (wide)
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: _avatar(widget.learner.name, size: 38),
            ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Colors.white,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: Text('Home'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: Text('Courses'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.play_circle_outline_rounded),
                  selectedIcon: Icon(Icons.play_circle_rounded),
                  label: Text('My Learning'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text('Profile'),
                ),
              ],
            ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: IndexedStack(index: _selectedIndex, children: pages),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Courses',
                ),
                NavigationDestination(
                  icon: Icon(Icons.play_circle_outline_rounded),
                  selectedIcon: Icon(Icons.play_circle_rounded),
                  label: 'My Learning',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
    );
  }

  Widget _dashboard() {
    final courses = widget.store.courses;
    final totalLessons = courses.fold<int>(
      0,
      (total, course) => total + course.lessons.length,
    );
    final enrolled = courses
        .where((course) => widget.store.isEnrolled(course.id))
        .toList();

    return _page(
      children: [
        _welcomeBanner(),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 580
                ? 2
                : 1;
            return _statGrid([
              _StatData(
                label: 'Available courses',
                value: '${courses.length}',
                icon: Icons.menu_book_rounded,
                color: AppTheme.blue,
              ),
              _StatData(
                label: 'Total lessons',
                value: '$totalLessons',
                icon: Icons.play_lesson_rounded,
                color: AppTheme.orange,
              ),
              _StatData(
                label: 'Enrolled courses',
                value: '${enrolled.length}',
                icon: Icons.bookmark_added_rounded,
                color: const Color(0xFF2D9B76),
              ),
            ], columns);
          },
        ),
        const SizedBox(height: 30),
        _sectionHeading(
          'Continue learning',
          'Pick up right where you left off',
          action: enrolled.isNotEmpty
              ? TextButton(
                  onPressed: () => setState(() => _selectedIndex = 2),
                  child: const Text('View all'),
                )
              : null,
        ),
        const SizedBox(height: 14),
        if (enrolled.isEmpty)
          _emptyCard(
            icon: Icons.auto_stories_outlined,
            title: 'Your learning journey starts here',
            message: 'Explore a course and enroll to see it in this space.',
            actionText: 'Browse courses',
            onAction: () => setState(() => _selectedIndex = 1),
          )
        else
          _courseGrid(enrolled.take(2).toList()),
        const SizedBox(height: 30),
        _sectionHeading(
          'Explore popular courses',
          'Fresh skills, one lesson at a time',
          action: TextButton(
            onPressed: () => setState(() => _selectedIndex = 1),
            child: const Text('All courses'),
          ),
        ),
        const SizedBox(height: 14),
        _courseGrid(courses.take(3).toList()),
      ],
    );
  }

  Widget _welcomeBanner() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(26),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.navy, Color(0xFF24457C)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${widget.learner.name.split(' ').first}!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Welcome to Mustaf E-Learning. What will you learn today?',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => setState(() => _selectedIndex = 1),
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: const Text('Explore courses'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.navy,
                  minimumSize: const Size(0, 42),
                ),
              ),
            ],
          ),
        ),
        if (MediaQuery.sizeOf(context).width > 550) ...[
          const SizedBox(width: 18),
          Container(
            width: 105,
            height: 105,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: AppTheme.orange,
              size: 56,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _courses() {
    final categories = <String>{
      'All',
      ...widget.store.courses.map((course) => course.category),
    }.toList();
    final filtered = widget.store.courses.where((course) {
      final matchesCategory =
          _category == 'All' || course.category == _category;
      final search = _query.trim().toLowerCase();
      final matchesSearch =
          search.isEmpty ||
          course.title.toLowerCase().contains(search) ||
          course.description.toLowerCase().contains(search) ||
          course.category.toLowerCase().contains(search) ||
          course.instructor.toLowerCase().contains(search);
      return matchesCategory && matchesSearch;
    }).toList();

    return _page(
      children: [
        _sectionHeading(
          'Explore courses',
          'Discover a new skill or deepen your knowledge.',
          action: FilledButton.icon(
            onPressed: () => _editCourse(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add course'),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: const InputDecoration(
            hintText: 'Search courses, skills, or instructors',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = categories[index];
              return ChoiceChip(
                label: Text(item),
                selected: _category == item,
                onSelected: (_) => setState(() => _category = item),
                selectedColor: const Color(0xFFE7EEFF),
                side: BorderSide(
                  color: _category == item
                      ? AppTheme.blue.withValues(alpha: 0.2)
                      : const Color(0xFFE5EAF2),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        if (filtered.isEmpty)
          _emptyCard(
            icon: Icons.search_off_rounded,
            title: 'No courses found',
            message: 'Try a different search or add a new course.',
            actionText: 'Add a course',
            onAction: () => _editCourse(),
          )
        else
          _courseGrid(filtered),
      ],
    );
  }

  Widget _myLearning() {
    final enrolled = widget.store.courses
        .where((course) => widget.store.isEnrolled(course.id))
        .toList();
    return _page(
      children: [
        _sectionHeading(
          'My learning',
          'Your courses and the progress you have made.',
        ),
        const SizedBox(height: 22),
        if (enrolled.isEmpty)
          _emptyCard(
            icon: Icons.bookmark_border_rounded,
            title: 'No courses yet',
            message: 'Enroll in a course to build your personal learning plan.',
            actionText: 'Explore courses',
            onAction: () => setState(() => _selectedIndex = 1),
          )
        else
          ...enrolled.map((course) {
            final completed = widget.store.completedCount(course);
            final progress = widget.store.progress(course);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _showCourseDetails(course),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        _courseArtwork(course, width: 68, height: 68),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                course.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.navy,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '$completed of ${course.lessons.length} lessons complete',
                                style: const TextStyle(
                                  color: Color(0xFF758196),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: progress,
                                minHeight: 7,
                                borderRadius: BorderRadius.circular(8),
                                backgroundColor: const Color(0xFFEAF0F8),
                                color: AppTheme.blue,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.blue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _profile() => _page(
    children: [
      _sectionHeading('Your profile', 'Manage your account and preferences.'),
      const SizedBox(height: 22),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _avatar(widget.learner.name, size: 82),
              const SizedBox(height: 14),
              Text(
                widget.learner.name,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.learner.email,
                style: const TextStyle(color: Color(0xFF758196)),
              ),
              const SizedBox(height: 24),
              const Divider(height: 1),
              _profileAction(
                icon: Icons.edit_outlined,
                title: 'Edit profile',
                subtitle: 'Update the name shown in your account',
                onTap: _editProfile,
              ),
              _profileAction(
                icon: Icons.lock_outline_rounded,
                title: 'Change password',
                subtitle: 'Choose a new password for this device',
                onTap: _changePassword,
              ),
              _profileAction(
                icon: Icons.logout_rounded,
                title: 'Sign out',
                subtitle: 'Sign out of Mustaf on this device',
                iconColor: const Color(0xFFB42318),
                onTap: () async {
                  await widget.onLogout();
                },
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      const Center(
        child: Text(
          'Mustaf E-Learning · Your progress is saved on this device',
          textAlign: TextAlign.center,
          style: TextStyle(color: Color(0xFF8792A5), fontSize: 12),
        ),
      ),
    ],
  );

  Widget _page({required List<Widget> children}) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );

  Widget _sectionHeading(String title, String subtitle, {Widget? action}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF758196),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (action != null) ...[const SizedBox(width: 10), action],
        ],
      );

  Widget _statGrid(List<_StatData> data, int columns) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: data
            .map((item) => SizedBox(width: width, child: _statCard(item)))
            .toList(),
      );
    },
  );

  Widget _statCard(_StatData data) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(data.icon, color: data.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                Text(
                  data.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF758196),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _courseGrid(List<Course> courses) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 900
          ? 3
          : constraints.maxWidth >= 600
          ? 2
          : 1;
      final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: courses
            .map((course) => SizedBox(width: width, child: _courseCard(course)))
            .toList(),
      );
    },
  );

  Widget _courseCard(Course course) {
    final enrolled = widget.store.isEnrolled(course.id);
    final progress = widget.store.progress(course);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showCourseDetails(course),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                _courseArtwork(course, height: 142),
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      course.category,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 16,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    course.instructor,
                    style: const TextStyle(
                      color: Color(0xFF758196),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      const Icon(
                        Icons.play_lesson_outlined,
                        size: 16,
                        color: AppTheme.blue,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${course.lessons.length} lessons',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF68758A),
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: AppTheme.orange,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          course.duration,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF68758A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (enrolled)
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: AppTheme.blue,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  if (enrolled) ...[
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(8),
                      backgroundColor: const Color(0xFFEAF0F8),
                      color: AppTheme.blue,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _courseArtwork(Course course, {double? width, double height = 140}) {
    final colors = _artColors(course.category);
    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -34,
            child: Icon(
              _artIcon(course.category),
              size: height * 1.35,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Center(
            child: Icon(
              _artIcon(course.category),
              size: height * 0.44,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _artColors(String category) {
    switch (category.toLowerCase()) {
      case 'web development':
        return const [Color(0xFF185ADB), Color(0xFF37B5D9)];
      case 'mobile development':
        return const [Color(0xFF5234A5), Color(0xFF8F61D8)];
      case 'networking':
        return const [Color(0xFF087E8B), Color(0xFF39B78B)];
      case 'programming':
        return const [Color(0xFFC66519), Color(0xFFED9A35)];
      default:
        return const [Color(0xFF24457C), Color(0xFF4F86D8)];
    }
  }

  IconData _artIcon(String category) {
    switch (category.toLowerCase()) {
      case 'web development':
        return Icons.web_rounded;
      case 'mobile development':
        return Icons.phone_android_rounded;
      case 'networking':
        return Icons.hub_rounded;
      case 'programming':
        return Icons.code_rounded;
      default:
        return Icons.memory_rounded;
    }
  }

  Widget _emptyCard({
    required IconData icon,
    required String title,
    required String message,
    required String actionText,
    required VoidCallback onAction,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 42, color: AppTheme.blue),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF758196)),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onAction, child: Text(actionText)),
        ],
      ),
    ),
  );

  Widget _avatar(String name, {double size = 48}) => CircleAvatar(
    radius: size / 2,
    backgroundColor: const Color(0xFFE8EEFA),
    child: Text(
      name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
      style: TextStyle(
        color: AppTheme.navy,
        fontWeight: FontWeight.w700,
        fontSize: size * 0.38,
      ),
    ),
  );

  Widget _profileAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppTheme.blue,
  }) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 5),
    leading: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: iconColor),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: onTap,
  );

  Future<void> _showCourseDetails(Course course) async {
    var currentCourse = course;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final enrolled = widget.store.isEnrolled(currentCourse.id);
          return Dialog(
            insetPadding: const EdgeInsets.all(18),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680, maxHeight: 760),
              child: Column(
                children: [
                  _courseArtwork(currentCourse, height: 190),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  currentCourse.title,
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    final edited = await _editCourse(
                                      initial: currentCourse,
                                    );
                                    if (edited != null) {
                                      currentCourse = edited;
                                      setDialogState(() {});
                                    }
                                  } else if (action == 'delete') {
                                    final confirmed = await _confirmDelete(
                                      'Delete course?',
                                      'This will permanently delete the course and its lessons.',
                                    );
                                    if (confirmed && mounted) {
                                      await _deleteCourse(currentCourse);
                                      if (dialogContext.mounted) {
                                        Navigator.pop(dialogContext);
                                      }
                                    }
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      leading: Icon(Icons.edit_outlined),
                                      title: Text('Edit course'),
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      leading: Icon(Icons.delete_outline),
                                      title: Text('Delete course'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 14,
                            runSpacing: 8,
                            children: [
                              _detailMeta(
                                Icons.person_outline_rounded,
                                currentCourse.instructor,
                              ),
                              _detailMeta(
                                Icons.schedule_rounded,
                                currentCourse.duration,
                              ),
                              _detailMeta(
                                Icons.category_outlined,
                                currentCourse.category,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'About this course',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            currentCourse.description,
                            style: const TextStyle(
                              color: Color(0xFF68758A),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Lessons (${currentCourse.lessons.length})',
                                  style: const TextStyle(
                                    color: AppTheme.navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () async {
                                  final lesson = await _editLesson();
                                  if (lesson == null) return;
                                  currentCourse = currentCourse.copyWith(
                                    lessons: [...currentCourse.lessons, lesson],
                                  );
                                  await _saveCourse(currentCourse);
                                  setDialogState(() {});
                                },
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add lesson'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (currentCourse.lessons.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                'No lessons yet. Add the first lesson to this course.',
                                style: TextStyle(color: Color(0xFF758196)),
                              ),
                            )
                          else
                            ...currentCourse.lessons.asMap().entries.map((
                              entry,
                            ) {
                              final index = entry.key;
                              final lesson = entry.value;
                              final completed = widget.store.isLessonComplete(
                                currentCourse.id,
                                lesson.id,
                              );
                              return Card(
                                color: const Color(0xFFF7F9FC),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 14,
                                    right: 4,
                                  ),
                                  leading: enrolled
                                      ? Checkbox(
                                          value: completed,
                                          onChanged: (_) async {
                                            await widget.store
                                                .toggleLessonComplete(
                                                  currentCourse.id,
                                                  lesson.id,
                                                );
                                            if (mounted) {
                                              setState(() {});
                                              setDialogState(() {});
                                            }
                                          },
                                        )
                                      : CircleAvatar(
                                          radius: 17,
                                          backgroundColor: const Color(
                                            0xFFE8EEFA,
                                          ),
                                          child: Text(
                                            '${index + 1}',
                                            style: const TextStyle(
                                              color: AppTheme.blue,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                  title: Text(
                                    lesson.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    lesson.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: PopupMenuButton<String>(
                                    onSelected: (action) async {
                                      if (action == 'view') {
                                        await _viewLesson(lesson);
                                      } else if (action == 'edit') {
                                        final edited = await _editLesson(
                                          initial: lesson,
                                        );
                                        if (edited != null) {
                                          final lessons = [
                                            ...currentCourse.lessons,
                                          ];
                                          lessons[index] = edited;
                                          currentCourse = currentCourse
                                              .copyWith(lessons: lessons);
                                          await _saveCourse(currentCourse);
                                          setDialogState(() {});
                                        }
                                      } else if (action == 'delete') {
                                        final confirmed = await _confirmDelete(
                                          'Delete lesson?',
                                          'This lesson and its completion status will be removed.',
                                        );
                                        if (!confirmed) return;
                                        final lessons = [
                                          ...currentCourse.lessons,
                                        ]..removeAt(index);
                                        currentCourse = currentCourse.copyWith(
                                          lessons: lessons,
                                        );
                                        await _saveCourse(currentCourse);
                                        widget.store.completedLessons.remove(
                                          '${currentCourse.id}:${lesson.id}',
                                        );
                                        await widget.store.saveProgress();
                                        if (mounted) setState(() {});
                                        setDialogState(() {});
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'view',
                                        child: Text('View lesson'),
                                      ),
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit lesson'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete lesson'),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _viewLesson(lesson),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Close'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () async {
                              await widget.store.toggleEnrollment(
                                currentCourse.id,
                              );
                              if (mounted) setState(() {});
                              setDialogState(() {});
                            },
                            icon: Icon(
                              enrolled
                                  ? Icons.bookmark_remove_outlined
                                  : Icons.bookmark_add_outlined,
                              size: 18,
                            ),
                            label: Text(
                              enrolled ? 'Leave course' : 'Enroll now',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _detailMeta(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: AppTheme.blue),
      const SizedBox(width: 5),
      Text(
        text,
        style: const TextStyle(color: Color(0xFF68758A), fontSize: 12),
      ),
    ],
  );

  Future<void> _viewLesson(Lesson lesson) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(lesson.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lesson.description),
            if (lesson.resourceUrl.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                'Lesson resource',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              SelectableText(
                lesson.resourceUrl,
                style: const TextStyle(color: AppTheme.blue),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: lesson.resourceUrl),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Resource link copied.')),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy link'),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );

  Future<Course?> _editCourse({Course? initial}) =>
      showDialog<Course>(
        context: context,
        builder: (_) => _CourseEditor(course: initial),
      ).then((course) async {
        if (course != null) await _saveCourse(course);
        return course;
      });

  Future<Lesson?> _editLesson({Lesson? initial}) => showDialog<Lesson>(
    context: context,
    builder: (_) => _LessonEditor(lesson: initial),
  );

  Future<void> _saveCourse(Course course) async {
    final courses = [...widget.store.courses];
    final index = courses.indexWhere((item) => item.id == course.id);
    if (index < 0) {
      courses.add(course);
    } else {
      courses[index] = course;
    }
    widget.store.courses = courses;
    await widget.store.saveCourses();
    if (mounted) setState(() {});
  }

  Future<void> _deleteCourse(Course course) async {
    widget.store.courses = widget.store.courses
        .where((item) => item.id != course.id)
        .toList();
    widget.store.enrollments.remove(course.id);
    widget.store.completedLessons.removeWhere(
      (key) => key.startsWith('${course.id}:'),
    );
    await widget.store.saveCourses();
    await widget.store.saveProgress();
    if (mounted) setState(() {});
  }

  Future<bool> _confirmDelete(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB42318),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _editProfile() async {
    final controller = TextEditingController(text: widget.learner.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = controller.text.trim();
              if (value.isNotEmpty) Navigator.pop(context, value);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    await widget.onLearnerUpdated(widget.learner.copyWith(name: name.trim()));
  }

  Future<void> _changePassword() async {
    final formKey = GlobalKey<FormState>();
    final oldPassword = TextEditingController();
    final newPassword = TextEditingController();
    final confirmPassword = TextEditingController();
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change password'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: oldPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current password',
                ),
                validator: (value) => (value?.isEmpty ?? true)
                    ? 'Enter your current password.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: newPassword,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
                validator: (value) => (value?.length ?? 0) < 6
                    ? 'Use at least 6 characters.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                ),
                validator: (value) => value != newPassword.text
                    ? 'Passwords do not match.'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, (oldPassword.text, newPassword.text));
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    oldPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
    if (result == null || !mounted) return;
    final error = await widget.store.changePassword(
      widget.learner,
      result.$1,
      result.$2,
    );
    if (!mounted) return;
    if (error == null && widget.store.currentLearner != null) {
      await widget.onLearnerUpdated(widget.store.currentLearner!);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Password updated successfully.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _StatData {
  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _CourseEditor extends StatefulWidget {
  const _CourseEditor({this.course});

  final Course? course;

  @override
  State<_CourseEditor> createState() => _CourseEditorState();
}

class _CourseEditorState extends State<_CourseEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _instructor;
  late final TextEditingController _category;
  late final TextEditingController _duration;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.course?.title ?? '');
    _description = TextEditingController(
      text: widget.course?.description ?? '',
    );
    _instructor = TextEditingController(text: widget.course?.instructor ?? '');
    _category = TextEditingController(text: widget.course?.category ?? '');
    _duration = TextEditingController(text: widget.course?.duration ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _instructor.dispose();
    _category.dispose();
    _duration.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value?.trim().isNotEmpty == true ? null : 'This field is required.';

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final current = widget.course;
    final course = Course(
      id: current?.id ?? 'course-${DateTime.now().microsecondsSinceEpoch}',
      title: _title.text.trim(),
      description: _description.text.trim(),
      instructor: _instructor.text.trim(),
      category: _category.text.trim(),
      duration: _duration.text.trim(),
      lessons: current?.lessons ?? const [],
    );
    Navigator.pop(context, course);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.course == null ? 'Add course' : 'Edit course'),
    content: SizedBox(
      width: 430,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Course title'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _instructor,
                decoration: const InputDecoration(labelText: 'Instructor'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: _required,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _duration,
                decoration: const InputDecoration(
                  labelText: 'Duration',
                  hintText: 'e.g. 6 weeks',
                ),
                validator: _required,
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save course')),
    ],
  );
}

class _LessonEditor extends StatefulWidget {
  const _LessonEditor({this.lesson});

  final Lesson? lesson;

  @override
  State<_LessonEditor> createState() => _LessonEditorState();
}

class _LessonEditorState extends State<_LessonEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _resource;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.lesson?.title ?? '');
    _description = TextEditingController(
      text: widget.lesson?.description ?? '',
    );
    _resource = TextEditingController(text: widget.lesson?.resourceUrl ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _resource.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      value?.trim().isNotEmpty == true ? null : 'This field is required.';

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Lesson(
        id:
            widget.lesson?.id ??
            'lesson-${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        description: _description.text.trim(),
        resourceUrl: _resource.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.lesson == null ? 'Add lesson' : 'Edit lesson'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Lesson title'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Lesson description or content',
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _resource,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Video or resource URL (optional)',
                prefixIcon: Icon(Icons.link_rounded),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                final uri = Uri.tryParse(text);
                if (uri == null ||
                    !uri.hasScheme ||
                    !['http', 'https'].contains(uri.scheme.toLowerCase())) {
                  return 'Enter a valid http or https link.';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save lesson')),
    ],
  );
}
