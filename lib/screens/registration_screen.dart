import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../enums/app_enums.dart';
import '../models/user.dart';
import '../utils/app_theme.dart';
import '../validators/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/neon_background.dart';
import '../widgets/neon_button.dart';
import '../widgets/password_rule_row.dart';
import 'login_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  Gender? _selectedGender;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    for (final c in [
      _firstNameCtrl,
      _lastNameCtrl,
      _emailCtrl,
      _passwordCtrl,
      _confirmCtrl,
    ]) {
      c.addListener(_revalidate);
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _revalidate() {
    final valid =
        Validators.name(_firstNameCtrl.text, fieldName: 'First name') == null &&
            Validators.name(_lastNameCtrl.text, fieldName: 'Last name') ==
                null &&
            Validators.email(_emailCtrl.text) == null &&
            Validators.password(_passwordCtrl.text) == null &&
            Validators.confirmPassword(_confirmCtrl.text, _passwordCtrl.text) ==
                null &&
            _selectedGender != null;

    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedGender == null) return;

    final controller = context.read<AuthController>();
    final user = User(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      gender: _selectedGender!,
      password: _passwordCtrl.text,
    );

    final ok = await controller.register(user);
    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Color(0xFF001318)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Registration successful! Please log in.',
                  style: TextStyle(
                      color: Color(0xFF001318), fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.neonGreen,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Registration failed'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthController>().isLoading;
    final pwd = _passwordCtrl.text;

    return Scaffold(
      body: NeonBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header logo
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: AppTheme.neonGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.glow(AppTheme.neonCyan,
                          intensity: 0.6),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Color(0xFF001318),
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Create Account',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign up to get started with Student Hub',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _firstNameCtrl,
                          label: 'First Name',
                          icon: Icons.person_outline,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) =>
                              Validators.name(v, fieldName: 'First name'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          controller: _lastNameCtrl,
                          label: 'Last Name',
                          icon: Icons.person_outline,
                          textCapitalization: TextCapitalization.words,
                          validator: (v) =>
                              Validators.name(v, fieldName: 'Last name'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    controller: _emailCtrl,
                    label: 'Email Address',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 14),

                  // Gender dropdown
                  DropdownButtonFormField<Gender>(
                    value: _selectedGender,
                    dropdownColor: AppTheme.surfaceElevated,
                    iconEnabledColor: AppTheme.textSecondary,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Gender',
                      prefixIcon: Icon(Icons.wc_outlined, size: 20),
                    ),
                    items: Gender.values
                        .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text(g.label),
                            ))
                        .toList(),
                    onChanged: (g) {
                      setState(() => _selectedGender = g);
                      _revalidate();
                    },
                    validator: (v) =>
                        v == null ? 'Please select a gender' : null,
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    controller: _passwordCtrl,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: _obscurePassword,
                    validator: Validators.password,
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Live password rules
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Password requirements',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        PasswordRuleRow(
                          label: 'At least 6 characters',
                          satisfied: Validators.hasMinLength(pwd),
                        ),
                        PasswordRuleRow(
                          label: 'Contains an uppercase letter',
                          satisfied: Validators.hasUppercase(pwd),
                        ),
                        PasswordRuleRow(
                          label: 'Contains a special character',
                          satisfied: Validators.hasSpecialChar(pwd),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  AppTextField(
                    controller: _confirmCtrl,
                    label: 'Confirm Password',
                    icon: Icons.lock_outline,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        Validators.confirmPassword(v, _passwordCtrl.text),
                    suffix: IconButton(
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  const SizedBox(height: 28),

                  NeonButton(
                    label: 'Create Account',
                    isLoading: isLoading,
                    onPressed: _isFormValid && !isLoading ? _submit : null,
                  ),
                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Already have an account? ',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                ),
                        child: const Text('Sign In'),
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
}
