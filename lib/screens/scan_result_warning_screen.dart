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


class ScanResultWarningScreen extends StatefulWidget {
  final ScanResult result;

  const ScanResultWarningScreen({super.key, required this.result});

  @override
  State<ScanResultWarningScreen> createState() => _ScanResultWarningScreenState();
}

class _ScanResultWarningScreenState extends State<ScanResultWarningScreen> with TickerProviderStateMixin {
  List<FoodCardData> _alternatives = [];
  bool _loadingAlternatives = false;
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _alternatives = List.from(widget.result.foodCards);

    // Animación de temblor (shake) física al cargarse la pantalla
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -15.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -15.0, end: 12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -9.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -9.0, end: 6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -3.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -3.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.easeInOut,
    ));

    // Animación de pulso continuo en la sombra rígida roja del badge
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (!isTest) {
      _pulseController.repeat(reverse: true);
    }

    _pulseAnimation = Tween<double>(
      begin: 4.0,
      end: 12.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _shakeController.forward();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _pulseController.dispose();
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

  String _getWarningExplanation(UserProfileProvider profile, ScanResult result) {
    final goal = _getGoalDescription(profile.currentGoal).toLowerCase();
    return 'Tu metabolismo basal es de ${profile.bmr.toStringAsFixed(0)} kcal/día. Con un peso de ${profile.weight.toStringAsFixed(1)} kg y una edad de ${profile.age} años, este producto de ${result.data.calories} kcal no se alinea con tus requerimientos para la meta de $goal.';
  }

  @override
  Widget build(BuildContext context) {
    // Combinar nutrientes e ingredientes malos para la lista de alertas
    final hasAlerts = widget.result.badNutrients.isNotEmpty || widget.result.badIngredients.isNotEmpty;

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
          'Alerta Nutricional',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.errorRed,
                fontWeight: FontWeight.w900,
              ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined, color: SummerTheme.errorRed, size: 28),
            onPressed: () => _saveToShoppingList(context),
            tooltip: 'Añadir a la lista',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Badge Alerta Estilo Duolingo 3D con Shake y Sombra Pulsante Roja
                    Center(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_shakeAnimation, _pulseAnimation]),
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(_shakeAnimation.value, 0),
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                color: SummerTheme.warningOrange,
                                shape: BoxShape.circle,
                                border: Border.all(color: SummerTheme.warningOrangeShadow, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: SummerTheme.errorRedShadow,
                                    offset: Offset(0, _pulseAnimation.value),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.white, size: 52),
                                  SizedBox(height: 4),
                                  Text(
                                    'ATENCIÓN',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 14,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
                    const SizedBox(height: 32),

                    if (widget.result.dynamicSections.contains('advertencias_ingredientes')) ...[
                      if (hasAlerts) ...[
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
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            // Nutrientes malos
                            ...widget.result.badNutrients.map((nut) => _buildWarningPill(
                                  context,
                                  nut,
                                  _getNutrientIcon(nut),
                                )),
                            // Ingredientes malos
                            ...widget.result.badIngredients.map((ing) => _buildWarningPill(
                                  context,
                                  ing,
                                  Icons.block_flipped,
                                )),
                          ],
                        ),
                      ] else ...[
                        // Fallback por si no viene ninguno estructurado
                        DuoCard(
                          backgroundColor: SummerTheme.errorRed.withValues(alpha: 0.05),
                          shadowColor: SummerTheme.errorRedShadow.withValues(alpha: 0.1),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, color: SummerTheme.errorRed, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Este producto no cumple tus requisitos nutricionales estrictos.',
                                  style: TextStyle(
                                    color: SummerTheme.errorRedShadow,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],

                    if (widget.result.dynamicSections.contains('explicacion_biometricos')) ...[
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
                      Builder(
                        builder: (context) {
                          final profile = Provider.of<UserProfileProvider>(context, listen: false);
                          return DuoCard(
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
                                  _getWarningExplanation(profile, widget.result),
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
                          );
                        }
                      ),
                      const SizedBox(height: 24),
                    ],

                    if (widget.result.dynamicSections.contains('alternativas_saludables')) ...[
                      const SizedBox(height: 8),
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
                          'ALTERNATIVAS RECOMENDADAS',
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
            
            // Botones de acción
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DuoButton(
                    text: 'VOLVER A ESCANEAR',
                    color: SummerTheme.primaryGreen,
                    shadowColor: SummerTheme.primaryGreenShadow,
                    onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNutrientIcon(String nutrientName) {
    final nameLower = nutrientName.toLowerCase();
    if (nameLower.contains('caloría') || nameLower.contains('kcal')) {
      return Icons.local_fire_department;
    } else if (nameLower.contains('azúcar') || nameLower.contains('sugar')) {
      return Icons.cake;
    } else if (nameLower.contains('grasa sat')) {
      return Icons.warning_amber_rounded;
    } else if (nameLower.contains('grasa') || nameLower.contains('fat')) {
      return Icons.water_drop;
    } else if (nameLower.contains('sal') || nameLower.contains('sodio')) {
      return Icons.opacity;
    } else if (nameLower.contains('polialcohol') || nameLower.contains('edulcorante')) {
      return Icons.cookie_outlined;
    }
    return Icons.error_outline;
  }

  Widget _buildWarningPill(BuildContext context, String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SummerTheme.errorRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SummerTheme.errorRed.withValues(alpha: 0.3), width: 2),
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
          Icon(icon, size: 20, color: SummerTheme.errorRed),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: SummerTheme.errorRedShadow,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
