import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

import 'widgets/app_header.dart';

class PaymentPage extends StatefulWidget {
  final int bookingId;
  final DateTime startTime;

  const PaymentPage({
    super.key,
    required this.bookingId,
    required this.startTime,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late Timer _timer;
  Duration elapsed = Duration.zero;

  bool showPayment = false;
  bool processing = false;

  double liveCost = 0;
  static const double pricePerHour = 50;

  @override
  void initState() {
    super.initState();
    _update();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _update());
  }

  void _update() {
    if (!mounted) return;

    setState(() {
      elapsed = DateTime.now().difference(widget.startTime);
      liveCost =
          double.parse(((elapsed.inSeconds / 3600) * pricePerHour)
              .toStringAsFixed(2));
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String format(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return "$h:$m:$s";
  }

  // ================= PAY & RELEASE =================

  Future<void> payAndRelease() async {
    if (processing) return;

    setState(() => processing = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final token = await user.getIdToken();

      final response = await http.post(
        Uri.parse("https://neuro-parking.onrender.com/api/release/${widget.bookingId}"),
        headers: {"Authorization": "Bearer $token"},
      );

      final data = jsonDecode(response.body);

      final cost = data["cost"] ?? liveCost;
      final duration = data["duration_hours"] ??
          double.parse((elapsed.inSeconds / 3600).toStringAsFixed(2));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Paid ₹$cost • Duration $duration hrs",
          ),
        ),
      );

      Navigator.pop(context); // 🔥 MapPage will refresh
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment failed: $e")),
      );
    } finally {
      if (mounted) setState(() => processing = false);
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(),
      body: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.18,
              child: SvgPicture.asset(
                "assets/backgrounds/payment.svg",
                fit: BoxFit.contain,
              ),
            ),
          ),
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: showPayment ? _paymentCard() : _activeCard(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeCard() {
    return _Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Parking Session",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            format(elapsed),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => showPayment = true),
              child: const Text("Release Spot"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    return _Card(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Payment Summary",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          _row("Time", format(elapsed)),
          _row("Rate", "₹$pricePerHour / hr"),
          const Divider(height: 28),
          _row("Total", "₹$liveCost", bold: true),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      processing ? null : () => setState(() => showPayment = false),
                  child: const Text("Cancel"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: processing ? null : payAndRelease,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: processing
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Pay & Complete"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: const TextStyle(color: Colors.grey)),
          Text(
            v,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 420,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            blurRadius: 24,
            offset: Offset(0, 12),
            color: Color(0x1F000000),
          ),
        ],
      ),
      child: child,
    );
  }
}

