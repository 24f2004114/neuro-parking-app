import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../login_page.dart';
import '../signup_page.dart';

class SiteHeader extends StatelessWidget {
  const SiteHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // ===== LOGO (LEFT) =====
          SvgPicture.asset(
            "assets/logo/neuro_parking_logo.svg",
            height: 36,
          ),

          // ===== CENTER NAV =====
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _NavItem(
                  label: "Features",
                  onTap: () {
                    // TODO: Scroll to FeaturesSection
                  },
                ),
                const SizedBox(width: 32),
                _NavItem(
                  label: "About",
                  onTap: () {
                    // TODO: Scroll to AboutSection
                  },
                ),
                const SizedBox(width: 32),
                _NavItem(
                  label: "Contact",
                  onTap: () {
                    // TODO: Scroll to FooterSection / Contact
                  },
                ),
              ],
            ),
          ),

          // ===== AUTH ACTIONS (RIGHT) =====
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            child: const Text(
              "Log in",
              style: TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 12),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignupPage()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDCEAFE),
              foregroundColor: const Color(0xFF1E3A8A),
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Sign up"),
          ),
        ],
      ),
    );
  }
}

// ================= NAV ITEM =================

class _NavItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
      ),
    );
  }
}
