import 'package:ai_travelguide/controllers/auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_colors.dart';

class LoginScreen extends StatelessWidget {
  final emailCtrl = TextEditingController();
  final passCtrl  = TextEditingController();
  final auth = Get.find<AuthController>();
  final isSignUp = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              // Logo
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.flight_takeoff,
                    color: Colors.white, size: 36),
              ),
              SizedBox(height: 24),
              Obx(() => Text(
                isSignUp.value ? 'Create Account' : 'Welcome Back',
                style: TextStyle(fontSize: 28,
                    fontWeight: FontWeight.bold),
              )),
              Text('TravelMate AI',
                  style: TextStyle(color: AppColors.primary,
                      fontSize: 16)),
              SizedBox(height: 40),
              // Email
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              SizedBox(height: 16),
              // Password
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outlined),
                ),
              ),
              SizedBox(height: 8),
              // Error
              Obx(() => auth.errorMessage.value.isNotEmpty
                  ? Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(auth.errorMessage.value,
                    style: TextStyle(color: Colors.red)),
              )
                  : SizedBox.shrink()),
              SizedBox(height: 24),
              // Main button
              Obx(() =>
              auth.isLoading.value ?
              Center(
                  child:
                  CircularProgressIndicator(color: AppColors.primary)) :

                  SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading.value ? null : () {
                    if (isSignUp.value) {
                      auth.signUp(emailCtrl.text, passCtrl.text);
                    } else {
                      auth.signIn(emailCtrl.text, passCtrl.text);
                    }
                  },
                  child:
                  // auth.isLoading.value
                  //     ? CircularProgressIndicator(color: Colors.white)
                  //     :
                  Text(isSignUp.value
                      ? 'Create Account' : 'Sign In'),
                ),
              )),
              SizedBox(height: 16),
              // // Google Sign In
              // SizedBox(
              //   width: double.infinity,
              //   child: OutlinedButton.icon(
              //     icon: Icon(Icons.g_mobiledata, size: 28),
              //     label: Text('Continue with Google'),
              //     onPressed: auth.signInWithGoogle,
              //   ),
              // ),
              // SizedBox(height: 24),
              // Toggle sign in / sign up
              Center(
                child: Obx(() => TextButton(
                  onPressed: () => isSignUp.value = !isSignUp.value,
                  child: Text(isSignUp.value
                      ? 'Already have an account? Sign In'
                      : 'New here? Create Account'),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
