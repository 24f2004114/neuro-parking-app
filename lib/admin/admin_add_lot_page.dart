import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/admin_app_header.dart';
import 'widgets/admin_background.dart';

class AdminAddLotPage extends StatefulWidget {
  const AdminAddLotPage({super.key});

  @override
  State<AdminAddLotPage> createState() => _AdminAddLotPageState();
}

class _AdminAddLotPageState extends State<AdminAddLotPage> {
  final nameCtrl = TextEditingController();
  final latCtrl = TextEditingController();
  final lngCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final spotsCtrl = TextEditingController();

  bool loading = false;

  Future<void> submit() async {
    setState(() => loading = true);

    final user = FirebaseAuth.instance.currentUser!;
    final token = await user.getIdToken();

    final response = await http.post(
      Uri.parse("https://neuro-parking.onrender.com/api/admin/add-lot"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": nameCtrl.text,
        "lat": double.parse(latCtrl.text),
        "lng": double.parse(lngCtrl.text),
        "price": double.parse(priceCtrl.text),
        "spots": int.parse(spotsCtrl.text),
      }),
    );

    setState(() => loading = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Parking lot added")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to add lot")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Add Parking Lot"),
      body: AdminBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: SizedBox(
              width: 480,
              child: Column(
                children: [
                  _field("Lot Name", nameCtrl,
                      keyboard: TextInputType.text),
                  _field("Latitude", latCtrl),
                  _field("Longitude", lngCtrl),
                  _field("Price per Hour", priceCtrl),
                  _field("Total Spots", spotsCtrl),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : submit,
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Add Parking Lot"),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    TextInputType keyboard = TextInputType.number,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
