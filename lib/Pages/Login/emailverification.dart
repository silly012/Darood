import 'package:dailyduroodshareef/Pages/TextForms/Button.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:dailyduroodshareef/Pages/Home/nav_bar.dart';
import 'package:dailyduroodshareef/services/firestore/firestore_service.dart';

class EmailVerification extends StatefulWidget {
  const EmailVerification(
      {Key? key, required this.email, required this.password})
      : super(key: key);
  final String email, password;

  @override
  State<EmailVerification> createState() => _EmailVerificationState();
}

class _EmailVerificationState extends State<EmailVerification> {
  TextEditingController otp = TextEditingController();
  EmailOTP myauth = EmailOTP();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isOTPSent = false;
  bool isSigningUp = false;
  late final FirestoreService firestoreService;

  @override
  void initState() {
    super.initState();
    firestoreService = FirestoreService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Column(
              children: [
                Icon(
                  Icons.attach_email_outlined,
                  size: 64,
                  color: Colors.blue[900],
                ),
                const SizedBox(height: 16),
                const Text(
                  'To complete your registration, verify your email:',
                ),
                const SizedBox(height: 8),
                Text(
                  widget.email,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Press the button below Send OTP then check your email's inbox (and your spam/junk folder just in case) and verify the OTP.\nIf you don't receive the OTP, press the button again.",
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            const SizedBox(height: 32),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      TextFormField(
                        keyboardType: TextInputType.number,
                        controller: otp,
                        decoration: const InputDecoration(
                          hintText: "Enter OTP",
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          EmailOTP.config(
                            appEmail: "muhammadsahil871@gmail.com",
                            appName: "Darood Sharif Bank",
                            otpLength: 6,
                            otpType: OTPType.numeric,
                            emailTheme: EmailTheme.v5,
                          );
                          if (await EmailOTP.sendOTP(email: widget.email)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("OTP has been sent"),
                                backgroundColor: Colors.green,
                              ),
                            );
                            setState(() {
                              isOTPSent = true;
                            });
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Oops, OTP send failed"),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Text(
                          isOTPSent ? "Resend OTP" : "Send OTP",
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                button(
                  isLoading: isSigningUp,
                  buttonText: "Sign up",
                  onPressed: () async {
                    setState(() {
                      isSigningUp = true;
                    });

                    if (await EmailOTP.verifyOTP(otp: otp.text)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("OTP is verified"),
                          backgroundColor: Colors.green,
                        ),
                      );

                      final credentials = await firestoreService.createAccount(
                        emailAddress: widget.email.toLowerCase().trim(),
                        password: widget.password,
                        errorCallback: (String error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Error creating account: $error"),
                              backgroundColor: Colors.red,
                            ),
                          );
                          setState(() {
                            isSigningUp = false;
                          });
                        },
                      );

                      if (credentials != null) {
                        setState(() {
                          isSigningUp = false;
                        });
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => navbar()),
                        );
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Invalid OTP"),
                          backgroundColor: Colors.red,
                        ),
                      );
                      setState(() {
                        isSigningUp = false;
                      });
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
