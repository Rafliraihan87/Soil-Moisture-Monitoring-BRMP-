import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/device_service.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

enum AuthMode { login, register, forgotPassword }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  AuthMode _mode = AuthMode.login;

  // State untuk tahap sukses & loading
  bool _isLoading = false;
  bool _isSuccessState = false;
  String? _networkErrorBanner;

  // Field Controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  // Visibilitas & Checkbox
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _rememberMe = false;
  bool _agreeTerms = false;

  // Pesan error validasi per field
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _switchMode(AuthMode newMode) {
    setState(() {
      _mode = newMode;
      _isLoading = false;
      _isSuccessState = false;
      _networkErrorBanner = null;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });
  }

  void _fillSampleDetails() {
    setState(() {
      _networkErrorBanner = null;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;

      if (_mode == AuthMode.login) {
        _emailCtrl.text = 'alex@example.com';
        _passwordCtrl.text = 'citrisoil123';
      } else if (_mode == AuthMode.register) {
        _nameCtrl.text = 'Alex Rivera';
        _emailCtrl.text = 'alex@example.com';
        _passwordCtrl.text = 'citrisoil123';
        _confirmCtrl.text = 'citrisoil123';
        _agreeTerms = true;
      } else {
        _emailCtrl.text = 'alex@example.com';
      }
    });
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  }

  Future<void> _submit() async {
    setState(() {
      _networkErrorBanner = null;
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });

    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    bool hasError = false;

    if (_mode == AuthMode.register && name.isEmpty) {
      _nameError = 'Enter your full name.';
      hasError = true;
    }

    if (email.isEmpty) {
      _emailError = 'Enter your email address.';
      hasError = true;
    } else if (!_isValidEmail(email)) {
      _emailError = 'Enter a valid email address.';
      hasError = true;
    }

    if (_mode == AuthMode.login) {
      if (pass.isEmpty) {
        _passwordError = 'Enter your password.';
        hasError = true;
      }
    } else if (_mode == AuthMode.register) {
      if (pass.isEmpty) {
        _passwordError = 'Create a password.';
        hasError = true;
      } else if (pass.length < 8) {
        _passwordError = 'Use at least 8 characters.';
        hasError = true;
      }

      if (confirm.isEmpty) {
        _confirmError = 'Re-enter your password.';
        hasError = true;
      } else if (confirm != pass) {
        _confirmError = "Passwords don't match.";
        hasError = true;
      }

      if (!_agreeTerms) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please agree to the Terms and Conditions.')),
        );
        hasError = true;
      }
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() => _isLoading = true);

    // Simulasi proses autentikasi (ganti dengan FirebaseAuth saat siap)
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    if (_mode == AuthMode.login && pass == 'wrongpass') {
      setState(() {
        _isLoading = false;
        _passwordError = 'Email or password is incorrect. Try again.';
      });
      return;
    }

    if (_mode == AuthMode.login) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('citrisoil_logged_in', true);
      await prefs.setBool('citrisoil_remember_me', _rememberMe);
      await prefs.setString('citrisoil_user_email', email);

      if (!mounted) return;
      _goToHome();
      return;
    }

    setState(() {
      _isLoading = false;
      _isSuccessState = true;
    });
  }

  void _goToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final leaf = isDark ? AppColors.darkLeaf : AppColors.lightLeaf;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back link khusus mode Forgot Password
              if (_mode == AuthMode.forgotPassword) ...[
                GestureDetector(
                  onTap: () => _switchMode(AuthMode.login),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_rounded, size: 16, color: leaf),
                      const SizedBox(width: 6),
                      Text(
                        'Back to login',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: leaf),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Hero Botanical Header Card
              _buildBrandCard(context),
              const SizedBox(height: 22),

              // JIKA SUDAH BERHASIL (Success State Card)
              if (_isSuccessState)
                _buildSuccessView(context, leaf, surface, border, muted)
              else ...[
                // Judul & Subjudul Halaman
                Text(
                  _mode == AuthMode.login
                      ? 'Welcome back'
                      : (_mode == AuthMode.register ? 'Create account' : 'Forgot password?'),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  _mode == AuthMode.login
                      ? 'Log in to see your latest soil readings and saved measurements.'
                      : (_mode == AuthMode.register
                          ? 'Set up your account to access CitriSoil Monitor.'
                          : "Enter the email address you registered with. We'll send instructions to reset your password."),
                  style: TextStyle(fontSize: 13, height: 1.4, color: muted),
                ),
                const SizedBox(height: 18),

                // Banner Error Koneksi (Jika ada)
                if (_networkErrorBanner != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCitrusSoft : AppColors.lightCitrusSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: citrus.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 18, color: citrus),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _networkErrorBanner!,
                            style: TextStyle(fontSize: 12, color: citrus, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Form Fields
                if (_mode == AuthMode.register) ...[
                  _buildTextField(
                    label: 'Full name',
                    hint: 'e.g. Alex Rivera',
                    controller: _nameCtrl,
                    errorText: _nameError,
                  ),
                  const SizedBox(height: 14),
                ],

                _buildTextField(
                  label: 'Email address',
                  hint: 'name@example.com',
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  errorText: _emailError,
                ),

                if (_mode != AuthMode.forgotPassword) ...[
                  const SizedBox(height: 14),
                  _buildTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    controller: _passwordCtrl,
                    obscureText: _obscurePass,
                    errorText: _passwordError,
                    helperText: _mode == AuthMode.register && _passwordError == null
                        ? 'At least 8 characters.'
                        : null,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 18,
                        color: muted,
                      ),
                      onPressed: () => setState(() => _obscurePass = !_obscurePass),
                    ),
                  ),
                ],

                if (_mode == AuthMode.register) ...[
                  const SizedBox(height: 14),
                  _buildTextField(
                    label: 'Confirm password',
                    hint: 'Re-enter your password',
                    controller: _confirmCtrl,
                    obscureText: _obscureConfirm,
                    errorText: _confirmError,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        size: 18,
                        color: muted,
                      ),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                ],

                const SizedBox(height: 14),

                // Baris Remember me + Forgot password (khusus Login)
                if (_mode == AuthMode.login)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (v) => setState(() => _rememberMe = v ?? false),
                                activeColor: leaf,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('Remember me', style: TextStyle(fontSize: 12.5)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _switchMode(AuthMode.forgotPassword),
                        child: Text(
                          'Forgot password?',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: leaf),
                        ),
                      ),
                    ],
                  ),

                // Checkbox Terms & Conditions (khusus Register)
                if (_mode == AuthMode.register)
                  GestureDetector(
                    onTap: () => setState(() => _agreeTerms = !_agreeTerms),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: _agreeTerms,
                            onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                            activeColor: leaf,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'I agree to the Terms and Conditions.',
                            style: TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 18),

                // Primary Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: leaf,
                      disabledBackgroundColor: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                      foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: leaf),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _mode == AuthMode.login
                                    ? 'Logging in...'
                                    : (_mode == AuthMode.register ? 'Creating account...' : 'Sending reset link...'),
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: leaf),
                              ),
                            ],
                          )
                        : Text(
                            _networkErrorBanner != null
                                ? 'Try again'
                                : (_mode == AuthMode.login
                                    ? 'Log in'
                                    : (_mode == AuthMode.register ? 'Create account' : 'Send reset link')),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),

                // Loading Info Box
                if (_isLoading) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 18, color: leaf),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mode == AuthMode.forgotPassword
                                    ? 'Preparing your request'
                                    : 'Checking your details',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                _mode == AuthMode.forgotPassword
                                    ? 'Please wait a moment.'
                                    : 'This should only take a moment.',
                                style: TextStyle(fontSize: 11.5, color: muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Link Switch Mode (Login <-> Register)
                if (_mode != AuthMode.forgotPassword)
                  Center(
                    child: GestureDetector(
                      onTap: () => _switchMode(_mode == AuthMode.login ? AuthMode.register : AuthMode.login),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(fontSize: 12.5, color: muted),
                          children: [
                            TextSpan(
                              text: _mode == AuthMode.login
                                  ? 'New to CitriSoil? '
                                  : 'Already have an account? ',
                            ),
                            TextSpan(
                              text: _mode == AuthMode.login ? 'Create an account' : 'Log in',
                              style: TextStyle(fontWeight: FontWeight.w700, color: leaf),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Prototype Helper ("Use sample details")
                Center(
                  child: GestureDetector(
                    onTap: _fillSampleDetails,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('PROTOTYPE ONLY ', style: AppTheme.monoStyle(context, size: 9.5)),
                        Text(
                          'Use sample details →',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: leaf),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrandCard(BuildContext context) {
    final bool isCompact = _mode == AuthMode.register || _mode == AuthMode.forgotPassword;
    final String badgeText = _mode == AuthMode.login
        ? '01 / ACCOUNT ACCESS'
        : (_mode == AuthMode.register ? '02 / REGISTER' : '03 / PASSWORD RESET');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isCompact ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.lightBotanical,
        borderRadius: BorderRadius.circular(22),
      ),
      child: isCompact
          ? Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.eco_outlined, color: AppColors.darkLeaf, size: 20),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CitriSoil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                    Text('SOIL MONITOR', style: AppTheme.monoStyle(context, size: 9, color: Colors.white70)),
                  ],
                ),
                const Spacer(),
                Text(badgeText, style: AppTheme.monoStyle(context, size: 9.5, color: AppColors.darkLeaf)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.eco_outlined, color: AppColors.darkLeaf, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('CitriSoil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        Text('SOIL MONITOR', style: AppTheme.monoStyle(context, size: 9.5, color: Colors.white70)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const CircleAvatar(radius: 3.5, backgroundColor: AppColors.darkCitrus),
                    const SizedBox(width: 8),
                    Text(badgeText, style: AppTheme.monoStyle(context, size: 10, color: AppColors.darkLeaf)),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildSuccessView(BuildContext context, Color leaf, Color surface, Color border, Color muted) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final IconData icon = _mode == AuthMode.forgotPassword ? Icons.mail_outline_rounded : Icons.check_rounded;
    final String tag = _mode == AuthMode.login
        ? 'LOGIN COMPLETE'
        : (_mode == AuthMode.register ? 'REGISTRATION COMPLETE' : 'RESET REQUESTED');
    final String title = _mode == AuthMode.login
        ? "You're logged in"
        : (_mode == AuthMode.register ? 'Account created' : 'Check your inbox');
    final String desc = _mode == AuthMode.login
        ? 'You can now see your latest soil readings and saved measurements.'
        : (_mode == AuthMode.register
            ? 'Your CitriSoil account is ready. Log in to get started.'
            : "If an account exists for ${_emailCtrl.text.trim()}, you'll receive a password reset link.");
    final String btnLabel = _mode == AuthMode.login ? 'Go to Home' : 'Return to login';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkLeafSoft : AppColors.lightLeafSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: leaf, size: 22),
              ),
              const SizedBox(height: 16),
              Text(tag, style: AppTheme.monoStyle(context, size: 10, color: leaf)),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(desc, style: TextStyle(fontSize: 13, height: 1.4, color: muted)),
            ],
          ),
        ),
        if (_mode == AuthMode.forgotPassword) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: leaf),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Haven't received it?", style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                      Text('Check your spam folder or try another email address.', style: TextStyle(fontSize: 11.5, color: muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () {
              if (_mode == AuthMode.login) {
                _goToHome();
              } else {
                _switchMode(AuthMode.login);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: leaf,
              foregroundColor: isDark ? AppColors.darkCanvas : Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(btnLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
        if (_mode == AuthMode.forgotPassword) ...[
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => setState(() => _isSuccessState = false),
            child: Text(
              'Use a different email',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: leaf),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? errorText,
    String? helperText,
    Widget? suffixIcon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final citrus = isDark ? AppColors.darkCitrus : AppColors.lightCitrus;
    final muted = isDark ? AppColors.darkMuted : AppColors.lightMuted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: errorText != null ? citrus : border, width: errorText != null ? 1.4 : 1),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: muted.withOpacity(0.6), fontSize: 13.5),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              suffixIcon: suffixIcon,
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Text(errorText, style: TextStyle(fontSize: 11.5, color: citrus, fontWeight: FontWeight.w500)),
        ] else if (helperText != null) ...[
          const SizedBox(height: 5),
          Text(helperText, style: TextStyle(fontSize: 11.5, color: muted)),
        ],
      ],
    );
  }
}