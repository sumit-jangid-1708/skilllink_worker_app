import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../res/colors/app_colors.dart';
import '../../view_models/controller/auth_controller.dart';

class PasswordAuthScreen extends StatefulWidget {
  const PasswordAuthScreen({super.key});

  @override
  State<PasswordAuthScreen> createState() => _PasswordAuthScreenState();
}

class _PasswordAuthScreenState extends State<PasswordAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authController = Get.put(AuthController());
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _isSignup = false.obs;
  final _hidePassword = true.obs;
  final _hideConfirmPassword = true.obs;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                children: [
                  SizedBox(
                    height: 210,
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 35, 24, 24),
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isSignup.value
                                  ? 'Create account'
                                  : 'Welcome\nBack!',
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _isSignup.value
                                  ? 'Join SkillLink as an independent technician'
                                  : 'Sign in with your email and password',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 490),
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Obx(
                      () => Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _isSignup.value ? 'Sign up' : 'Sign in',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 20),
                            if (_isSignup.value) ...[
                              _field(
                                controller: _nameController,
                                label: 'Full name',
                                icon: Icons.person_outline,
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter your name'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              _field(
                                controller: _phoneController,
                                label: 'Phone number',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                validator: (value) => (value ?? '').length != 10
                                    ? 'Enter your 10-digit phone number'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                            ],
                            _field(
                              controller: _emailController,
                              label: 'Email address',
                              icon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) =>
                                  GetUtils.isEmail((value ?? '').trim())
                                  ? null
                                  : 'Enter a valid email address',
                            ),
                            const SizedBox(height: 14),
                            _passwordField(
                              controller: _passwordController,
                              label: 'Password',
                              hidden: _hidePassword,
                              validator: (value) => (value ?? '').length < 8
                                  ? 'Password must be at least 8 characters'
                                  : null,
                            ),
                            if (_isSignup.value) ...[
                              const SizedBox(height: 14),
                              _passwordField(
                                controller: _confirmPasswordController,
                                label: 'Confirm password',
                                hidden: _hideConfirmPassword,
                                validator: (value) =>
                                    value != _passwordController.text
                                    ? 'Passwords do not match'
                                    : null,
                              ),
                            ],
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 54,
                              child: FilledButton(
                                onPressed: _authController.isLoading.value
                                    ? null
                                    : _submit,
                                child: _authController.isLoading.value
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        _isSignup.value
                                            ? 'Create account'
                                            : 'Sign in',
                                      ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: _authController.isLoading.value
                                  ? null
                                  : () => _isSignup.toggle(),
                              child: Text(
                                _isSignup.value
                                    ? 'Already have an account? Sign in'
                                    : 'New to SkillLink? Create an account',
                              ),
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
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColor.grey50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColor.grey200),
      ),
    ),
  );

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required RxBool hidden,
    required String? Function(String?) validator,
  }) => Obx(
    () => TextFormField(
      controller: controller,
      obscureText: hidden.value,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: hidden.toggle,
          icon: Icon(
            hidden.value
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
        filled: true,
        fillColor: AppColor.grey50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColor.grey200),
        ),
      ),
    ),
  );

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isSignup.value) {
      _authController.registerWithPassword(
        fullName: _nameController.text,
        phoneNumber: _phoneController.text,
        email: _emailController.text,
        password: _passwordController.text,
        confirmPassword: _confirmPasswordController.text,
      );
    } else {
      _authController.loginWithPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }
}
