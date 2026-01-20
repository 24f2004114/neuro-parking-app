import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/admin_app_header.dart';
import 'widgets/admin_stat_card.dart';
import 'widgets/admin_background.dart';

import 'admin_map_page.dart';
import 'admin_analytics_page.dart';
import 'admin_add_lot_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  bool loading = true;

  int totalBookings = 0;
  int activeBookings = 0;
  double revenue = 0.0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  // ================= LOAD ANALYTICS =================

  Future<void> loadAnalytics() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final token = await user.getIdToken();

    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/admin/analytics"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode != 200) {
      setState(() => loading = false);
      return;
    }

    final data = jsonDecode(response.body);

    setState(() {
      totalBookings = data["total_bookings"];
      activeBookings = data["active_bookings"];
      revenue = (data["revenue"] as num).toDouble();
      loading = false;
    });
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Admin Dashboard"),
      body: AdminBackground(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===== OVERVIEW =====
                    const Text(
                      "Overview",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ===== STATS GRID =====
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 900;

                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: isWide ? 3 : 1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: isWide ? 2.4 : 3.2,
                          children: [
                            AdminStatCard(
                              title: "Total Bookings",
                              value: totalBookings.toString(),
                              icon: Icons.book_online,
                              color: Colors.blue,
                            ),
                            AdminStatCard(
                              title: "Active Bookings",
                              value: activeBookings.toString(),
                              icon: Icons.local_parking,
                              color: Colors.orange,
                            ),
                            AdminStatCard(
                              title: "Revenue",
                              value:
                                  "₹${revenue.toStringAsFixed(2)}",
                              icon: Icons.currency_rupee,
                              color: Colors.green,
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 40),

                    // ===== QUICK ACTIONS =====
                    const Text(
                      "Quick Actions",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _QuickActionButton(
                          icon: Icons.map,
                          label: "View Parking Map",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminMapPage(),
                              ),
                            );
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.analytics,
                          label: "Revenue Analytics",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminAnalyticsPage(),
                              ),
                            );
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.add_location_alt,
                          label: "Add Parking Lot",
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminAddLotPage(),
                              ),
                            );
                          },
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

// ================= QUICK ACTION BUTTON =================

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 28,
              color: const Color(0xFF2563EB),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
