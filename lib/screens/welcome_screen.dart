import 'package:flutter/material.dart';

import '../constants.dart';
import 'login_screen.dart';

// =====================================================================
// SCREEN 1: WELCOME
// =====================================================================
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        // Full screen photo background
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage(img1), fit: BoxFit.cover),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Logo at the top
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: kMainText, size: 28),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'LUMORA',
                          style: TextStyle(
                            color: kMainText,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                        Text(
                          'HOTELS',
                          style: TextStyle(
                            color: kOverPhoto,
                            fontSize: 10,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom text part (dark layer so the text is easy to read)
            Container(
              width: double.infinity,
              color: Colors.black.withAlpha(110),
              padding: const EdgeInsets.fromLTRB(28, 30, 28, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Beautiful Rooms,\nPerfectly Lit.',
                    style: TextStyle(
                      color: kMainText,
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Book your stay and choose the mood of your room, from calm and dim to bright and airy.',
                    style: TextStyle(color: kOverPhoto, fontSize: 15),
                  ),
                  const SizedBox(height: 28),

                  // Get Started button with a round arrow -> Navigates to Login
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kLavender,
                        foregroundColor: kDarkText,
                        elevation: 0,
                        padding: const EdgeInsets.fromLTRB(28, 0, 8, 0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(29),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Get Started',
                            style: TextStyle(
                              color: kDarkText,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: kDarkText,
                              borderRadius: BorderRadius.circular(21),
                            ),
                            child: const Icon(Icons.arrow_forward,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Three small dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kLavender,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kMuted,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kMuted,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}