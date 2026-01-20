import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

import 'widgets/admin_app_header.dart';
import 'widgets/admin_background.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  bool loading = true;
  List<Map<String, dynamic>> revenueData = [];

  @override
  void initState() {
    super.initState();
    loadRevenue();
  }

  Future<void> loadRevenue() async {
    final user = FirebaseAuth.instance.currentUser!;
    final token = await user.getIdToken();

    final response = await http.get(
      Uri.parse("https://neuro-parking.onrender.com/api/admin/revenue-daily"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      revenueData = data
          .map((e) => {
                "date": DateTime.parse(e["date"]),
                "revenue": (e["revenue"] as num).toDouble(),
              })
          .toList();
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdminAppHeader(title: "Revenue Analytics"),
      body: AdminBackground(
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : revenueData.isEmpty
                ? const Center(child: Text("No revenue data yet"))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Daily Revenue Trend",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 24),

                        Container(
                          height: 420,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border:
                                Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: _buildLineChart(),
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildLineChart() {
    final spots = <FlSpot>[];

    for (int i = 0; i < revenueData.length; i++) {
      spots.add(
        FlSpot(
          i.toDouble(),
          revenueData[i]["revenue"] as double,
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          horizontalInterval: 100,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, _) =>
                  Text("₹${value.toInt()}"),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                if (index < 0 || index >= revenueData.length) {
                  return const SizedBox();
                }
                final d = revenueData[index]["date"] as DateTime;
                return Text("${d.day}/${d.month}");
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Colors.green,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.green.withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }
}
