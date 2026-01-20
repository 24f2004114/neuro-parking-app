import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/admin_app_header.dart';

class AdminMapPage extends StatefulWidget {
  const AdminMapPage({super.key});

  @override
  State<AdminMapPage> createState() => _AdminMapPageState();
}

class _AdminMapPageState extends State<AdminMapPage> {
  GoogleMapController? mapController;
  final Set<Marker> markers = {};

  LatLng? selectedLocation;

  static const LatLng initialLocation =
      LatLng(22.5726, 88.3639); // Kolkata

  @override
  void initState() {
    super.initState();
    loadExistingLots(); // 🔥 IMPORTANT
  }

  // ================= LOAD EXISTING LOTS =================

  Future<void> loadExistingLots() async {
    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/parking-locations"),
    );

    if (response.statusCode != 200) return;

    final List data = jsonDecode(response.body);

    final Set<Marker> loadedMarkers = {};

    for (var lot in data) {
      loadedMarkers.add(
        Marker(
          markerId: MarkerId("lot_${lot["lot_id"]}"),
          position: LatLng(lot["lat"], lot["lng"]),
          infoWindow: InfoWindow(
            title: lot["name"],
            snippet:
                "₹${lot["price"]}/hr • Spots: ${lot["available"]}/${lot["total"]}",
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure, // 🔵 existing lots
          ),
        ),
      );
    }

    setState(() {
      markers
        ..clear()
        ..addAll(loadedMarkers);
    });
  }

  // ================= MAP TAP (ADD NEW LOT) =================

  void onMapTap(LatLng position) {
    setState(() {
      selectedLocation = position;

      // Remove previous temp marker
      markers.removeWhere(
        (m) => m.markerId.value == "new_lot",
      );

      markers.add(
        Marker(
          markerId: const MarkerId("new_lot"),
          position: position,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueRed, // 🔴 new lot
          ),
        ),
      );
    });

    openAddLotSheet(position);
  }

  // ================= ADD LOT SHEET =================

  void openAddLotSheet(LatLng position) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final spotsCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add Parking Lot",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Parking Lot Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price per Hour (₹)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: spotsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Total Spots",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => addParkingLot(
                  nameCtrl.text,
                  priceCtrl.text,
                  spotsCtrl.text,
                  position,
                ),
                child: const Text("Add Parking Lot"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= ADD LOT API =================

  Future<void> addParkingLot(
    String name,
    String price,
    String spots,
    LatLng position,
  ) async {
    Navigator.pop(context);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await user.getIdToken();

    final response = await http.post(
      Uri.parse("https://neuro-parking.onrender.com/api/admin/add-lot"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "lat": position.latitude,
        "lng": position.longitude,
        "price": double.parse(price),
        "spots": int.parse(spots),
      }),
    );

    final data = jsonDecode(response.body);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(data["message"] ?? "Parking lot added")),
    );

    selectedLocation = null;
    await loadExistingLots(); // 🔥 refresh map
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Parking Map Editor"),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: initialLocation,
          zoom: 12,
        ),
        markers: markers,
        onMapCreated: (c) => mapController = c,
        onTap: onMapTap,
      ),
    );
  }
}
