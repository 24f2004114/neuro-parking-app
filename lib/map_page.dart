import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'payment_page.dart';
import 'widgets/app_header.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  // ================= MAP =================
  final Set<Marker> markers = {};
  GoogleMapController? mapController;

  static const LatLng initialLocation =
      LatLng(22.5726, 88.3639); // Kolkata

  // ================= BOOKING =================
  int? activeBookingId;
  DateTime? bookingStartTime;
  bool _bookingLoaded = false;

  // ================= SEARCH =================
  final TextEditingController searchController = TextEditingController();
  List<dynamic> suggestions = [];
  bool showSuggestions = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await syncActiveBooking();
    await loadParkingLocations();
  }

  // ================= ACTIVE BOOKING =================

  Future<void> syncActiveBooking() async {
    if (_bookingLoaded) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await user.getIdToken();

    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/active-booking"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) return;

    final data = jsonDecode(response.body);

    if (data["active"] == true) {
      setState(() {
        activeBookingId = data["booking_id"];
        bookingStartTime =
            DateTime.parse("${data["start_time"]}Z").toLocal();
        _bookingLoaded = true;
      });
    } else {
      setState(() {
        activeBookingId = null;
        bookingStartTime = null;
        _bookingLoaded = false;
      });
    }
  }

  // ================= PARKING LOTS =================

  Future<void> loadParkingLocations() async {
    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/parking-locations"),
    );

    if (response.statusCode != 200) return;

    final List data = jsonDecode(response.body);
    final Set<Marker> loaded = {};

    for (var lot in data) {
      loaded.add(
        Marker(
          markerId: MarkerId(lot["lot_id"].toString()),
          position: LatLng(lot["lat"], lot["lng"]),
          infoWindow: InfoWindow(
            title: lot["name"],
            snippet:
                "₹${lot["price"]}/hr | Available: ${lot["available"]}",
          ),
          onTap: () => openBookingSheet(lot),
        ),
      );
    }

    setState(() {
      markers
        ..clear()
        ..addAll(loaded);
    });
  }

  // ================= SEARCH LOGIC =================

  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchSuggestions(value);
    });
  }

  Future<void> fetchSuggestions(String query) async {
    if (query.length < 3) {
      setState(() {
        suggestions.clear();
        showSuggestions = false;
      });
      return;
    }

    final url = Uri.parse(
      "https://nominatim.openstreetmap.org/search"
      "?q=$query&format=json&limit=5",
    );

    final response = await http.get(
      url,
      headers: {"User-Agent": "neuro-parking-app"},
    );

    if (response.statusCode != 200) return;

    setState(() {
      suggestions = jsonDecode(response.body);
      showSuggestions = true;
    });
  }

  void selectSuggestion(dynamic place) {
    final lat = double.parse(place["lat"]);
    final lon = double.parse(place["lon"]);

    searchController.text = place["display_name"];

    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(lat, lon),
          zoom: 14,
        ),
      ),
    );

    setState(() {
      showSuggestions = false;
      suggestions.clear();
    });
  }

  // ================= BOOKING SHEET =================

  void openBookingSheet(dynamic lot) {
    final vehicleCtrl = TextEditingController();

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
            Text(
              lot["name"],
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text("₹${lot["price"]}/hour"),
            Text("Available: ${lot["available"]}"),
            const SizedBox(height: 16),
            TextField(
              controller: vehicleCtrl,
              decoration: const InputDecoration(
                labelText: "Vehicle Number",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("Book Spot"),
                onPressed: () =>
                    bookSpot(lot["lot_id"], vehicleCtrl.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> bookSpot(int lotId, String vehicle) async {
    Navigator.pop(context);

    final user = FirebaseAuth.instance.currentUser!;
    final token = await user.getIdToken();

    final response = await http.post(
      Uri.parse("https://neuro-parking.onrender.com/api/book"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "lot_id": lotId,
        "vehicle_number": vehicle,
      }),
    );

    final data = jsonDecode(response.body);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(data["message"])));

    _bookingLoaded = false;
    await syncActiveBooking();
    await loadParkingLocations();
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition:
                const CameraPosition(target: initialLocation, zoom: 12),
            markers: markers,
            onMapCreated: (c) => mapController = c,
          ),

          // ===== SEARCH BAR =====
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    decoration: const InputDecoration(
                      hintText: "Search location",
                      prefixIcon: Icon(Icons.search),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(14),
                    ),
                  ),
                ),

                if (showSuggestions)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: suggestions.length,
                      itemBuilder: (_, i) {
                        final place = suggestions[i];
                        return ListTile(
                          leading:
                              const Icon(Icons.location_on_outlined),
                          title: Text(
                            place["display_name"],
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => selectSuggestion(place),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // ===== ACTIVE SESSION BUTTON =====
          if (activeBookingId != null && bookingStartTime != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.timer),
                label: const Text(
                  "View Parking Session",
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentPage(
                        bookingId: activeBookingId!,
                        startTime: bookingStartTime!,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
