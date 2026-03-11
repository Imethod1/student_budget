import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../config/theme.dart';
import '../providers/providers.dart';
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
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textMuted,
                        ),
                  ),

                  const SizedBox(height: 24),

                  // Form fields
                  if (_mode == AuthMode.register) ...[
                    _buildFormGroup(
                      label: 'Full Name',
                      controller: _nameController,
                      placeholder: 'Amara Njoku',
                    ),
                    const SizedBox(height: 12),
                  ],

                  _buildFormGroup(
                    label: 'University Email',
                    controller: _emailController,
                    placeholder: 'student@university.ac.tz',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),

                  _buildPasswordField(
                    label: 'Password',
                    controller: _passwordController,
                    showPassword: _showPassword,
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
                      onVisibilityToggle: () {
                        setState(
                            () => _showConfirmPassword = !_showConfirmPassword);
                      },
                    ),
                    const SizedBox(height: 12),
                  ],

                  if (_mode == AuthMode.login)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        'Forgot password?',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.accent,
                              fontSize: 11,
                            ),
                      ),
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
                            ? 'Create Account →'
                            : 'Log In →',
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
                          onPressed: null, // TODO: Implement Google auth
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.border),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          child: Text(
                            '🔵 Google',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: null, // TODO: Implement Facebook auth
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.border),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          child: Text(
                            '📘 Facebook',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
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
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _mode = _mode == AuthMode.register
                                ? AuthMode.login
                                : AuthMode.register;
                          });
                        },
                        child: Text(
                          _mode == AuthMode.register ? 'Log In' : 'Sign Up',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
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
    required VoidCallback onVisibilityToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          obscureText: !showPassword,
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
            suffixIcon: GestureDetector(
              onTap: onVisibilityToggle,
              child: Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  showPassword ? '👁' : '👁‍🗨',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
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
