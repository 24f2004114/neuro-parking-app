import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/text_styles.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 140),
      color: const Color(0xFFFFF8E8),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            SvgPicture.asset(
              "assets/backgrounds/about.svg",
              width: 860,
            ),
            SizedBox(
              width: 560,
              child: Column(
                children: const [
                  Text("About Neuro Parking",
                      style: AppText.headingL,
                      textAlign: TextAlign.center),
                  SizedBox(height: 24),
                  Text(
                    "Neuro Parking removes friction from everyday parking by "
                    "combining real-time intelligence with thoughtful design. "
                    "We focus on calm experiences for drivers and operators alike.",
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
