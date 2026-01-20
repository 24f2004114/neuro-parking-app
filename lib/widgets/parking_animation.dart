import 'package:flutter/material.dart';
import 'dart:math';

class ParkingAnimation extends StatefulWidget {
  const ParkingAnimation({super.key});

  @override
  State<ParkingAnimation> createState() => _ParkingAnimationState();
}

class _ParkingAnimationState extends State<ParkingAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget slot({bool filled = false}) {
    return Container(
      width: 80,
      height: 28,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: filled
            ? const Color(0xFF9AD7C5)
            : const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }

  Widget vehicle(double offset) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final dy = sin(controller.value * 2 * pi) * offset;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Container(
            width: 70,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF7C8CF8),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              slot(),
              slot(filled: true),
              slot(),
            ],
          ),
          const SizedBox(height: 30),
          vehicle(6),
        ],
      ),
    );
  }
}
