import 'package:flutter/material.dart';
import 'widgets/site_header.dart';
import 'widgets/hero_section.dart';
import 'widgets/features_section.dart';
import 'widgets/about_section.dart';
import 'widgets/footer_section.dart';
import 'widgets/background_bubbles.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      body: Stack(
        children: [
          const BackgroundBubbles(),
          SingleChildScrollView(
            child: Column(
              children: const [
                SiteHeader(), // ✅ NORMAL WIDGET
                HeroSection(),
                FeaturesSection(),
                AboutSection(),
                FooterSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
