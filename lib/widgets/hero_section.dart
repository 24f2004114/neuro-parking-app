import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/text_styles.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 120),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SvgPicture.asset(
              "assets/backgrounds/main.svg",
              width: 980,
              fit: BoxFit.contain,
            ),

            SizedBox(
              width: 620,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    "Park smarter,\nnot harder.",
                    textAlign: TextAlign.center,
                    style: AppText.headingXL,
                  ),
                  SizedBox(height: 24),
                  Text(
                    "A calm, intelligent way to find and manage parking\nwithout chaos.",
                    textAlign: TextAlign.center,
                    style: AppText.bodyL,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
