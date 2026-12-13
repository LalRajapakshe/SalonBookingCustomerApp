import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'activate_account_screen.dart';
import 'customer_auth_api.dart';
import 'reset_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.auth});

  final CustomerAuthApi? auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _tenantCodeController = TextEditingController();

  bool _obscurePassword = true;
  bool _saving = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _tenantCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final signedIn = await (widget.auth ?? CustomerAuthApi()).login(
        username: _usernameController.text,
        password: _passwordController.text,
        tenantCode: _tenantCodeController.text,
      );
      if (!mounted) return;
      AppScope.read(context).signIn(signedIn);
      final navigator = Navigator.of(context);
      if (navigator.canPop()) {
        navigator.pop(true);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackground,
        elevation: 0,
        title: const Text('Sign in'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          children: [
            Text('Welcome back', style: AppTextStyles.display.copyWith(fontSize: 28)),
            const SizedBox(height: 8),
            const Text(
              'Sign in with your mobile number and the password you chose when you activated your account.',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: AppDecorations.surface(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const Key('login-username'),
                      controller: _usernameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Username is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('login-password'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Password is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('login-tenant'),
                      controller: _tenantCodeController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Salon code',
                        hintText: 'Only if your username is used by more than one salon',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                      onFieldSubmitted: (_) => _saving ? null : _submit(),
                    ),
                    if (_notice != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _notice!,
                        style: AppTextStyles.body.copyWith(color: AppColors.heading),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: AppTextStyles.body.copyWith(color: AppColors.hotPink),
                      ),
                    ],
                    const SizedBox(height: 20),
                    AppPrimaryButton(
                      label: _saving ? 'Signing in…' : 'Sign in',
                      onPressed: _saving ? null : _submit,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      key: const Key('forgot-password'),
                      onPressed: _saving
                          ? null
                          : () async {
                              final reset = await Navigator.of(context).push<bool>(
                                MaterialPageRoute<bool>(
                                  builder: (_) => ResetPasswordScreen(auth: widget.auth),
                                ),
                              );
                              if (!mounted || reset != true) return;
                              setState(() {
                                _error = null;
                                _notice = 'Your password was changed. Sign in with the new password.';
                              });
                            },
                      child: const Text('Forgot Password?'),
                    ),
                    TextButton(
                      key: const Key('activate-account'),
                      onPressed: _saving
                          ? null
                          : () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ActivateAccountScreen(auth: widget.auth),
                                ),
                              );
                            },
                      child: const Text('Activate account'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
