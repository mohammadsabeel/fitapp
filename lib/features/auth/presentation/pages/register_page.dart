import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../providers/auth_provider.dart';

class RegisterPage extends ConsumerStatefulWidget {
  final String role;

  const RegisterPage({super.key, required this.role});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${_capitalizeRole(widget.role)} Registration'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildRegistrationForm(),
              const SizedBox(height: 24),
              _buildRegisterButton(authState),
              const SizedBox(height: 32),
              _buildLoginLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getRoleIcon(widget.role),
            size: 48,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Join HomeFit',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Create your ${widget.role} account',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm() {
    return FormBuilder(
      key: _formKey,
      child: Column(
        children: [
          FormBuilderTextField(
            name: 'name',
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outlined),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(2),
            ]),
          ),

          const SizedBox(height: 16),

          FormBuilderTextField(
            name: 'email',
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.email(),
            ]),
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          FormBuilderTextField(
            name: 'password',
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              FormBuilderValidators.minLength(6),
            ]),
            obscureText: !_isPasswordVisible,
          ),

          const SizedBox(height: 16),

          FormBuilderTextField(
            name: 'confirmPassword',
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _isConfirmPasswordVisible
                      ? Icons.visibility_off
                      : Icons.visibility,
                ),
                onPressed: () {
                  setState(() {
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                  });
                },
              ),
            ),
            validator: FormBuilderValidators.compose([
              FormBuilderValidators.required(),
              (value) {
                final password =
                    _formKey.currentState?.fields['password']?.value;
                if (value != password) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ]),
            obscureText: !_isConfirmPasswordVisible,
          ),

          if (widget.role == 'trainer') ..._buildTrainerFields(),
          if (widget.role == 'trainee') ..._buildTraineeFields(),

          const SizedBox(height: 16),

          FormBuilderCheckbox(
            name: 'agreeToTerms',
            title: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium,
                children: const [
                  TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms of Service',
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
            validator: FormBuilderValidators.required(
              errorText: 'You must agree to the terms',
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildTrainerFields() {
    return [
      const SizedBox(height: 16),
      FormBuilderTextField(
        name: 'bio',
        decoration: const InputDecoration(
          labelText: 'Bio',
          prefixIcon: Icon(Icons.info_outlined),
          hintText: 'Tell us about your experience...',
        ),
        maxLines: 3,
        validator: FormBuilderValidators.compose([
          FormBuilderValidators.required(),
          FormBuilderValidators.minLength(50),
        ]),
      ),
      const SizedBox(height: 16),
      FormBuilderTextField(
        name: 'certifications',
        decoration: const InputDecoration(
          labelText: 'Certifications (comma separated)',
          prefixIcon: Icon(Icons.verified_outlined),
          hintText: 'e.g., NASM-CPT, ACE-CPT',
        ),
        validator: FormBuilderValidators.required(),
      ),
      const SizedBox(height: 16),
      FormBuilderTextField(
        name: 'experienceYears',
        decoration: const InputDecoration(
          labelText: 'Years of Experience',
          prefixIcon: Icon(Icons.timeline_outlined),
        ),
        keyboardType: TextInputType.number,
        validator: FormBuilderValidators.compose([
          FormBuilderValidators.required(),
          FormBuilderValidators.numeric(),
          FormBuilderValidators.min(0),
        ]),
      ),
    ];
  }

  List<Widget> _buildTraineeFields() {
    return [
      const SizedBox(height: 16),
      FormBuilderDropdown<String>(
        name: 'fitnessGoal',
        decoration: const InputDecoration(
          labelText: 'Fitness Goal',
          prefixIcon: Icon(Icons.flag_outlined),
        ),
        validator: FormBuilderValidators.required(),
        items: const [
          DropdownMenuItem(value: 'weight_loss', child: Text('Weight Loss')),
          DropdownMenuItem(value: 'muscle_gain', child: Text('Muscle Gain')),
          DropdownMenuItem(value: 'endurance', child: Text('Endurance')),
          DropdownMenuItem(value: 'strength', child: Text('Strength')),
          DropdownMenuItem(
            value: 'general_fitness',
            child: Text('General Fitness'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      FormBuilderDropdown<String>(
        name: 'experienceLevel',
        decoration: const InputDecoration(
          labelText: 'Experience Level',
          prefixIcon: Icon(Icons.bar_chart_outlined),
        ),
        validator: FormBuilderValidators.required(),
        items: const [
          DropdownMenuItem(value: 'beginner', child: Text('Beginner')),
          DropdownMenuItem(value: 'intermediate', child: Text('Intermediate')),
          DropdownMenuItem(value: 'advanced', child: Text('Advanced')),
        ],
      ),
    ];
  }

  Widget _buildRegisterButton(AsyncValue authState) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: authState.isLoading ? null : _handleRegister,
        child: authState.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Create Account'),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Already have an account? '),
        TextButton(
          onPressed: () => context.push('/login/${widget.role}'),
          child: const Text('Login'),
        ),
      ],
    );
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;

      Map<String, dynamic> additionalData = {};

      if (widget.role == 'trainer') {
        additionalData = {
          'bio': formData['bio'],
          'certifications': (formData['certifications'] as String)
              .split(',')
              .map((e) => e.trim())
              .toList(),
          'experienceYears': int.tryParse(formData['experienceYears']) ?? 0,
          'isVerified': false,
        };
      } else if (widget.role == 'trainee') {
        additionalData = {
          'fitnessGoal': formData['fitnessGoal'],
          'experienceLevel': formData['experienceLevel'],
        };
      }

      try {
        await ref
            .read(authProvider.notifier)
            .register(
              email: formData['email'],
              password: formData['password'],
              name: formData['name'],
              role: widget.role,
              additionalData: additionalData,
            );

        if (mounted) {
          context.go('/onboarding');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Registration failed: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  String _capitalizeRole(String role) {
    return role[0].toUpperCase() + role.substring(1);
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'trainee':
        return Icons.person;
      case 'trainer':
        return Icons.sports;
      case 'admin':
        return Icons.admin_panel_settings;
      default:
        return Icons.person;
    }
  }
}
