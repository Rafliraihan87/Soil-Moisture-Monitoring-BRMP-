import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

enum AuthMode { login, register, forgot }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.login;

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _rememberMe = true;
  bool _agreeTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _isSuccessState = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(AuthMode target) {
    setState(() {
      _mode = target;
      _errorMessage = null;
      _isSuccessState = false;
      _isLoading = false;
    });
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password is too weak (minimum 6 characters).';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _errorMessage = null);

    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorMessage = 'Please enter a valid email address.');
      return;
    }

    if (_mode == AuthMode.register && _nameCtrl.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter your full name.');
      return;
    }

    if (_mode != AuthMode.forgot && password.length < 6) {
      setState(() => _errorMessage = 'Password must be at least 6 characters.');
      return;
    }

    if (_mode == AuthMode.register) {
      if (password != _confirmCtrl.text) {
        setState(() => _errorMessage = 'Passwords do not match.');
        return;
      }
      if (!_agreeTerms) {
        setState(() => _errorMessage = 'Please agree to the Terms and Conditions.');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final auth = FirebaseAuth.instance;

      if (_mode == AuthMode.login) {
        final cred = await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('citrisoil_remember_me', _rememberMe);
        await prefs.setString('citrisoil_user_email', email);
        if (cred.user?.displayName != null && cred.user!.displayName!.isNotEmpty) {
          await prefs.setString('citrisoil_user_name', cred.user!.displayName!);
        }
        if (!mounted) return;
        _goToHome();
        return;
      } else if (_mode == AuthMode.register) {
        final fullName = _nameCtrl.text.trim();
        final cred = await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        await cred.user?.updateDisplayName(fullName);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('citrisoil_user_name', fullName);
        await prefs.setString('citrisoil_user_email', email);
      } else {
        await auth.sendPasswordResetEmail(email: email);
      }

      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isSuccessState = true;
      });
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _mapFirebaseError(e.code);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred. Please try again.';
      });
    }
  }

  Future<void> _goToHome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('citrisoil_remember_me', _rememberMe);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_mode != AuthMode.login) ...[
                GestureDetector(
                  onTap: () => _switchMode(AuthMode.login),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 18, color: leaf),
                      const SizedBox(width: 6),
                      Text(
                        'Back to sign in',
                        style: TextStyle(color: leaf, fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ] else
                const SizedBox(height: 16),

              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.lightBotanical,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.eco_outlined, color: AppColors.darkLeaf, size: 26),
              ),
              const SizedBox(height: 18),

              Text(
                _mode == AuthMode.login
                    ? '01 / AUTHENTICATION'
                    : (_mode == AuthMode.register ? '01 / NEW ACCOUNT' : '01 / RECOVERY'),
                style: AppTheme.monoStyle(context, size: 10, color: leaf),
              ),
              const SizedBox(height: 4),
              Text(
                _mode == AuthMode.login
                    ? 'Welcome back'
                    : (_mode == AuthMode.register ? 'Create account' : 'Forgot password'),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                _mode == AuthMode.login
                    ? 'Sign in to access CitriSoil monitoring.'
                    : (_mode == AuthMode.register
                        ? 'Register an account to use the monitoring instrument.'
                        : 'Enter your email address to reset your password.'),
                style: TextStyle(fontSize: 13.5, color: muted, height: 1.4),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border),
                ),
                child: _isSuccessState ? _buildSuccessCard(context, leaf, muted) : _buildForm(context, leaf, muted),
              ),

              const SizedBox(height: 24),

              if (_mode == AuthMode.login)
                Center(
                  child: GestureDetector(
                    onTap: () => _switchMode(AuthMode.register),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 13.5, color: muted),
                        children: [
                          const TextSpan(text: 'Don’t have an account? '),
                          TextSpan(
                            text: 'Create account',
                            style: TextStyle(color: leaf, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_mode == AuthMode.register && !_isSuccessState)
                Center(
                  child: GestureDetector(
                    onTap: () => _switchMode(AuthMode.login),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 13.5, color: muted),
                        children: [
                          const TextSpan(text: 'Already have an account? '),
                          TextSpan(
                            text: 'Sign in',
                            style: TextStyle(color: leaf, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessCard(BuildContext context, Color leaf, Color muted) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRegister = _mode == AuthMode.register;
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(Icons.check_rounded, color: leaf, size: 28),
        ),
        const SizedBox(height: 16),
        Text(
          isRegister ? 'Account created' : 'Reset link sent',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          isRegister
              ? 'Your CitriSoil profile is ready. Continue to the monitoring dashboard.'
              : 'Password reset instructions have been sent to ${_emailCtrl.text.trim()}.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: muted, height: 1.4),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isRegister ? _goToHome : () => _switchMode(AuthMode.login),
            style: ElevatedButton.styleFrom(
              backgroundColor: leaf,
              foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              isRegister ? 'Continue to CitriSoil' : 'Back to sign in',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, Color leaf, Color muted) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline_rounded, size: 18, color: citrus),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(fontSize: 12.5, color: citrus, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        if (_mode == AuthMode.register) ...[
          _fieldLabel(context, 'FULL NAME'),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Alex Rivera',
              prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 16),
        ],

        _fieldLabel(context, 'EMAIL ADDRESS'),
        const SizedBox(height: 6),
        TextField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'alex@example.com',
            prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
          ),
        ),

        if (_mode != AuthMode.forgot) ...[
          const SizedBox(height: 16),
          _fieldLabel(context, 'PASSWORD'),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
        ],

        if (_mode == AuthMode.register) ...[
          const SizedBox(height: 16),
          _fieldLabel(context, 'CONFIRM PASSWORD'),
          const SizedBox(height: 6),
          TextField(
            controller: _confirmCtrl,
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              hintText: '••••••••',
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
        ],

        const SizedBox(height: 14),

        if (_mode == AuthMode.login)
          Row(
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: _rememberMe,
                  activeColor: leaf,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onChanged: (val) => setState(() => _rememberMe = val ?? true),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => setState(() => _rememberMe = !_rememberMe),
                child: const Text('Remember me', style: TextStyle(fontSize: 13)),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _switchMode(AuthMode.forgot),
                child: Text(
                  'Forgot password?',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: leaf),
                ),
              ),
            ],
          )
        else if (_mode == AuthMode.register)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 22,
                height: 22,
                child: Checkbox(
                  value: _agreeTerms,
                  activeColor: leaf,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onChanged: (val) => setState(() => _agreeTerms = val ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _agreeTerms = !_agreeTerms),
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 12.5, color: muted, height: 1.35),
                      children: [
                        const TextSpan(text: 'I agree to the '),
                        TextSpan(
                          text: 'Terms and Conditions',
                          style: TextStyle(color: leaf, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: leaf,
              foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: isDark ? AppColors.darkCanvas : Colors.white,
                    ),
                  )
                : Text(
                    _mode == AuthMode.login
                        ? 'Sign in'
                        : (_mode == AuthMode.register ? 'Create account' : 'Send reset link'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _fieldLabel(BuildContext context, String text) {
    return Text(text, style: AppTheme.monoStyle(context, size: 10));
  }
}