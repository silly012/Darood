import 'package:flutter/material.dart';
import 'package:dailyduroodshareef/Pages/Login/login_page.dart';
import 'package:dailyduroodshareef/Pages/Login/emailverification.dart';
import 'package:dailyduroodshareef/Pages/TextForms/Button.dart';
import 'package:dailyduroodshareef/services/firestore/firestore_service.dart';
import 'package:email_otp/email_otp.dart';

import '../TextForms/TextForm.dart';

class signupPage extends StatefulWidget {
  signupPage({super.key});

  @override
  State<signupPage> createState() => signupState();
}

class signupState extends State<signupPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmpasswordController =
      TextEditingController();

  late final FirestoreService firestoreService;
  EmailOTP myauth = EmailOTP();
  bool isSigningIn = false;

  @override
  void initState() {
    super.initState();
    firestoreService = FirestoreService();
  }

  bool isEmailValid(String email) {
    String emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    return RegExp(emailRegex).hasMatch(email);
  }

  bool isPasswordStrong(String password) {
    String passwordRegex =
        r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$';
    return RegExp(passwordRegex).hasMatch(password);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: size.height / 6,
                child: Center(
                  child: Icon(
                    Icons.person,
                    color: Colors.blue[900],
                    size: 100,
                    shadows: <Shadow>[
                      Shadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 10.0,
                          offset: const Offset(3, 3))
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 15.0),
                child: Text(
                  'Create Your Account',
                  style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700]),
                ),
              ),
              const SizedBox(
                height: 30,
              ),
              textForm(
                controller: emailController,
                text: 'Email',
                obscure: false,
                textInputType: TextInputType.emailAddress,
              ),
              const SizedBox(
                height: 15,
              ),
              textForm(
                controller: passwordController,
                text: 'Password',
                obscure: true,
                textInputType: TextInputType.text,
              ),
              const SizedBox(
                height: 15,
              ),
              textForm(
                controller: confirmpasswordController,
                text: 'Confirm Password',
                obscure: true,
                textInputType: TextInputType.text,
              ),
              const SizedBox(
                height: 15,
              ),
              button(
                isLoading: isSigningIn,
                buttonText: "Verify",
                onPressed: () async {
                  setState(() {
                    isSigningIn = true;
                  });

                  if (!isEmailValid(emailController.text)) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Please enter a valid email address'),
                      backgroundColor: Colors.red,
                    ));
                    setState(() {
                      isSigningIn = false;
                    });
                    return;
                  }

                  bool emailInUse =
                      await firestoreService.isEmailInUse(emailController.text);

                  if (emailInUse) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Email already in use'),
                      backgroundColor: Colors.red,
                    ));
                    setState(() {
                      isSigningIn = false;
                    });
                    return;
                  }

                  if (!isPasswordStrong(passwordController.text)) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Password must be at least 8 characters long and contain at least one uppercase letter, one lowercase letter, one number, and one special character.'),
                      backgroundColor: Colors.red,
                    ));
                    setState(() {
                      isSigningIn = false;
                    });
                    return;
                  }

                  if (passwordController.text !=
                      confirmpasswordController.text) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Passwords do not match'),
                      backgroundColor: Colors.red,
                    ));
                    setState(() {
                      isSigningIn = false;
                    });
                    return;
                  }

                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => EmailVerification(
                        email: emailController.text,
                        password: passwordController.text),
                  ));

                  setState(() {
                    isSigningIn = false;
                  });
                },
              ),
              const SizedBox(
                height: 30,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account?',
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => loginPage()),
                      );
                    },
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                          color: Color.fromRGBO(13, 71, 161, 1),
                          fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
