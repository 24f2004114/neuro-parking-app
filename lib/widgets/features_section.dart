import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/text_styles.dart';

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF8E8),
      padding: const EdgeInsets.symmetric(vertical: 140),
      child: Column(
        children: [
          const Text("Features", style: AppText.headingL),
          const SizedBox(height: 16),
          const Text(
            "Designed to reduce friction, not add it.",
            style: AppText.bodyM,
          ),
          const SizedBox(height: 80),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _FeatureCard(
                title: "Real-time availability",
                text:
                    "See parking availability instantly, without guesswork.",
              ),
              SizedBox(width: 48),
              _FeatureCard(
                title: "Smart booking",
                text: "Book, pay, and release parking spots seamlessly.",
              ),
              SizedBox(width: 48),
              _FeatureCard(
                title: "Admin insights",
                text:
                    "Clear analytics and control for parking operators.",
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String text;

  const _FeatureCard({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(
          "assets/backgrounds/features.svg",
          width: 320,
        ),
        SizedBox(
          width: 240,
          child: Column(
            children: [
              Text(title, style: AppText.headingM, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              Text(text,
                  style: AppText.bodyM, textAlign: TextAlign.center),
            ],
          ),
        ),
      ],
    );
  }
}
