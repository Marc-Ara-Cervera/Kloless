import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class DuoAnimatedWaves extends StatefulWidget {
  final double height;
  final Color wave1Color;
  final Color wave2Color;

  const DuoAnimatedWaves({
    super.key,
    this.height = 200.0,
    this.wave1Color = const Color(0x33FF8264), // SummerTheme.yellowSunshine with 0.2 opacity
    this.wave2Color = const Color(0x22F35230), // Slightly darker orange/primary with 0.15 opacity
  });

  @override
  State<DuoAnimatedWaves> createState() => _DuoAnimatedWavesState();
}

class _DuoAnimatedWavesState extends State<DuoAnimatedWaves> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      _controller.value = 0.5;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: _WavesPainter(
              progress: _controller.value,
              color1: widget.wave1Color,
              color2: widget.wave2Color,
            ),
          ),
        );
      },
    );
  }
}

class _WavesPainter extends CustomPainter {
  final double progress;
  final Color color1;
  final Color color2;

  _WavesPainter({
    required this.progress,
    required this.color1,
    required this.color2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Wave 1 moving left to right
    final paint1 = Paint()
      ..color = color1
      ..style = PaintingStyle.fill;
    
    // Wave 2 moving right to left
    final paint2 = Paint()
      ..color = color2
      ..style = PaintingStyle.fill;

    final path1 = Path();
    final path2 = Path();

    // Paint Wave 2 first
    path2.moveTo(0, size.height);
    path2.lineTo(0, size.height * 0.4);
    
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height * 0.55 +
          math.sin((x / size.width * 2 * math.pi) - (progress * 2 * math.pi)) * 14.0 +
          math.cos((x / size.width * 4 * math.pi) - (progress * 2 * math.pi)) * 4.0;
      path2.lineTo(x, y);
    }
    path2.lineTo(size.width, size.height);
    path2.close();
    canvas.drawPath(path2, paint2);

    // Paint Wave 1
    path1.moveTo(0, size.height);
    path1.lineTo(0, size.height * 0.45);
    
    for (double x = 0; x <= size.width; x += 2) {
      final y = size.height * 0.50 +
          math.sin((x / size.width * 2 * math.pi) + (progress * 2 * math.pi)) * 12.0 +
          math.cos((x / size.width * 3 * math.pi) + (progress * 2 * math.pi)) * 5.0;
      path1.lineTo(x, y);
    }
    path1.lineTo(size.width, size.height);
    path1.close();
    canvas.drawPath(path1, paint1);
  }

  @override
  bool shouldRepaint(covariant _WavesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color1 != color1 ||
        oldDelegate.color2 != color2;
  }
}
