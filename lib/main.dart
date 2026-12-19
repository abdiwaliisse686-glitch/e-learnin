import 'package:flutter/material.dart';
import 'package:flutter_application_4/models/learner.dart';
import 'package:flutter_application_4/screens/app_shell.dart';
import 'package:flutter_application_4/screens/auth_screen.dart';
import 'package:flutter_application_4/services/local_store.dart';
import 'package:flutter_application_4/utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MustafLearningApp());
}

class MustafLearningApp extends StatefulWidget {
  const MustafLearningApp({super.key});

  @override
  State<MustafLearningApp> createState() => _MustafLearningAppState();
}

class _MustafLearningAppState extends State<MustafLearningApp> {
  final LocalStore _store = LocalStore();
  Learner? _learner;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _store.initialize();
    if (!mounted) return;
    setState(() {
      _learner = _store.currentLearner;
      _ready = true;
    });
  }

  Future<String?> _authenticate(String email, String password) async {
    final learner = await _store.login(email, password);
    if (learner == null) return 'Email or password is incorrect.';
    if (!mounted) return null;
    setState(() => _learner = learner);
    return null;
  }

  Future<String?> _register(String name, String email, String password) async {
    try {
      final learner = await _store.register(name, email, password);
      if (!mounted) return null;
      setState(() => _learner = learner);
      return null;
    } on StateError catch (error) {
      return error.message;
    }
  }

  Future<void> _updateLearner(Learner learner) async {
    await _store.updateLearner(learner);
    if (mounted) setState(() => _learner = learner);
  }

  Future<void> _logout() async {
    await _store.logout();
    if (mounted) setState(() => _learner = null);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mustaf E-Learning',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: !_ready
          ? const _LoadingScreen()
          : _learner == null
          ? AuthScreen(onLogin: _authenticate, onRegister: _register)
          : LearningShell(
              key: ValueKey(_learner!.email),
              learner: _learner!,
              store: _store,
              onLogout: _logout,
              onLearnerUpdated: _updateLearner,
            ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
