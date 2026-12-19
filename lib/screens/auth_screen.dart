import 'package:flutter/material.dart';
import 'package:flutter_application_4/utils/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    required this.onLogin,
    required this.onRegister,
    super.key,
  });

  final Future<String?> Function(String email, String password) onLogin;
  final Future<String?> Function(String name, String email, String password)
  onRegister;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isRegistering = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final message = _isRegistering
        ? await widget.onRegister(
            _nameController.text,
            _emailController.text,
            _passwordController.text,
          )
        : await widget.onLogin(_emailController.text, _passwordController.text);
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.length < 6) {
      return 'Use at least 6 characters.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(child: _brandPanel()),
                        const SizedBox(width: 56),
                        SizedBox(width: 390, child: _formPanel()),
                      ],
                    )
                  : _formPanel(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brandPanel() => Container(
    height: 560,
    padding: const EdgeInsets.all(44),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.navy, Color(0xFF203D70)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(32),
    ),
    child: Stack(
      children: [
        Positioned(
          right: -30,
          bottom: -30,
          child: Icon(
            Icons.auto_stories_rounded,
            size: 260,
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _brandMark(light: true),
            const Spacer(),
            const Text(
              'Make room for\nyour next big idea.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 38,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Learn at your own pace with thoughtfully designed courses and lessons.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 16,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            const _Benefit(
              icon: Icons.download_done_rounded,
              text: 'Learn anywhere, even offline',
            ),
            const SizedBox(height: 14),
            const _Benefit(
              icon: Icons.track_changes_rounded,
              text: 'See your progress as you go',
            ),
          ],
        ),
      ],
    ),
  );

  Widget _formPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (MediaQuery.sizeOf(context).width < 850) ...[
        Center(child: _brandMark()),
        const SizedBox(height: 40),
      ],
      Text(
        _isRegistering ? 'Create your account' : 'Welcome back',
        style: Theme.of(context).textTheme.headlineMedium
            ?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.navy),
      ),
      const SizedBox(height: 8),
      Text(
        _isRegistering
            ? 'Start your learning journey today.'
            : 'Sign in to pick up where you left off.',
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: const Color(0xFF68758A)),
      ),
      const SizedBox(height: 30),
      Form(
        key: _formKey,
        child: Column(
          children: [
            if (_isRegistering) ...[
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) => (value?.trim().isEmpty ?? true)
                    ? 'Enter your full name.'
                    : null,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: _validateEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: [
                _isRegistering
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: _validatePassword,
            ),
            if (_isRegistering) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscurePassword,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  prefixIcon: Icon(Icons.verified_user_outlined),
                ),
                validator: (value) => value != _passwordController.text
                    ? 'Passwords do not match.'
                    : null,
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 24),
      SizedBox(
        height: 52,
        child: FilledButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_isRegistering ? 'Create account' : 'Sign in'),
        ),
      ),
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            _isRegistering ? 'Already have an account? ' : 'New to Mustaf? ',
            style: const TextStyle(color: Color(0xFF68758A)),
          ),
          TextButton(
            onPressed: () => setState(() => _isRegistering = !_isRegistering),
            child: Text(_isRegistering ? 'Sign in' : 'Create account'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      const Text(
        'Your learning data stays on this device.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF8792A5), fontSize: 12),
      ),
    ],
  );

  Widget _brandMark({bool light = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: light ? Colors.white : AppTheme.navy,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.school_rounded,
          color: light ? AppTheme.navy : Colors.white,
          size: 25,
        ),
      ),
      const SizedBox(width: 12),
      Text(
        'Mustaf',
        style: TextStyle(
          color: light ? Colors.white : AppTheme.navy,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      const SizedBox(width: 5),
      Text(
        'LEARNING',
        style: TextStyle(
          color: light ? Colors.white70 : AppTheme.blue,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    ],
  );
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: const Color(0xFF8FBBFF)),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(color: Colors.white70)),
    ],
  );
}
