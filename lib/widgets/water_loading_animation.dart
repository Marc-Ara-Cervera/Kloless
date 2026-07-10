import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/summer_theme.dart';

class WaterLoadingScreen extends StatefulWidget {
  final bool isExiting;
  const WaterLoadingScreen({super.key, this.isExiting = false});

  @override
  State<WaterLoadingScreen> createState() => _WaterLoadingScreenState();
}

class _WaterLoadingScreenState extends State<WaterLoadingScreen> with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _levelController;
  final List<_Bubble> _bubbles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (!isTest) {
      _waveController.repeat();
    }

    _levelController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Más rápido
    );
    
    if (widget.isExiting) {
      _levelController.value = 1.0;
    } else {
      _levelController.forward();
    }

    // Initialize bubbles (Menos burbujas)
    for (int i = 0; i < 8; i++) {
      _bubbles.add(_Bubble(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 12 + 6,
        speed: _random.nextDouble() * 0.015 + 0.005,
        wobbleSpeed: _random.nextDouble() * 2 + 1,
      ));
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _levelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold transparente para que se vea la cámara detrás
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: Listenable.merge([_waveController, _levelController]),
            builder: (context, child) {
              for (var bubble in _bubbles) {
                bubble.y -= bubble.speed;
                if (bubble.y < 0) {
                  bubble.y = 1.0;
                  bubble.x = _random.nextDouble();
                }
              }

              return CustomPaint(
                painter: _WaterPainter(
                  waveAnimation: _waveController.value,
                  levelAnimation: _levelController.value,
                  bubbles: _bubbles,
                ),
                child: Container(),
              );
            },
          ),
          if (!widget.isExiting)
            Center(
              child: FadeTransition(
                opacity: _levelController, // El texto aparece suavemente
                child: _WaveText(waveAnimation: _waveController),
              ),
            ),
        ],
      ),
    );
  }
}

class _WaveText extends StatelessWidget {
  final Animation<double> waveAnimation;

  const _WaveText({required this.waveAnimation});

  @override
  Widget build(BuildContext context) {
    const text = 'nutrificando';
    final chars = text.split('');

    return AnimatedBuilder(
      animation: waveAnimation,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(chars.length, (index) {
            // Cada letra tiene un pequeño desfase en el offset basado en su índice
            final offset = math.sin((waveAnimation.value * math.pi * 2) + (index * 0.4)) * 12;
            return Transform.translate(
              offset: Offset(0, offset),
              child: Text(
                chars[index],
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        const Shadow(color: Colors.black26, offset: Offset(0, 3), blurRadius: 6),
                      ],
                    ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _Bubble {
  double x;
  double y;
  double radius;
  double speed;
  double wobbleSpeed;

  _Bubble({
    required this.x, 
    required this.y, 
    required this.radius, 
    required this.speed,
    required this.wobbleSpeed,
  });
}

class _WaterPainter extends CustomPainter {
  final double waveAnimation;
  final double levelAnimation;
  final List<_Bubble> bubbles;

  _WaterPainter({
    required this.waveAnimation,
    required this.levelAnimation,
    required this.bubbles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Water level: smoothly rises from bottom (0%) to near top (90%)
    final curve = Curves.easeOutCubic.transform(levelAnimation);
    final waterLevel = size.height * (1.0 - (curve * 0.9));

    // Colores vectoriales opacos para crear el efecto 3D plano
    final paintBack = Paint()
      ..color = const Color(0xFF135B5A)
      ..style = PaintingStyle.fill;
      
    final paintMid = Paint()
      ..color = SummerTheme.tertiary
      ..style = PaintingStyle.fill;

    final paintFront = Paint()
      ..color = const Color(0xFF238786)
      ..style = PaintingStyle.fill;

    // Dibujar las olas de fondo a frente (sin transparencia)
    _drawWave(canvas, size, waterLevel, waveAnimation, 0.0, 1.5, 30.0, paintBack);
    _drawWave(canvas, size, waterLevel + 20, waveAnimation, 0.33, 2.0, 20.0, paintMid);
    _drawWave(canvas, size, waterLevel + 40, waveAnimation, 0.66, 1.2, 25.0, paintFront);

    // Las burbujas también deben ser sólidas para mantener el estilo gráfico
    final solidBubblePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var bubble in bubbles) {
      // Only draw bubble if it's below the highest water line
      final highestWaterLine = waterLevel - 40;
      final bubbleY = highestWaterLine + (size.height - highestWaterLine) * bubble.y;
      
      if (bubbleY < size.height && bubbleY > highestWaterLine) {
        // Wobble the x position for organic rising movement
        final wobble = math.sin(waveAnimation * math.pi * 2 * bubble.wobbleSpeed) * 15;
        final bubbleX = size.width * bubble.x + wobble;
        
        canvas.drawCircle(Offset(bubbleX, bubbleY), bubble.radius, solidBubblePaint);
        
        // Add a small highlight to the bubble for 3D glass effect
        final highlightPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.8)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(bubbleX - bubble.radius * 0.3, bubbleY - bubble.radius * 0.3), 
          bubble.radius * 0.2, 
          highlightPaint
        );
      }
    }
  }

  void _drawWave(Canvas canvas, Size size, double baseHeight, double time, double offset, double frequency, double amplitude, Paint paint) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, baseHeight);
    
    for (double i = 0; i <= size.width; i += 5) {
      // time represents 0 to 1 over the duration. offset shifts the wave phase.
      // freq controls how many waves fit on screen.
      final y = baseHeight + math.sin((i / size.width * frequency * math.pi * 2) + ((time + offset) * math.pi * 2)) * amplitude;
      path.lineTo(i, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaterPainter oldDelegate) {
    return true; // Re-paint on every tick for fluid animation
  }
}
