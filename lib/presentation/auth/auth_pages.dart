import 'package:flutter/material.dart';
import 'package:chargespot/application/services/app_store.dart';
import 'package:chargespot/core/theme/app_theme.dart';
import 'package:chargespot/data/models/models.dart';
import 'package:chargespot/presentation/driver/driver_shell.dart';
import 'package:chargespot/presentation/admin/admin_shell.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.store, required this.role});
  final AppStore store;
  final UserRole role;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool isForgot = false;
  bool obscure = true;
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  void submit() {
    if (!formKey.currentState!.validate()) return;
    if (isForgot) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset instructions were sent in demo mode.'),
        ),
      );
      setState(() => isForgot = false);
      return;
    }
    if (widget.role == UserRole.administrator &&
        (email.text.trim().toLowerCase() != 'admin@chargespot.com' ||
            password.text != 'admin123')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo administrator role could not be verified.'),
        ),
      );
      return;
    }
    widget.store.authenticate(email: email.text.trim(), name: name.text);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => widget.role == UserRole.driver
            ? DriverShell(store: widget.store)
            : AdminShell(store: widget.store),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    final isAdmin = widget.role == UserRole.administrator;
    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Administrator access' : 'Driver account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(narrow ? 22 : 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.green.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      isAdmin
                          ? Icons.admin_panel_settings_rounded
                          : Icons.electric_car_rounded,
                      color: AppTheme.green,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isForgot
                        ? 'Reset password'
                        : (isLogin ? 'Welcome back' : 'Create your account'),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isForgot
                        ? 'Enter your account email.'
                        : (isAdmin
                              ? 'Verified administrator access is required.'
                              : 'Charge up and start your journey.'),
                    style: const TextStyle(color: AppTheme.secondary),
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Demo: admin@chargespot.com / admin123',
                      style: TextStyle(fontSize: 12, color: AppTheme.secondary),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (!isLogin && !isForgot) ...[
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Enter a valid email'
                        : null,
                  ),
                  if (!isForgot) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: password,
                      obscureText: obscure,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          icon: Icon(
                            obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => obscure = !obscure),
                        ),
                      ),
                      validator: (v) => v == null || v.length < 6
                          ? 'Use at least 6 characters'
                          : null,
                    ),
                  ],
                  if (!isLogin && !isForgot) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: confirm,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Confirm Password',
                        prefixIcon: Icon(Icons.lock_outline_rounded),
                      ),
                      validator: (v) =>
                          v != password.text ? 'Passwords do not match' : null,
                    ),
                  ],
                  if (isLogin && !isForgot)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() => isForgot = true),
                        child: const Text('Forgot password?'),
                      ),
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAdmin
                            ? AppTheme.navy
                            : AppTheme.green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: submit,
                      child: Text(
                        isForgot
                            ? 'Send reset link'
                            : (isLogin ? 'Sign in' : 'Create account'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!isForgot && !isAdmin)
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => isLogin = !isLogin),
                        child: Text(
                          isLogin
                              ? 'New to ChargeSpot? Create an account'
                              : 'Already have an account? Sign in',
                        ),
                      ),
                    ),
                  if (isForgot)
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => isForgot = false),
                        child: const Text('Back to sign in'),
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
}
