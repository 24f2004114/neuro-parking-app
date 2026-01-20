import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/admin_app_header.dart';

class AdminParkingLotsPage extends StatefulWidget {
  const AdminParkingLotsPage({super.key});

  @override
  State<AdminParkingLotsPage> createState() => _AdminParkingLotsPageState();
}

class _AdminParkingLotsPageState extends State<AdminParkingLotsPage> {
  bool loading = true;
  List lots = [];

  @override
  void initState() {
    super.initState();
    loadLots();
  }

  // ================= LOAD LOTS =================

  Future<void> loadLots() async {
    setState(() => loading = true);

    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/parking-locations"),
    );

    if (response.statusCode == 200) {
      setState(() {
        lots = jsonDecode(response.body);
        loading = false;
      });
    } else {
      setState(() => loading = false);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Parking Lots"),
      backgroundColor: const Color(0xFFF9FAFB),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : lots.isEmpty
              ? const Center(child: Text("No parking lots found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: lots.length,
                  itemBuilder: (_, i) => _LotCard(
                    lot: lots[i],
                    onRefresh: loadLots,
                  ),
                ),
    );
  }
}

// ================= LOT CARD =================

class _LotCard extends StatelessWidget {
  final dynamic lot;
  final VoidCallback onRefresh;

  const _LotCard({
    required this.lot,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER =====
          Row(
            children: [
              Expanded(
                child: Text(
                  lot["name"],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StatusChip(available: lot["available"]),
            ],
          ),

          const SizedBox(height: 12),

          _info("Price", "₹${lot["price"]}/hr"),
          _info("Total Spots", lot["total"].toString()),
          _info("Available", lot["available"].toString()),

          const SizedBox(height: 16),

          // ===== ACTIONS =====
          Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.edit, size: 18),
                label: const Text("Edit"),
                onPressed: () {
                  _showEditDialog(context, lot, onRefresh);
                },
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete, size: 18),
                label: const Text("Delete"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                ),
                onPressed: () {
                  _confirmDelete(context, lot["lot_id"], onRefresh);
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

// ================= STATUS CHIP =================

class _StatusChip extends StatelessWidget {
  final int available;
  const _StatusChip({required this.available});

  @override
  Widget build(BuildContext context) {
    final bool ok = available > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: ok
            ? Colors.green.withOpacity(0.15)
            : Colors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        ok ? "Available" : "Full",
        style: TextStyle(
          color: ok ? Colors.green : Colors.red,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ================= EDIT DIALOG (REAL API) =================

void _showEditDialog(
  BuildContext context,
  dynamic lot,
  VoidCallback onRefresh,
) {
  final priceCtrl =
      TextEditingController(text: lot["price"].toString());

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Edit Price"),
      content: TextField(
        controller: priceCtrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: "Price per hour",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          child: const Text("Save"),
          onPressed: () async {
            Navigator.pop(context);

            final user = FirebaseAuth.instance.currentUser!;
            final token = await user.getIdToken();

            final response = await http.put(
              Uri.parse(
                "https://neuro-parking.onrender.com/api/admin/update-lot/${lot["lot_id"]}",
              ),
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "application/json",
              },
              body: jsonEncode({
                "price": double.parse(priceCtrl.text),
              }),
            );

            if (response.statusCode == 200) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Price updated successfully")),
              );
              onRefresh();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Failed to update price")),
              );
            }
          },
        ),
      ],
    ),
  );
}

// ================= DELETE CONFIRM (REAL API) =================

void _confirmDelete(
  BuildContext context,
  int lotId,
  VoidCallback onRefresh,
) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Delete Parking Lot"),
      content: const Text(
        "This will permanently delete the parking lot and all its spots.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text("Delete"),
          onPressed: () async {
            Navigator.pop(context);

            final user = FirebaseAuth.instance.currentUser!;
            final token = await user.getIdToken();

            final response = await http.delete(
              Uri.parse(
                "https://neuro-parking.onrender.com/api/admin/delete-lot/$lotId",
              ),
              headers: {"Authorization": "Bearer $token"},
            );

            if (response.statusCode == 200) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Parking lot deleted")),
              );
              onRefresh();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Failed to delete parking lot")),
              );
            }
          },
        ),
      ],
    ),
  );
}
