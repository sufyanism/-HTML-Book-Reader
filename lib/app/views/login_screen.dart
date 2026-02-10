import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';

class LoginScreen extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());

  LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final textScale = MediaQuery.of(context).textScaleFactor;

    // Button width scaling relative to screen width
    final buttonWidth = screenWidth * 0.9;
    final buttonHeight = screenHeight * 0.06;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
          child: Padding(
            padding: EdgeInsets.only(top: screenHeight * 0.06),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                SizedBox(
                  height: screenHeight * 0.08,
                  child: Image.asset(
                    'assets/images/zeba_logo.jpg',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Title
                Center(
                  child: Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 48 * textScale,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.008),
                Center(
                  child: Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 20 * textScale,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.05),

                // Google Button
                SizedBox(
                  width: buttonWidth,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: authController.signInWithGoogle,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(110, 14, 14, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/google_logo.png',
                          height: buttonHeight * 0.5,
                          width: buttonHeight * 0.5,
                        ),
                        SizedBox(width: screenWidth * 0.15),
                        Text(
                          'Login with Google',
                          style: TextStyle(
                            fontSize: 15 * textScale,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.03),

                // Facebook Button
                SizedBox(
                  width: buttonWidth,
                  height: buttonHeight,
                  child: ElevatedButton(
                    onPressed: authController.signInWithFacebook,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(48, 80, 86, 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Image.asset(
                          'assets/images/fb_logo.png',
                          height: buttonHeight * 0.5,
                          width: buttonHeight * 0.5,
                        ),
                        SizedBox(width: screenWidth * 0.15),
                        Text(
                          'Login with Facebook',
                          style: TextStyle(
                            fontSize: 15 * textScale,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.04),

                // OR Divider
                Row(
                  children: [
                    Expanded(
                        child: Divider(
                          color: Colors.black26,
                          thickness: 1,
                          height: 1,
                        )),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.02),
                      child: Text(
                        'or',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14 * textScale,
                        ),
                      ),
                    ),
                    Expanded(
                        child: Divider(
                          color: Colors.black26,
                          thickness: 1,
                          height: 1,
                        )),
                  ],
                ),
                SizedBox(height: screenHeight * 0.05),

                // Guest Button
                SizedBox(
                  width: buttonWidth,
                  height: buttonHeight,
                  child: OutlinedButton(
                    onPressed: authController.loginAsGuest,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: Text(
                      'Continue as Guest',
                      style: TextStyle(
                        fontSize: 15 * textScale,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: screenHeight * 0.015),

                Center(
                  child: Text(
                    'Limited access. Log in anytime to save progress',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14 * textScale,
                      color: Colors.black54,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),

                SizedBox(height: screenHeight * 0.08),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
