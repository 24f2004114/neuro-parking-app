import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import 'login_page.dart';
import 'widgets/auth_widgets.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  bool loading = false;

  Future<void> syncUser() async {
    final user = FirebaseAuth.instance.currentUser!;
    final token = await user.getIdToken();

    await http.post(
      Uri.parse("https://neuro-parking.onrender.com/api/sync-user"),
      headers: {"Authorization": "Bearer $token"},
    );
  }

  Future<void> signup() async {
    if (emailCtrl.text.isEmpty ||
        passwordCtrl.text.isEmpty ||
        confirmCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    if (passwordCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password must be at least 6 characters")),
      );
      return;
    }

    if (passwordCtrl.text != confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailCtrl.text.trim(),
        password: passwordCtrl.text.trim(),
      );

      await syncUser();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created. Please sign in.")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message ?? "Signup failed")));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ===== BACKGROUND SVG =====
          Center(
            child: Opacity(
              opacity: 0.3,
              child: SvgPicture.asset(
                "assets/backgrounds/signup.svg",
                width: 700,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // ===== SIGNUP CARD =====
          Center(
            child: Container(
              width: 440,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Create your account",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Start parking smarter with Neuro Parking",
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF6B7280),
                    ),
                  ),

                  const SizedBox(height: 28),

                  AuthInputField(
                    hint: "Email address",
                    controller: emailCtrl,
                  ),
                  const SizedBox(height: 14),

                  AuthInputField(
                    hint: "Password",
                    controller: passwordCtrl,
                    obscure: true,
                  ),
                  const SizedBox(height: 14),

                  AuthInputField(
                    hint: "Confirm password",
                    controller: confirmCtrl,
                    obscure: true,
                  ),

                  const SizedBox(height: 22),

                  AuthPrimaryButton(
                    text: "Create account",
                    loading: loading,
                    onPressed: signup,
                  ),

                  const SizedBox(height: 18),
                  const AuthDivider(),
                  const SizedBox(height: 18),

                  const AuthGoogleButton(),

                  const SizedBox(height: 22),

                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        "Already have an account? Sign in",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
