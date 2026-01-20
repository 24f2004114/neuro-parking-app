import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

class AddLotDialog extends StatefulWidget {
  final VoidCallback onAdded;
  const AddLotDialog({super.key, required this.onAdded});

  @override
  State<AddLotDialog> createState() => _AddLotDialogState();
}

class _AddLotDialogState extends State<AddLotDialog> {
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
      widget.onAdded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Parking Lot"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            _field("Name", nameCtrl),
            _field("Latitude", latCtrl),
            _field("Longitude", lngCtrl),
            _field("Price per hour", priceCtrl),
            _field("Total spots", spotsCtrl),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: loading ? null : submit,
          child: loading
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text("Add"),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
