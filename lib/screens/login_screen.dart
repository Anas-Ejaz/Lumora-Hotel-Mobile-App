import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firebase_service.dart';

import '../constants.dart';
import '../widgets.dart';
import 'admin_dashboard_screen.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

// =====================================================================
// SCREEN 2: LOGIN
// =====================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Controllers for the text fields
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // Shows a small message at the bottom
  void showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Photo header
          PhotoHeader(
            image: img1,
            height: 330,
            title: 'Welcome back',
            subtitle: 'Log in to continue your stay.',
            onBack: () {
              Navigator.pop(context);
            },
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Email
                const Text('Email',
                    style: TextStyle(
                        color: kMainText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                LumoraTextField(
                  controller: emailController,
                  hint: 'you@example.com',
                  icon: Icons.mail_outline,
                ),
                const SizedBox(height: 16),

                // Password
                const Text('Password',
                    style: TextStyle(
                        color: kMainText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                LumoraTextField(
                  controller: passwordController,
                  hint: 'Enter your password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                ),
                const SizedBox(height: 14),

                // Forgot password
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        String email = emailController.text.trim();
                        if (email.isEmpty) {
                          showMessage('Enter your email first to reset password');
                          return;
                        }
                        try {
                          await FirebaseService.resetPassword(email);
                          showMessage('Password reset email sent to $email');
                        } on FirebaseAuthException catch (e) {
                          showMessage('${e.code}: ${e.message}');
                        }
                      },
                      child: const Text('Forgot password?',
                          style: TextStyle(
                              color: kMainText,
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Log In button -> Navigates to Admin Dashboard
                // Log In button -> checks Firebase, then opens Admin or Home
                PillButton(
                  text: 'Log In',
                  height: 58,
                  fontSize: 17,
                  onTap: () async {
                    String email = emailController.text.trim();
                    String password = passwordController.text.trim();

                    // 1) check empty boxes
                    if (email.isEmpty || password.isEmpty) {
                      showMessage('Please fill email and password');
                      return;
                    }

                    try {
                      // 2) log in and get the role
                      String role = await FirebaseService.logIn(email, password);
                      if (!mounted) return;

                      // 3) admin -> Dashboard, user -> Home
                      if (role == 'admin') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminDashboardScreen(),
                          ),
                        );
                      } else {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                        );
                      }
                    } on FirebaseAuthException catch (e) {
                      showMessage('${e.code}: ${e.message}');
                    }
                  },
                ),
                const SizedBox(height: 22),

                // "or continue with" row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                        width: 105, height: 1, color: Colors.white.withAlpha(30)),
                    const Text('or continue with',
                        style: TextStyle(color: kMuted, fontSize: 12)),
                    Container(
                        width: 105, height: 1, color: Colors.white.withAlpha(30)),
                  ],
                ),
                const SizedBox(height: 22),

                // Google and Apple buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PillButton(
                      text: 'Google',
                      width: 150,
                      height: 52,
                      bgColor: Colors.transparent,
                      textColor: kMainText,
                      borderColor: Colors.white.withAlpha(50),
                      onTap: () {
                        showMessage('Please log in with email and password');
                      },
                    ),
                    PillButton(
                      text: 'Apple',
                      width: 150,
                      height: 52,
                      bgColor: Colors.transparent,
                      textColor: kMainText,
                      borderColor: Colors.white.withAlpha(50),
                      onTap: () {
                        showMessage('Please log in with email and password');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                // Create account link -> Navigates to SignupScreen
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('New to Lumora? ',
                        style: TextStyle(color: kMuted, fontSize: 14)),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      child: const Text('Create account',
                          style: TextStyle(
                              color: kMainText,
                              fontSize: 14,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}