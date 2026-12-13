import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'customer_auth_api.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.auth});

  final CustomerAuthApi? auth;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _tenantCodeController = TextEditingController();

  bool _codeSent = false;
  bool _obscurePassword = true;
  bool _saving = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _mobileController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _tenantCodeController.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
      _notice = null;
    });
    try {
      final message = await (widget.auth ?? CustomerAuthApi()).requestPasswordReset(
        mobileNo: _mobileController.text,
        tenantCode: _tenantCodeController.text,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _codeSent = true;
        _notice = message;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await (widget.auth ?? CustomerAuthApi()).resetPassword(
        mobileNo: _mobileController.text,
        resetCode: _codeController.text,
        password: _passwordController.text,
        tenantCode: _tenantCodeController.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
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
        title: const Text('Reset password'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          children: [
            Text('Forgot your password?', style: AppTextStyles.display.copyWith(fontSize: 28)),
            const SizedBox(height: 8),
            const Text(
              'Enter the mobile number you used to activate your account. If it matches an activated account, WhatsApp sends a one-time reset code. Pending accounts still use activation.',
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
                      key: const Key('reset-mobile'),
                      controller: _mobileController,
                      enabled: !_codeSent && !_saving,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Mobile number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Mobile number is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('reset-tenant'),
                      controller: _tenantCodeController,
                      enabled: !_saving,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Salon code',
                        hintText: 'Only if your mobile number is used by more than one salon',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                      onFieldSubmitted: (_) => _saving || _codeSent ? null : _requestCode(),
                    ),
                    if (_codeSent) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('reset-code'),
                        controller: _codeController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Reset code',
                          prefixIcon: Icon(Icons.sms_outlined),
                        ),
                        validator: (value) {
                          if (!_codeSent) return null;
                          if (value == null || value.trim().isEmpty) return 'Reset code is required';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('reset-password'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'New password',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (!_codeSent) return null;
                          if (value == null || value.length < 8) return 'Password must be at least 8 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const Key('reset-confirm'),
                        controller: _confirmController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                        validator: (value) {
                          if (!_codeSent) return null;
                          if (value != _passwordController.text) return 'Passwords do not match';
                          return null;
                        },
                        onFieldSubmitted: (_) => _saving ? null : _submit(),
                      ),
                    ],
                    if (_notice != null) ...[
                      const SizedBox(height: 14),
                      Text(_notice!, style: AppTextStyles.body),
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
                      key: Key(_codeSent ? 'reset-submit' : 'reset-request'),
                      label: _saving
                          ? 'Please wait…'
                          : _codeSent
                              ? 'Set new password'
                              : 'Send reset code',
                      onPressed: _saving ? null : (_codeSent ? _submit : _requestCode),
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
