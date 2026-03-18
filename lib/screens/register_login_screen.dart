import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
import '../services/auth_service.dart';
import '../widgets/animated_widgets.dart';

enum AuthMode { register, login }

class RegisterLoginScreen extends ConsumerStatefulWidget {
  final AuthMode initialMode;

  const RegisterLoginScreen({Key? key, this.initialMode = AuthMode.register})
      : super(key: key);

  @override
  ConsumerState<RegisterLoginScreen> createState() =>
      _RegisterLoginScreenState();
}

class _RegisterLoginScreenState extends ConsumerState<RegisterLoginScreen> {
  late AuthMode _mode;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  late final FocusNode _emailFocus;
  bool _showPassword = false;
  bool _showConfirmPassword = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _emailFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _handleAuth() async {
    // Basic client-side validation
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }
    if (_mode == AuthMode.register) {
      if (_nameController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter your full name'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Passwords do not match'),
            backgroundColor: AppTheme.danger,
          ),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      if (_mode == AuthMode.register) {
        await ref.read(authNotifierProvider.notifier).register(
              _nameController.text.trim(),
              _emailController.text.trim(),
              _passwordController.text,
              _confirmPasswordController.text,
            );
        if (mounted) context.go('/budget-setup/step1-2');
      } else {
        await ref.read(authNotifierProvider.notifier).login(
              _emailController.text.trim(),
              _passwordController.text,
            );
        if (mounted) context.go('/dashboard');
      }
    } on DioException catch (e) {
      final message =
          (e.response?.data as Map<String, dynamic>?)?['message'] as String? ??
              'Authentication failed. Please try again.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _requestPasswordReset() async {
    final emailController = TextEditingController(
      text: _emailController.text.trim(),
    );

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Reset Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your account email. If it exists, we will send a reset link.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: emailController,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'student@university.ac.tz',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final email = emailController.text.trim();
              if (email.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter your email address.'),
                    backgroundColor: AppTheme.danger,
                  ),
                );
                return;
              }
              Navigator.pop(dialogContext, email);
            },
            child: const Text('Send Reset Link'),
          ),
        ],
      ),
    );

    emailController.dispose();
    if (email == null || email.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final result = await AuthService.instance.forgotPassword(email: email);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: AppTheme.accent,
        ),
      );

      if (result.resetToken != null && result.resetToken!.isNotEmpty) {
        await _showResetPasswordDialog(initialToken: result.resetToken);
      }
    } on DioException catch (e) {
      final message =
          (e.response?.data as Map<String, dynamic>?)?['message'] as String? ??
              'Could not request password reset. Try again.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not request password reset. Try again.'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showResetPasswordDialog({String? initialToken}) async {
    final tokenController = TextEditingController(text: initialToken ?? '');
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final payload = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Reset With Token'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Paste your reset token and choose a new password.'),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: tokenController,
              decoration: const InputDecoration(
                labelText: 'Reset Token',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, {
                'token': tokenController.text.trim(),
                'newPassword': newPasswordController.text,
                'confirmPassword': confirmPasswordController.text,
              });
            },
            child: const Text('Reset Password'),
          ),
        ],
      ),
    );

    tokenController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();

    if (payload == null) return;
    if (!mounted) return;

    final token = payload['token'] ?? '';
    final newPassword = payload['newPassword'] ?? '';
    final confirmPassword = payload['confirmPassword'] ?? '';

    if (token.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in token and both password fields.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    if (newPassword.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New password must be at least 8 characters.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New password and confirmation do not match.'),
          backgroundColor: AppTheme.danger,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final message = await AuthService.instance.resetPassword(
        token: token,
        newPassword: newPassword,
      );

      if (!mounted) return;

      setState(() {
        _mode = AuthMode.login;
        _passwordController.clear();
        _confirmPasswordController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.accent,
        ),
      );
    } on DioException catch (e) {
      final message =
          (e.response?.data as Map<String, dynamic>?)?['message'] as String? ??
              'Could not reset password. The token may be invalid or expired.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Could not reset password. The token may be invalid.'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  // Header
                  Text(
                    _mode == AuthMode.register ? 'Create Account' : 'Log In',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _mode == AuthMode.register
                        ? 'Join thousands of students managing money smarter'
                        : 'Welcome back! Log in to your account',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textPrimary.withValues(alpha: 0.9),
                        ),
                  ),

                  const SizedBox(height: 24),

                  // Form fields
                  if (_mode == AuthMode.register) ...[
                    _buildFormGroup(
                      label: 'Full Name',
                      controller: _nameController,
                      placeholder: 'Amara Njoku',
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                  ],

                  _buildFormGroup(
                    label: 'University Email',
                    controller: _emailController,
                    placeholder: 'student@university.ac.tz',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),

                  _buildPasswordField(
                    label: 'Password',
                    controller: _passwordController,
                    showPassword: _showPassword,
                    textInputAction: _mode == AuthMode.register
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onSubmitted:
                        _mode == AuthMode.login ? (_) => _handleAuth() : null,
                    onVisibilityToggle: () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  ),
                  const SizedBox(height: 12),

                  if (_mode == AuthMode.register) ...[
                    _buildPasswordField(
                      label: 'Confirm Password',
                      controller: _confirmPasswordController,
                      showPassword: _showConfirmPassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleAuth(),
                      onVisibilityToggle: () {
                        setState(
                            () => _showConfirmPassword = !_showConfirmPassword);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (_mode == AuthMode.login)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _requestPasswordReset,
                          child: Text(
                            'Forgot password?',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppTheme.accent,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showResetPasswordDialog(),
                          child: Text(
                            'I have a reset token',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppTheme.textMuted,
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 20),

                  // Primary button
                  SizedBox(
                    width: double.infinity,
                    child: AnimatedButton(
                      onPressed: _handleAuth,
                      isLoading: _isLoading,
                      child: Text(
                        _mode == AuthMode.register
                            ? 'Create Account'
                            : 'Log In',
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Divider
                  Text(
                    '— or sign up with —',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),

                  const SizedBox(height: 12),

                  // Social buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Google sign-in is coming soon.'),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.border),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.g_mobiledata, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                'Google',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text('Facebook sign-in is coming soon.'),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.border),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.facebook, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'Facebook',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Toggle mode link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _mode == AuthMode.register
                            ? 'Already have an account? '
                            : 'Don\'t have an account? ',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: AppTheme.textMuted),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _mode = _mode == AuthMode.register
                                ? AuthMode.login
                                : AuthMode.register;
                          });
                        },
                        child: Text(
                          _mode == AuthMode.register ? 'Log In' : 'Sign Up',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormGroup({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 12,
              ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: keyboardType == TextInputType.emailAddress
              ? const [AutofillHints.email]
              : null,
          decoration: InputDecoration(
            hintText: placeholder,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.accent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool showPassword,
    required TextInputAction textInputAction,
    ValueChanged<String>? onSubmitted,
    required VoidCallback onVisibilityToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.textPrimary,
                fontSize: 12,
              ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          obscureText: !showPassword,
          textInputAction: textInputAction,
          autofillHints: const [AutofillHints.password],
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppTheme.accent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            suffixIcon: IconButton(
              onPressed: onVisibilityToggle,
              icon: Icon(
                showPassword ? Icons.visibility_off : Icons.visibility,
                size: 18,
                color: AppTheme.textPrimary.withValues(alpha: 0.85),
              ),
              tooltip: showPassword ? 'Hide password' : 'Show password',
            ),
          ),
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
