import 'dart:math';
import 'package:flutter/material.dart';

class FloatingBubbles extends StatefulWidget {
  const FloatingBubbles({super.key});

  @override
  State<FloatingBubbles> createState() => _FloatingBubblesState();
}

class _FloatingBubblesState extends State<FloatingBubbles>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  final random = Random();

  final colors = const [
    Color(0xFFDCEAFE), // powder blue
    Color(0xFFEDE9FE), // soft lavender
    Color(0xFFF3F4F6), // light grey
  ];

  @override
  void initState() {
    super.initState();

    // 🔥 VERY SLOW animation (2 minutes)
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return Stack(
          children: List.generate(14, (i) {
            final bubbleSize = random.nextDouble() * 140 + 80;
            final dx = random.nextDouble() * size.width;
            final dy =
                size.height * ((controller.value + random.nextDouble()) % 1);

            return Positioned(
              left: dx,
              top: dy,
              child: Container(
                width: bubbleSize,
                height: bubbleSize,
                decoration: BoxDecoration(
                  color: colors[i % colors.length].withOpacity(0.08), // 🔥 subtle
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
