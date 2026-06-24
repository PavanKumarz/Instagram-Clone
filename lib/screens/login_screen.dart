import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:instagram_clone/colors.dart';
import 'package:instagram_clone/helper/dialogs.dart';
import 'package:instagram_clone/screens/signup_screen.dart';
import 'package:instagram_clone/widgets/my_button.dart';
import 'package:instagram_clone/widgets/my_textfield.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      Dialogs.showSnackbar(context, e.toString(), color: Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: screenWidth > 500 ? 400 : double.infinity,
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    Image.asset('assets/insta_icon.png', width: 80, height: 80),

                    const SizedBox(height: 40),

                    MyTextfield(
                      controller: emailController,
                      hintText: 'Email address',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter email';
                        }

                        if (!value.contains('@')) {
                          return 'Enter valid email';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    MyTextfield(
                      controller: passwordController,
                      hintText: 'Password',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter password';
                        }

                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    MyButton(
                      text: 'Log in',
                      color: blueColor,
                      fontcolor: Colors.white,
                      onTap: () async {
                        if (_formKey.currentState!.validate()) {
                          await _login();
                          debugPrint("Form Valid");

                          debugPrint(emailController.text);
                          debugPrint(passwordController.text);
                        }
                      },
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Forgotten password?',
                      style: TextStyle(fontSize: 15),
                    ),

                    const SizedBox(height: 80),

                    MyButton(
                      text: 'Create new account',
                      fontcolor: blueColor,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    Image.asset(
                      'assets/meta.webp',
                      width: 55,
                      height: 55,
                      color: primaryColor,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
