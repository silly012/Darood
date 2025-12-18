import 'package:flutter/material.dart';
import 'package:dailyduroodshareef/Pages/Home/nav_bar.dart';
import 'package:dailyduroodshareef/Pages/Login/forgot_password.dart';
import 'package:dailyduroodshareef/Pages/Login/signup_page.dart';
import 'package:dailyduroodshareef/services/firestore/firestore_service.dart';
import '../TextForms/Button.dart';
import '../TextForms/TextForm.dart';

class loginPage extends StatefulWidget {
  loginPage({super.key});

  @override
  State<loginPage> createState() => _loginPageState();
}

class _loginPageState extends State<loginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  late final FirestoreService firestoreService;
  bool isSigningIn = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    firestoreService = FirestoreService();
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
                        offset: const Offset(3, 3),
                      )
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 15.0),
                child: Text(
                  'Login To Your Account',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              textForm(
                controller: emailController,
                text: 'Email',
                obscure: false,
                textInputType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 15),
              textForm(
                controller: passwordController,
                text: 'Password',
                obscure: true,
                textInputType: TextInputType.text,
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordPage(),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.only(left: 255),
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: Color.fromRGBO(13, 71, 161, 1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              button(
                isLoading: isSigningIn,
                buttonText: "Sign in",
                onPressed: () async {
                  setState(() {
                    isSigningIn = true;
                    errorMessage = null;
                  });
                  final credentials = await firestoreService.login(
                    emailAddress: emailController.text.toLowerCase().trim(),
                    password: passwordController.text,
                    errorCallback: (error) {
                      setState(() {
                        errorMessage = error;
                      });
                    },
                  );
                  setState(() {
                    isSigningIn = false;
                  });
                  if (credentials != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => navbar(),
                      ),
                    );
                  } else {
                    errorMessage ??= 'Something went wrong.';
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => signupPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        color: Color.fromRGBO(13, 71, 161, 1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
