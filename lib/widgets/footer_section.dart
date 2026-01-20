import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/text_styles.dart';

class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF8E8),
      padding: const EdgeInsets.only(top: 120),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // ===== BACKGROUND SVG =====
          SvgPicture.asset(
            "assets/backgrounds/footer.svg",
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          // ===== CONTENT =====
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 48,
            ),
            child: Column(
              children: [
                const Text(
                  "Neuro Parking",
                  style: AppText.headingM,
                ),
                const SizedBox(height: 12),
                const Text(
                  "Smart parking, thoughtfully designed.",
                  style: AppText.bodyM,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // ===== LINKS =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    _FooterLink("Features"),
                    SizedBox(width: 28),
                    _FooterLink("Services"),
                    SizedBox(width: 28),
                    _FooterLink("About"),
                    SizedBox(width: 28),
                    _FooterLink("Contact"),
                  ],
                ),

                const SizedBox(height: 40),

                const Divider(
                  color: Color(0xFFE5E7EB),
                  thickness: 1,
                ),

                const SizedBox(height: 20),

                const Text(
                  "© 2026 Neuro Parking. All rights reserved.",
                  style: AppText.bodyS,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= FOOTER LINK =================

class _FooterLink extends StatelessWidget {
  final String label;
  const _FooterLink(this.label);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}
