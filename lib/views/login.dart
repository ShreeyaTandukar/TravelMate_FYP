
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../components/common/app_colors.dart';
import '../components/common/custom_text_field.dart';
import '../components/common/app_field_label.dart';
import '../components/auth/auth_tab_button.dart';
import '../utils/app_text_styles.dart';
import '../components/common/primary_button.dart';

import 'customer_choice.dart';
import '../services/auth_service.dart';
import 'forgot_password/forgot_password.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login>
    with SingleTickerProviderStateMixin {

  // Form controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Hotel staff controllers
  final accommodationIdController = TextEditingController();
  final contactNumberController = TextEditingController();
  final verificationDetailsController = TextEditingController();

  final AuthService authService = AuthService();

  bool isLoading = false;
  bool isLogin = true;
  bool hidePassword = true;

  // Selected registration account type
  String selectedAccountType = 'customer';

  // Animation
  late AnimationController animations;
  late Animation<double> fadeAnimation;
  late Animation<Offset> slideAnimation;

  @override
  void initState() {
    super.initState();

    animations = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    fadeAnimation = CurvedAnimation(
      parent: animations,
      curve: Curves.easeIn,
    );

    slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: animations,
        curve: Curves.easeOutCubic,
      ),
    );

    animations.forward();
  }

  @override
  void dispose() {
    animations.dispose();

    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();

    accommodationIdController.dispose();
    contactNumberController.dispose();
    verificationDetailsController.dispose();

    super.dispose();
  }

  // Show message
  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red.shade700 : AppColors.primary,
      ),
    );
  }

  // Registration account card
  Widget buildAccountCard({
    required String title,
    required String description,
    required String value,
    required IconData icon,
  }) {
    final isSelected = selectedAccountType == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedAccountType = value;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 13,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.08)
                : const Color(0xFFF8F9FB),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : Colors.grey.shade300,
              width: isSelected ? 1.7 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 24,
                color: isSelected
                    ? AppColors.primary
                    : Colors.grey.shade600,
              ),
              const SizedBox(height: 7),
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? AppColors.primary
                      : Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 5),
              Icon(
                isSelected
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                size: 15,
                color: isSelected
                    ? AppColors.primary
                    : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Login and registration
  Future<void> submitForm() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage('Please enter your email and password.');
      return;
    }

    if (!isLogin) {
      if (nameController.text.trim().isEmpty) {
        showMessage('Please enter your full name.');
        return;
      }

      if (passwordController.text !=
          confirmPasswordController.text) {
        showMessage('Passwords do not match.');
        return;
      }

      if (passwordController.text.length < 8) {
        showMessage('Password must contain at least 8 characters.');
        return;
      }

      if (selectedAccountType != 'customer') {
        if (accommodationIdController.text.trim().isEmpty ||
            contactNumberController.text.trim().isEmpty) {
          showMessage(
            'Please enter your accommodation ID and contact number.',
          );
          return;
        }

        final accommodationId =
            int.tryParse(accommodationIdController.text.trim());

        if (accommodationId == null || accommodationId <= 0) {
          showMessage('Please enter a valid accommodation ID.');
          return;
        }

        if (contactNumberController.text.trim().length < 7) {
          showMessage('Please enter a valid contact number.');
          return;
        }

        if (selectedAccountType == 'hotel_admin' &&
            verificationDetailsController.text.trim().length < 10) {
          showMessage(
            'Please provide at least 10 characters of verification details.',
          );
          return;
        }
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        final logged = await authService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
        );

        if (!mounted) return;

        // Pending hotel staff application
        if (logged['token_type'] == 'pending') {
          showMessage(
            logged['message'] ??
                'Your application is awaiting approval.',
          );
          return;
        }

        // Identify logged-in user's role
        final user = logged['user'];
        final role = user is Map
            ? user['role']?.toString()
            : logged['user_role']?.toString();

        // Role-based navigation
        switch (role) {
          case 'customer':
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const CustomerChoice(),
              ),
            );
            break;

          case 'hotel_admin':
            showMessage(
              'Hotel Admin dashboard will be connected next.',
            );
            break;

          case 'hotel_receptionist':
            showMessage(
              'Receptionist dashboard will be connected next.',
            );
            break;

          case 'overall_admin':
            showMessage(
              'Overall Admin dashboard will be connected next.',
            );
            break;

          default:
            showMessage(
              'Unable to identify your account role.',
              isError: true,
            );
        }
      } else {
        final fullName = nameController.text.trim();
        final email = emailController.text.trim();
        final password = passwordController.text;
        final confirmPassword = confirmPasswordController.text;

        late Map<String, dynamic> result;

        if (selectedAccountType == 'customer') {
          result = await authService.register(
            fullName: fullName,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
          );
        } else if (selectedAccountType == 'hotel_admin') {
          result = await authService.registerHotelAdmin(
            fullName: fullName,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            accommodationId: int.parse(
              accommodationIdController.text.trim(),
            ),
            contactNumber: contactNumberController.text.trim(),
            verificationDetails:
                verificationDetailsController.text.trim(),
          );
        } else {
          result = await authService.registerReceptionist(
            fullName: fullName,
            email: email,
            password: password,
            confirmPassword: confirmPassword,
            accommodationId: int.parse(
              accommodationIdController.text.trim(),
            ),
            contactNumber: contactNumberController.text.trim(),
          );
        }

        if (!mounted) return;

        final message = selectedAccountType == 'customer'
            ? result['message'] ?? 'Registration successful!'
            : result['message'] ??
                'Your application has been submitted. Please wait for approval.';

        showMessage(message.toString());

        // Switch back to login
        setState(() {
          isLogin = true;
          passwordController.clear();
          confirmPasswordController.clear();
        });
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception:', '').trim(),
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // Password visibility
  void togglePasswordVisibility() {
    setState(() {
      hidePassword = !hidePassword;
    });
  }

  // Forgot password
  void forgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ForgotPassword(),),
    );
  }

  // Guest button
  void continueAsGuest() {
    showMessage('Guest exploration will be connected next.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          Image.asset(
            'assets/images/background.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: AppColors.primary);
            },
          ),

          // Dark overlay
          Container(
            color: AppColors.primary.withValues(alpha: 0.72),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 23,
                  vertical: 20,
                ),
                child: FadeTransition(
                  opacity: fadeAnimation,
                  child: SlideTransition(
                    position: slideAnimation,
                    child: Column(
                      children: [
                        const SizedBox(height: 15),

                        // App logo
                        Container(
                          height: 70,
                          width: 70,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain,),
                            
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          'TravelMate AI',
                          style: AppTextStyles.heading(
                            fontSize: 29,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          'Discover Nepal, your way.',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),

                        const SizedBox(height: 35),

                        // Main authentication card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(21),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(23),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 25,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Login and signup tabs
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F3F7),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Row(
                                  children: [
                                    AuthTabButton(
                                      title: 'Log In',
                                      isSelected: isLogin,
                                      onTap: () {
                                        setState(() {
                                          isLogin = true;
                                        });
                                      },
                                    ),
                                    AuthTabButton(
                                      title: 'Sign Up',
                                      isSelected: !isLogin,
                                      onTap: () {
                                        setState(() {
                                          isLogin = false;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 25),

                              // Account type selection
                              if (!isLogin) ...[
                                const AppFieldLabel(
                                  title: 'Create Account As',
                                ),

                                const SizedBox(height: 10),

                                Row(
                                  children: [
                                    buildAccountCard(
                                      title: 'Customer',
                                      description: 'Plan trips',
                                      value: 'customer',
                                      icon: Icons.person_outline,
                                    ),

                                    const SizedBox(width: 8),

                                    buildAccountCard(
                                      title: 'Hotel Admin',
                                      description: 'Manage hotel',
                                      value: 'hotel_admin',
                                      icon: Icons.hotel_outlined,
                                    ),

                                    const SizedBox(width: 8),

                                    buildAccountCard(
                                      title: 'Receptionist',
                                      description: 'Hotel staff',
                                      value: 'receptionist',
                                      icon: Icons.support_agent,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 22),

                                // Full name
                                const AppFieldLabel(
                                  title: 'Full Name',
                                ),

                                const SizedBox(height: 8),

                                CustomTextField(
                                  controller: nameController,
                                  hintText: 'Enter your full name',
                                  prefixIcon: Icons.person_outline,
                                ),

                                const SizedBox(height: 18),
                              ],

                              // Email
                              const AppFieldLabel(
                                title: 'Email Address',
                              ),

                              const SizedBox(height: 8),

                              CustomTextField(
                                controller: emailController,
                                hintText: 'Enter your email',
                                prefixIcon: Icons.mail_outline,
                                keyboardType: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 19),

                              // Password label
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const AppFieldLabel(
                                    title: 'Password',
                                  ),

                                  if (isLogin)
                                    GestureDetector(
                                      onTap: forgotPassword,
                                      child: Text(
                                        'Forgot password?',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              // Password
                              CustomTextField(
                                controller: passwordController,
                                hintText: 'Enter your password',
                                prefixIcon: Icons.lock_outline,
                                obscureText: hidePassword,
                                suffixIcon: IconButton(
                                  onPressed: togglePasswordVisibility,
                                  icon: Icon(
                                    hidePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: Colors.grey,
                                    size: 19,
                                  ),
                                ),
                              ),

                              // Additional registration fields
                              if (!isLogin) ...[
                                const SizedBox(height: 19),

                                const AppFieldLabel(
                                  title: 'Confirm Password',
                                ),

                                const SizedBox(height: 8),

                                CustomTextField(
                                  controller: confirmPasswordController,
                                  hintText: 'Confirm your password',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: true,
                                ),

                                // Hotel staff fields
                                if (selectedAccountType != 'customer') ...[
                                  const SizedBox(height: 19),

                                  const AppFieldLabel(
                                    title: 'Accommodation ID',
                                  ),

                                  const SizedBox(height: 8),

                                  CustomTextField(
                                    controller: accommodationIdController,
                                    hintText: 'Enter your accommodation ID',
                                    prefixIcon: Icons.hotel_outlined,
                                    keyboardType: TextInputType.number,
                                  ),

                                  const SizedBox(height: 19),

                                  const AppFieldLabel(
                                    title: 'Contact Number',
                                  ),

                                  const SizedBox(height: 8),

                                  CustomTextField(
                                    controller: contactNumberController,
                                    hintText: 'Enter your contact number',
                                    prefixIcon: Icons.phone_outlined,
                                    keyboardType: TextInputType.phone,
                                  ),
                                ],

                                // Hotel Admin verification details
                                if (selectedAccountType == 'hotel_admin') ...[
                                  const SizedBox(height: 19),

                                  const AppFieldLabel(
                                    title: 'Verification Details',
                                  ),

                                  const SizedBox(height: 8),

                                  TextField(
                                    controller: verificationDetailsController,
                                    maxLines: 4,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Provide hotel ownership or management verification details.',
                                      hintStyle: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFF8F9FB),
                                      contentPadding:
                                          const EdgeInsets.all(14),
                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(13),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(13),
                                        borderSide: BorderSide(
                                          color: Colors.grey.shade300,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(13),
                                        borderSide: const BorderSide(
                                          color: AppColors.primary,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],

                                if (selectedAccountType != 'customer') ...[
                                  const SizedBox(height: 12),

                                  Text(
                                    'Your registration will be reviewed before your account is activated.',
                                    style: GoogleFonts.inter(
                                      fontSize: 11,
                                      color: Colors.orange.shade800,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ],

                              const SizedBox(height: 27),

                              // Main action button
                              PrimaryButton(
                                text: isLoading
                                    ? 'Please wait...'
                                    : isLogin
                                        ? 'Log In to TravelMate'
                                        : 'Create My Account',
                                icon: Icons.explore_outlined,
                                onPressed:
                                    isLoading ? null : submitForm,
                              ),

                              const SizedBox(height: 15),

                              // Guest button
                              SizedBox(
                                width: double.infinity,
                                height: 49,
                                child: OutlinedButton(
                                  onPressed: continueAsGuest,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: BorderSide(
                                      color: Colors.grey.shade300,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(13),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.directions_walk,
                                        size: 19,
                                      ),

                                      const SizedBox(width: 9),

                                      Text(
                                        'Continue as Guest',
                                        style: AppTextStyles.body(
                                          fontSize: 13,
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 35),

                        // Footer
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              color: Color(0xFF8BC6A5),
                              size: 14,
                            ),

                            const SizedBox(width: 7),

                            Flexible(
                              child: Text(
                                'Your journey starts with TravelMate AI',
                                textAlign: TextAlign.center,
                                style: AppTextStyles.small(
                                  fontSize: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
