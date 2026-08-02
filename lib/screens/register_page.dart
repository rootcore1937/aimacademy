import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_widgets.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  // Controllers
  final _studentIdController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _studentMobileController = TextEditingController();
  final _fatherMobileController = TextEditingController();
  final _motherMobileController = TextEditingController();

  // Dropdown & date picker selections
  String? _selectedClass;
  String? _selectedSection;
  DateTime? _dob;

  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _dobController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _studentMobileController.dispose();
    _fatherMobileController.dispose();
    _motherMobileController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final result = await _authService.register(
      studentId: _studentIdController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim(),
      className: _selectedClass ?? '',
      section: _selectedSection ?? '',
      dateOfBirth: _dobFormatted(),
      fatherName: _fatherNameController.text.trim(),
      motherName: _motherNameController.text.trim(),
      studentMobile: _studentMobileController.text.trim(),
      fatherMobile: _fatherMobileController.text.trim(),
      motherMobile: _motherMobileController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      _showSuccess('Registration successful! Please login to continue.');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } else {
      _showError(result['error'] ?? 'Registration failed.');
    }
  }

  String _dobFormatted() {
    if (_dob == null) return '';
    final d = _dob!;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 10),
      firstDate: DateTime(now.year - 60),
      lastDate: DateTime(now.year - 3),
      helpText: 'Select Date of Birth',
      cancelText: 'Cancel',
      confirmText: 'OK',
      builder: (context, child) {
        return Theme(
          data: ThemeData(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryPurple,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        _dobController.text = _dobFormatted();
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: AppColors.accentPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: AppColors.buttonGradient,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: GlassContainer(
                borderRadius: 32,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.cardBackground
                                    .withValues(alpha: 0.12),
                              ),
                              child: Image.asset(
                                'assets/my-logo.png',
                                width: 52,
                                height: 52,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Create Account',
                              style: GoogleFonts.poppins(
                                color: AppColors.textPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Join AIM Academy',
                              style: GoogleFonts.poppins(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Account Credentials
                      _buildSectionTitle('Account Credentials'),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _studentIdController,
                        label: 'Student ID',
                        hint: 'e.g. 241056',
                        prefixIcon: Icons.badge_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Student ID is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _passwordController,
                        label: 'Password',
                        hint: 'At least 6 characters',
                        prefixIcon: Icons.lock_outlined,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary
                                .withValues(alpha: 0.6),
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _confirmPasswordController,
                        label: 'Confirm Password',
                        hint: 'Re-enter your password',
                        prefixIcon: Icons.lock_outlined,
                        obscureText: _obscureConfirm,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textSecondary
                                .withValues(alpha: 0.6),
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      // Personal Information
                      _buildSectionTitle('Personal Information'),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _nameController,
                        label: 'Student Name',
                        hint: 'Full name',
                        prefixIcon: Icons.person_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: GlassDropdownField(
                              label: 'Class',
                              value: _selectedClass,
                              hint: 'Select class',
                              prefixIcon: Icons.school_outlined,
                              options: AppConfig.classOptions,
                              onChanged: (value) =>
                                  setState(() => _selectedClass = value),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GlassDropdownField(
                              label: 'Section',
                              value: _selectedSection,
                              hint: 'Select section',
                              prefixIcon: Icons.grid_view_outlined,
                              options: AppConfig.sectionOptions,
                              onChanged: (value) =>
                                  setState(() => _selectedSection = value),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _dobController,
                        label: 'Date of Birth',
                        hint: 'DD/MM/YYYY',
                        prefixIcon: Icons.calendar_month_outlined,
                        suffixIcon: const Icon(
                          Icons.event_outlined,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                        readOnly: true,
                        onTap: _pickDob,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Date of Birth is required';
                          }
                          return null;
                        },
                      ),

                      // Parent Information
                      _buildSectionTitle('Parent Information'),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _fatherNameController,
                        label: "Father's Name",
                        hint: "Father's full name",
                        prefixIcon: Icons.man_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Father's name is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _motherNameController,
                        label: "Mother's Name",
                        hint: "Mother's full name",
                        prefixIcon: Icons.woman_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Mother's name is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _fatherMobileController,
                        label: "Father's Mobile",
                        hint: '10-digit mobile number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Father's mobile is required";
                          }
                          if (value.trim().length < 10) {
                            return 'Enter a valid mobile number';
                          }
                          return null;
                        },
                      ),

                      // Optional Fields
                      _buildSectionTitle('Optional Information'),
                      const SizedBox(height: 8),
                      AuthTextField(
                        controller: _studentMobileController,
                        label: 'Student Mobile (optional)',
                        hint: '10-digit mobile number',
                        prefixIcon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 14),
                      AuthTextField(
                        controller: _motherMobileController,
                        label: "Mother's Mobile (optional)",
                        hint: '10-digit mobile number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 28),

                      // Register Button
                      GradientButton(
                        label: 'Register',
                        loading: _loading,
                        icon: Icons.person_add_outlined,
                        onTap: _register,
                      ),
                      const SizedBox(height: 16),

                      // Back to Login
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          },
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                              children: [
                                const TextSpan(text: 'Already have an account? '),
                                TextSpan(
                                  text: 'Login',
                                  style: TextStyle(
                                    color: AppColors.primaryPurple,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
