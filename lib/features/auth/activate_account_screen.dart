import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_primary_button.dart';
import 'customer_auth_api.dart';

class ActivateAccountScreen extends StatefulWidget {
  const ActivateAccountScreen({super.key, this.auth});

  final CustomerAuthApi? auth;

  @override
  State<ActivateAccountScreen> createState() => _ActivateAccountScreenState();
}

class _ActivateAccountScreenState extends State<ActivateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _tenantCodeController = TextEditingController();

  bool _obscurePassword = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _mobileController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _tenantCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final auth = widget.auth ?? CustomerAuthApi();
    try {
      await auth.activate(
        mobileNo: _mobileController.text,
        activationCode: _codeController.text,
        password: _passwordController.text,
        tenantCode: _tenantCodeController.text,
      );
      final signedIn = await auth.login(
        username: _mobileController.text,
        password: _passwordController.text,
        tenantCode: _tenantCodeController.text,
      );
      if (!mounted) return;
      AppScope.read(context).signIn(signedIn);
      final navigator = Navigator.of(context);
      navigator.pop();
      if (navigator.canPop()) navigator.pop(true);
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
        title: const Text('Activate account'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          children: [
            Text('Choose your password', style: AppTextStyles.display.copyWith(fontSize: 28)),
            const SizedBox(height: 8),
            const Text(
              'Use the mobile number from the salon and the one-time code in the WhatsApp message. Then choose your own password. The code works once.',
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
                      key: const Key('activate-mobile'),
                      controller: _mobileController,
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
                      key: const Key('activate-code'),
                      controller: _codeController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Activation code',
                        prefixIcon: Icon(Icons.sms_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return 'Activation code is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('activate-password'),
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
                        if (value == null || value.length < 8) return 'Password must be at least 8 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('activate-confirm'),
                      controller: _confirmController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Confirm password',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const Key('activate-tenant'),
                      controller: _tenantCodeController,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Salon code',
                        hintText: 'Only if your mobile number is used by more than one salon',
                        prefixIcon: Icon(Icons.storefront_outlined),
                      ),
                      onFieldSubmitted: (_) => _saving ? null : _submit(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: AppTextStyles.body.copyWith(color: AppColors.hotPink),
                      ),
                    ],
                    const SizedBox(height: 20),
                    AppPrimaryButton(
                      label: _saving ? 'Activating…' : 'Activate account',
                      onPressed: _saving ? null : _submit,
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
