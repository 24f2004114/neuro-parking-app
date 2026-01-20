import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../booking_history_page.dart';
import '../utils/auth_utils.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      titleSpacing: 24,
      title: SvgPicture.asset(
        "assets/logo/neuro_parking_logo.svg",
        height: 34,
      ),
      actions: [
        TextButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const BookingHistoryPage(),
              ),
            );
          },
          icon: const Icon(Icons.history, size: 18),
          label: const Text("History"),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: () => logout(context),
          icon: const Icon(Icons.logout, size: 18),
          label: const Text("Logout"),
          style: TextButton.styleFrom(
            foregroundColor: Colors.redAccent,
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}
