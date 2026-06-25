import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instagram_clone/colors.dart';
import 'package:instagram_clone/helper/dialogs.dart';
import 'package:instagram_clone/screens/login_screen.dart';
import 'package:instagram_clone/widgets/my_button.dart';
import 'package:instagram_clone/widgets/my_textfield.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formkey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();
  final bioController = TextEditingController();
  bool _isloading = false;
  File? _image;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    bioController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        _image = File(pickedImage.path);
      });
    }
  }

  Future<void> _signup() async {
    if (_isloading) return;
    setState(() {
      _isloading = true;
    });
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String username = usernameController.text.trim();
    String bio = bioController.text.trim();

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;
      if (user != null) {
        String photoUrl = '';

        if (_image != null) {
          photoUrl = await uploadProfileImage(user.uid, _image!);
        }
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'username': username,
          'email': email,
          'bio': bio,
          'photoUrl': photoUrl,
          'createdAt': [],
        });
      }
      Dialogs.showSnackbar(
        context,
        'Account created successfully',
        color: Colors.green,
      );
    } catch (e) {
      Dialogs.showSnackbar(context, e.toString(), color: Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _isloading = false;
        });
      }
    }
  }

  Future<String> uploadProfileImage(String uid, File image) async {
    Reference ref = FirebaseStorage.instance
        .ref()
        .child('profilePics')
        .child(uid);

    UploadTask uploadTask = ref.putFile(image);

    TaskSnapshot snapshot = await uploadTask;

    String downloadUrl = await snapshot.ref.getDownloadURL();

    return downloadUrl;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SingleChildScrollView(
            child: SizedBox(
              width: screenWidth > 500 ? 400 : double.infinity,

              child: Form(
                key: _formkey,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    SvgPicture.asset('assets/insta.svg', color: primaryColor),
                    const SizedBox(height: 40),
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundImage: _image != null
                              ? FileImage(_image!)
                              : null,
                          child: _image == null
                              ? const Icon(
                                  Icons.person,
                                  size: 50,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: -7.5,
                          left: 66,
                          child: IconButton(
                            onPressed: pickImage,
                            icon: Icon(Icons.add_a_photo, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    MyTextfield(
                      controller: usernameController,
                      hintText: 'Enter your username',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter username';
                        }

                        if (value.length < 3) {
                          return 'Username must be at least 3 characters';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    MyTextfield(
                      controller: emailController,
                      hintText: 'Enter your email',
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
                    const SizedBox(height: 12),
                    MyTextfield(
                      controller: passwordController,
                      hintText: 'Enter your password',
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
                    const SizedBox(height: 12),
                    MyTextfield(
                      controller: bioController,
                      hintText: 'Enter your bio',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter bio';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    MyButton(
                      text: 'Sign up',
                      color: blueColor,
                      fontcolor: primaryColor,
                      onTap: () {
                        if (_formkey.currentState!.validate()) {
                          _signup();
                          debugPrint('Form Valid');
                          debugPrint(usernameController.text);
                          debugPrint(emailController.text);
                          debugPrint(passwordController.text);
                          debugPrint(bioController.text);
                        }
                      },
                    ),
                    const SizedBox(height: 25),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen()),
                        );
                      },
                      child: Text(
                        'I already have an account',
                        style: TextStyle(color: blueColor),
                      ),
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
