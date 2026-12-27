import 'package:flutter/material.dart';

import '../constants.dart';
import '../widgets.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firebase_service.dart';

// =====================================================================
// SCREEN 3: SIGN UP
// =====================================================================
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers for the text fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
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
            image: img2,
            height: 250,
            title: 'Create account',
            subtitle: 'Join Lumora and pick your perfect room mood.',
            onBack: () {
              Navigator.pop(context);
            },
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Full name',
                    style: TextStyle(
                        color: kMainText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                LumoraTextField(
                  controller: nameController,
                  hint: 'Ali Khan',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 16),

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

                const Text('Phone number',
                    style: TextStyle(
                        color: kMainText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                LumoraTextField(
                  controller: phoneController,
                  hint: '+92 300 0000000',
                  icon: Icons.phone_outlined,
                ),
                const SizedBox(height: 16),

                const Text('Password',
                    style: TextStyle(
                        color: kMainText,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                LumoraTextField(
                  controller: passwordController,
                  hint: 'Create a password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                ),
                const SizedBox(height: 24),

                // Sign Up button -> Navigates to User Home Screen
                // Sign Up button -> creates account in Firebase, then opens Home
                PillButton(
                  text: 'Sign Up',
                  height: 58,
                  fontSize: 17,
                  onTap: () async {
                    String name = nameController.text.trim();
                    String email = emailController.text.trim();
                    String phone = phoneController.text.trim();
                    String password = passwordController.text.trim();

                    // 1) check empty boxes
                    if (name.isEmpty || email.isEmpty || password.isEmpty) {
                      showMessage('Please fill name, email and password');
                      return;
                    }

                    try {
                      // 2) create the account
                      await FirebaseService.signUp(
                        name: name,
                        email: email,
                        phone: phone,
                        password: password,
                      );
                      if (!mounted) return;

                      // success message
                      showMessage('Account created successfully!');

                      // 3) go to Home
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HomeScreen(),
                        ),
                      );
                    } on FirebaseAuthException catch (e) {
                      showMessage('${e.code}: ${e.message}');
                    }
                  },
                ),
                const SizedBox(height: 34),

                // Log in link -> Navigates back / to LoginScreen
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Already have an account? ',
                        style: TextStyle(color: kMuted, fontSize: 14)),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      child: const Text('Log in',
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