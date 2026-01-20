import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AdminBackground extends StatelessWidget {
  final Widget child;

  const AdminBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ===== FIXED BACKGROUND =====
        Positioned.fill(
          child: SvgPicture.asset(
            "assets/backgrounds/admin.svg",
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
        ),

        // ===== CONTENT LAYER =====
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}
