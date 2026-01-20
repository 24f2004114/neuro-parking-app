import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> logout(BuildContext context) async {
  // 🔥 ONLY sign out
  // AuthGate will automatically rebuild UI
  await FirebaseAuth.instance.signOut();

  // ❌ DO NOT push routes here
  // ❌ DO NOT use Navigator.pushReplacement
  // ✅ StreamBuilder handles everything
}
