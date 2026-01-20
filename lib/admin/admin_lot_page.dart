import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/admin_app_header.dart';
import 'add_parking_lot_page.dart';

class AdminLotsPage extends StatefulWidget {
  const AdminLotsPage({super.key});

  @override
  State<AdminLotsPage> createState() => _AdminLotsPageState();
}

class _AdminLotsPageState extends State<AdminLotsPage> {
  bool loading = true;
  List lots = [];

  @override
  void initState() {
    super.initState();
    loadLots();
  }

  Future<void> loadLots() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/parking-locations"),
    );

    if (response.statusCode == 200) {
      lots = jsonDecode(response.body);
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Parking Lots"),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add Lot"),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddParkingLotPage()),
          );
          loadLots();
        },
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: lots.length,
              itemBuilder: (_, i) {
                final lot = lots[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text(lot["name"]),
                    subtitle: Text(
                      "₹${lot["price"]}/hr • ${lot["available"]}/${lot["total"]} available",
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                );
              },
            ),
    );
  }
}
