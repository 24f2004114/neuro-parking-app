import 'dart:math';
import 'package:flutter/material.dart';

class BackgroundBubbles extends StatefulWidget {
  const BackgroundBubbles({super.key});

  @override
  State<BackgroundBubbles> createState() => _BackgroundBubblesState();
}

class _BackgroundBubblesState extends State<BackgroundBubbles>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  final random = Random();

  final colors = const [
    Color(0xFFE5E7EB),
    Color(0xFFDCEAFE),
    Color(0xFFF3F4F6),
  ];

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120), // 🔥 VERY SLOW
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
          children: List.generate(16, (i) {
            final bubbleSize = random.nextDouble() * 180 + 120;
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
                  shape: BoxShape.circle,
                  color: colors[i % colors.length].withOpacity(0.06),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
