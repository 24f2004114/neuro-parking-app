import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminAppHeader extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;

  const AdminAppHeader({
    super.key,
    required this.title,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: true,
      titleSpacing: 0,
      toolbarHeight: 70,

      title: Row(
        children: [
          const SizedBox(width: 16),

          // ===== LOGO =====
          SvgPicture.asset(
            "assets/logo/neuro_parking_logo.svg",
            height: 34,
          ),

          const SizedBox(width: 24),

          // ===== CENTER TITLE =====
          Expanded(
            child: Center(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
            ),
          ),
        ],
      ),

      // ===== LOGOUT =====
      actions: [
        IconButton(
          tooltip: "Logout",
          icon: const Icon(
            Icons.logout_rounded,
            color: Color(0xFF6B7280),
          ),
          onPressed: _logout,
        ),
        const SizedBox(width: 16),
      ],

      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          color: const Color(0xFFE5E7EB),
        ),
      ),
    );
  }
}
