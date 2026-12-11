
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
  final AuthService authService = AuthService();
  bool isLoading = false;

  // Screen states
  bool isLogin = true;
  bool hidePassword = true;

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
    super.dispose();
  }

  // Login and registration button
  Future<void> submitForm() async{

    //validation
    if(emailController.text.trim().isEmpty ||passwordController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email and password'),
        ),
      );
      return;
    }
    if(!isLogin){
      if(nameController.text.trim().isEmpty){
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please enter your full name."),),
        );
        return;
      }
      if(passwordController.text != confirmPasswordController.text){
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password do not match.'),),
        );
        return;
      }
    }
    setState(() {
      isLoading = true;
    });
    try {
      if(isLogin){
        final logged = await authService.login(
          email: emailController.text.trim(),
          password: passwordController.text,
          );
          if(!mounted) return;

          //navigation after sucessful login
          Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => const CustomerChoice(),),);
      } else{
        final logged = await authService.register(
          fullName:nameController.text.trim(),
          email: emailController.text.trim(), 
          password: passwordController.text, 
          confirmPassword: confirmPasswordController.text,);
          if(!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                logged['message'] ?? 'Registration successful!',
            ),
              backgroundColor: AppColors.primary,

            )
          );
          //Switch to login after successful registration
          setState((){
            isLogin = true;
            passwordController.clear();
            confirmPasswordController.clear();
          });
      }
    } catch(e){
      if(!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          e.toString().replaceFirst('Exception:', ''),
        ),
        backgroundColor: Colors.red.shade700,
        ),
      );
    }finally {
      if(mounted){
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Password recovery will be added later.',
        ),
      ),
    );
  }

  // Guest button
  void continueAsGuest() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Guest exploration will be connected next.',
        ),
      ),
    );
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
              return Container(
                color: AppColors.primary,
              );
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
                          height: 55,
                          width: 55,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: const Icon(
                            Icons.landscape_rounded,
                            color: AppColors.secondary,
                            size: 30,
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

                        // Login card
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

                              // Full name - Signup only
                              if (!isLogin) ...[

                                const AppFieldLabel(
                                  title: 'Full Name',
                                ),

                                const SizedBox(height: 8),

                                CustomTextField(
                                  controller: nameController,
                                  hintText: 'Enter your name',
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

                              // Password field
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

                              // Confirm password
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
                                onPressed:isLoading? null : submitForm,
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
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                  ),

                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
