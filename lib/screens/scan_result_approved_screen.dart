import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../services/ai_scanner_service.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_button.dart';
import '../widgets/food_card.dart';
import '../services/llm_ai_service.dart';
import '../providers/shopping_list_provider.dart';
import '../models/shopping_list_item.dart';
import '../utils/food_details_manager.dart';

import 'dart:math' as math;

class ScanResultApprovedScreen extends StatefulWidget {
  final ScanResult result;

  const ScanResultApprovedScreen({super.key, required this.result});

  @override
  State<ScanResultApprovedScreen> createState() => _ScanResultApprovedScreenState();
}

class _ScanResultApprovedScreenState extends State<ScanResultApprovedScreen> with SingleTickerProviderStateMixin {
  List<FoodCardData> _alternatives = [];
  bool _loadingAlternatives = false;
  late final AnimationController _badgeController;
  late final Animation<double> _badgeScale;

  @override
  void initState() {
    super.initState();
    _alternatives = List.from(widget.result.foodCards);
    _badgeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _badgeScale = CurvedAnimation(
      parent: _badgeController,
      curve: Curves.elasticOut,
    );
    _badgeController.forward();
  }

  @override
  void dispose() {
    _badgeController.dispose();
    super.dispose();
  }

  Future<void> _buscarAlternativas() async {
    setState(() {
      _loadingAlternatives = true;
    });

    try {
      final profile = Provider.of<UserProfileProvider>(context, listen: false);
      final llmScanner = LLMAiService(apiKey: profile.apiKey);
      final alts = await llmScanner.findAlternativesWithAI(
        widget.result.estimatedCategory ?? 'yogur',
        profile,
        priorityStore: widget.result.data.store,
      );

      if (mounted) {
        setState(() {
          _alternatives = alts;
          _loadingAlternatives = false;
        });

        if (alts.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No se encontraron alternativas saludables en este momento.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: SummerTheme.errorRed,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingAlternatives = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error al buscar alternativas: $e',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: SummerTheme.errorRed,
          ),
        );
      }
    }
  }

  String _getGoalDescription(GoalType goal) {
    switch (goal) {
      case GoalType.gainMuscle:
        return 'Ganar Músculo';
      case GoalType.loseFat:
        return 'Bajar de Grasa';
      case GoalType.maintainBalance:
        return 'Mantener Equilibrio';
      case GoalType.volume:
        return 'Volumen';
      case GoalType.definition:
        return 'Definición';
      case GoalType.sportsPerformance:
        return 'Rendimiento Deportivo';
      case GoalType.generalHealth:
        return 'Salud General';
    }
  }

  void _saveToShoppingList(BuildContext context) {
    final shoppingList = context.read<ShoppingListProvider>();
    
    final item = ShoppingListItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productName: widget.result.originalName,
      calories: widget.result.data.calories,
      isApproved: widget.result.isApproved,
      addedAt: DateTime.now(),
      ean: widget.result.ean,
    );
    
    shoppingList.addItem(item);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Añadido a la lista de la compra 🛒', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: SummerTheme.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _getApprovedExplanation(UserProfileProvider profile, ScanResult result) {
    final goal = _getGoalDescription(profile.currentGoal).toLowerCase();
    return 'Tu metabolismo basal es de ${profile.bmr.toStringAsFixed(0)} kcal/día, y este producto aprobado de ${result.data.calories} kcal encaja con tus metas de $goal.';
  }

  Widget _buildWarningPill(BuildContext context, String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SummerTheme.warningOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SummerTheme.warningOrange.withValues(alpha: 0.3), width: 2),
        boxShadow: const [
          BoxShadow(
            color: SummerTheme.cardShadowColor,
            offset: Offset(0, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: SummerTheme.warningOrange),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SummerTheme.warningOrangeShadow,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<UserProfileProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: SummerTheme.backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: SummerTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Producto Apto',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.primaryGreen,
                fontWeight: FontWeight.w900,
              ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined, color: SummerTheme.primaryGreen, size: 28),
            onPressed: () => _saveToShoppingList(context),
            tooltip: 'Añadir a la lista',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Animación de confeti veraniego vectorial en segundo plano
            const Positioned.fill(
              child: IgnorePointer(
                child: _SummerConfettiWidget(),
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Badge Aprobado Estilo Duolingo 3D con animación elástica BounceIn
                        Center(
                          child: ScaleTransition(
                            scale: _badgeScale,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                color: SummerTheme.primaryGreen,
                                shape: BoxShape.circle,
                                border: Border.all(color: SummerTheme.primaryGreenShadow, width: 4),
                                boxShadow: const [
                                  BoxShadow(
                                    color: SummerTheme.cardShadowColor,
                                    offset: Offset(0, 6),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_circle_outline, color: Colors.white, size: 55),
                                  SizedBox(height: 4),
                                  Text(
                                    'APROBADO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Tarjeta de Conclusión (DuoCard)
                        DuoCard(
                          backgroundColor: Colors.white,
                          shadowColor: SummerTheme.cardShadowColor,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Análisis del Nutricionista IA',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: SummerTheme.textDark,
                                      fontWeight: FontWeight.w900,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.result.message,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: SummerTheme.textDark.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w600,
                                      height: 1.5,
                                      fontSize: 15,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        
                        if (widget.result.dynamicSections.contains('advertencias_ingredientes')) ...[
                          const SizedBox(height: 24),
                          Text(
                            'ELEMENTOS A TENER EN CUENTA',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: SummerTheme.textGrey,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          DuoCard(
                            backgroundColor: Colors.white,
                            shadowColor: SummerTheme.warningOrangeShadow,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.warning_amber_rounded, color: SummerTheme.warningOrange, size: 28),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Advertencias de Ingredientes',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            color: SummerTheme.warningOrangeShadow,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (widget.result.badNutrients.isNotEmpty || widget.result.badIngredients.isNotEmpty) ...[
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      ...widget.result.badNutrients.map((nut) => _buildWarningPill(context, nut, Icons.local_fire_department)),
                                      ...widget.result.badIngredients.map((ing) => _buildWarningPill(context, ing, Icons.block_flipped)),
                                    ],
                                  ),
                                ] else if (widget.result.ingredientWarnings.isNotEmpty) ...[
                                  Column(
                                    children: widget.result.ingredientWarnings.map((warning) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Text(
                                        warning,
                                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                        textAlign: TextAlign.center,
                                      ),
                                    )).toList(),
                                  ),
                                ] else ...[
                                  Text(
                                    'Este producto contiene ingredientes a tener en cuenta según tu perfil nutricional.',
                                    style: TextStyle(
                                      color: SummerTheme.textDark.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (widget.result.dynamicSections.contains('explicacion_biometricos')) ...[
                          const SizedBox(height: 24),
                          Text(
                            'TU PERFIL NUTRICIONAL',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: SummerTheme.textGrey,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          DuoCard(
                            backgroundColor: Colors.white,
                            shadowColor: SummerTheme.primaryBlueShadow,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Análisis Biométrico',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: SummerTheme.textDark,
                                        fontWeight: FontWeight.w900,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    const Icon(Icons.local_fire_department, color: SummerTheme.warningOrange, size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      'BMR:',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: SummerTheme.textGrey,
                                          ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${profile.bmr.toStringAsFixed(0)} kcal/día',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: SummerTheme.textDark,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.flag, color: SummerTheme.primaryGreen, size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Meta Principal:',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: SummerTheme.textGrey,
                                          ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _getGoalDescription(profile.currentGoal),
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: SummerTheme.textDark,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.info_outline, color: SummerTheme.primaryBlue, size: 24),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Contexto:',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: SummerTheme.textGrey,
                                          ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${profile.weight.toStringAsFixed(1)} kg | ${profile.age} años',
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: SummerTheme.textDark,
                                          ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 24, thickness: 2),
                                Text(
                                  _getApprovedExplanation(profile, widget.result),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: SummerTheme.textDark.withValues(alpha: 0.8),
                                        fontWeight: FontWeight.w600,
                                        height: 1.5,
                                        fontSize: 14,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ],

                        if (widget.result.dynamicSections.contains('alternativas_saludables')) ...[
                          const SizedBox(height: 24),
                          if (_loadingAlternatives) ...[
                            DuoCard(
                              backgroundColor: Colors.white,
                              shadowColor: SummerTheme.cardShadowColor,
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 50,
                                    height: 50,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(SummerTheme.primaryBlue),
                                      strokeWidth: 5,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'El nutricionista IA está analizando alternativas en el supermercado...',
                                    style: TextStyle(
                                      color: SummerTheme.textDark,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else if (_alternatives.isEmpty) ...[
                            DuoCard(
                              backgroundColor: Colors.white,
                              shadowColor: SummerTheme.cardShadowColor,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Nuestro nutricionista IA puede analizar la base de datos para ofrecerte alternativas mejores alineadas con tu objetivo.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: SummerTheme.textDark.withValues(alpha: 0.8),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  DuoButton(
                                    text: 'Buscar alternativas',
                                    color: SummerTheme.primaryBlue,
                                    shadowColor: SummerTheme.primaryBlueShadow,
                                    onPressed: _buscarAlternativas,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ] else ...[
                            Text(
                              'SUGERENCIAS RECOMENDADAS',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: SummerTheme.textGrey,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ..._alternatives.map((card) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16.0),
                                  child: GestureDetector(
                                    onTap: () => FoodDetailsManager.show(context, card.ean),
                                    child: FoodCard(food: card),
                                  ),
                                )),
                            const SizedBox(height: 16),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
                
                // Botón Volver a Escanear
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: DuoButton(
                    text: 'ESCANEAR OTRO',
                    color: SummerTheme.primaryGreen,
                    shadowColor: SummerTheme.primaryGreenShadow,
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  double x;
  double y;
  double size;
  double speed;
  double angle;
  double rotation;
  double rotationSpeed;
  Color color;
  int type; // 0: circulo, 1: rodaja de sandia, 2: porcion triangulo
  double driftSpeed;
  double driftOffset;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.angle,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
    required this.type,
    required this.driftSpeed,
    required this.driftOffset,
  });
}

class _SummerConfettiWidget extends StatefulWidget {
  const _SummerConfettiWidget();

  @override
  State<_SummerConfettiWidget> createState() => _SummerConfettiWidgetState();
}

class _SummerConfettiWidgetState extends State<_SummerConfettiWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      _controller.value = 0.0;
    } else {
      _controller.repeat();
    }

    final random = math.Random();
    _particles = List.generate(40, (index) {
      return _ConfettiParticle(
        x: random.nextDouble(),
        y: random.nextDouble() * -1.5 - 0.1,
        size: random.nextDouble() * 12 + 12,
        speed: random.nextDouble() * 0.003 + 0.0015,
        angle: random.nextDouble() * math.pi * 2,
        rotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: (random.nextDouble() - 0.5) * 1.5,
        color: _getRandomSummerColor(random),
        type: random.nextInt(3),
        driftSpeed: random.nextDouble() * 1.5 + 0.5,
        driftOffset: random.nextDouble() * math.pi * 2,
      );
    });

    _controller.addListener(() {
      final random = math.Random();
      for (var p in _particles) {
        p.y += p.speed;
        p.rotation += p.rotationSpeed * 0.01;
        p.driftOffset += p.driftSpeed * 0.015;
        p.x += math.sin(p.driftOffset) * 0.001;

        if (p.y > 1.1) {
          p.y = -0.15;
          p.x = random.nextDouble();
        }
      }
    });
  }

  Color _getRandomSummerColor(math.Random random) {
    final list = [
      SummerTheme.primary,
      SummerTheme.secondary,
      SummerTheme.tertiary,
      SummerTheme.warningOrange,
      const Color(0xFFFFD369),
      const Color(0xFFFF8264),
    ];
    return list[random.nextInt(list.length)];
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
        return CustomPaint(
          painter: _ConfettiPainter(_particles, _controller.value),
        );
      },
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double animationValue;

  _ConfettiPainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      final px = p.x * size.width;
      final py = p.y * size.height;
      
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(p.rotation);

      if (p.type == 0) {
        // Círculo
        final paint = Paint()..color = p.color;
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else if (p.type == 1) {
        // Rodaja de sandía (semicírculo plano)
        final radius = p.size / 2;
        
        // 1. Corteza verde (semicírculo exterior)
        final paintGreen = Paint()
          ..color = SummerTheme.secondary
          ..style = PaintingStyle.fill;
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius),
          0,
          math.pi,
          true,
          paintGreen,
        );

        // 2. Capa intermedia blanca
        final paintWhite = Paint()
          ..color = const Color(0xFFFFFFE0)
          ..style = PaintingStyle.fill;
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.82),
          0,
          math.pi,
          true,
          paintWhite,
        );

        // 3. Pulpa roja
        final paintRed = Paint()
          ..color = SummerTheme.primary
          ..style = PaintingStyle.fill;
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: radius * 0.65),
          0,
          math.pi,
          true,
          paintRed,
        );

        // 4. Pepitas de sandía (diminutas)
        final paintSeed = Paint()
          ..color = SummerTheme.textDark
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(radius * 0.3 * math.cos(math.pi * 0.25), radius * 0.3 * math.sin(math.pi * 0.25)), 1.2, paintSeed);
        canvas.drawCircle(Offset(radius * 0.3 * math.cos(math.pi * 0.75), radius * 0.3 * math.sin(math.pi * 0.75)), 1.2, paintSeed);
      } else {
        // Porción de sandía (triángulo)
        final radius = p.size / 2;
        final path = Path();
        path.moveTo(0, radius);
        path.lineTo(-radius * 0.8, -radius * 0.5);
        path.lineTo(radius * 0.8, -radius * 0.5);
        path.close();

        // 1. Pulpa roja
        final paintRed = Paint()
          ..color = SummerTheme.primary
          ..style = PaintingStyle.fill;
        canvas.drawPath(path, paintRed);

        // 2. Corteza verde en la base (línea superior)
        final paintGreen = Paint()
          ..color = SummerTheme.secondary
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(-radius * 0.8, -radius * 0.5),
          Offset(radius * 0.8, -radius * 0.5),
          paintGreen,
        );

        // 3. Pepitas
        final paintSeed = Paint()
          ..color = SummerTheme.textDark
          ..style = PaintingStyle.fill;
        canvas.drawCircle(Offset(0, radius * 0.15), 1.2, paintSeed);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}

