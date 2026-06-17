import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../services/ai_scanner_service.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_button.dart';
import '../widgets/food_card.dart';

class ScanResultApprovedScreen extends StatelessWidget {
  final ScanResult result;

  const ScanResultApprovedScreen({Key? key, required this.result}) : super(key: key);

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

  String _getApprovedExplanation(UserProfileProvider profile, ScanResult result) {
    final goal = _getGoalDescription(profile.currentGoal).toLowerCase();
    return 'Tu metabolismo basal es de ${profile.bmr.toStringAsFixed(0)} kcal/día, y este producto aprobado de ${result.data.calories} kcal encaja con tus metas de $goal.';
  }

  Widget _buildWarningPill(BuildContext context, String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: SummerTheme.warningOrange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SummerTheme.warningOrange.withOpacity(0.3), width: 2),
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
                    // Badge Aprobado Estilo Duolingo 3D
                    Center(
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
                            result.message,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: SummerTheme.textDark.withOpacity(0.8),
                                  fontWeight: FontWeight.w600,
                                  height: 1.5,
                                  fontSize: 15,
                                ),
                          ),
                        ],
                      ),
                    ),
                    
                    if (result.dynamicSections.contains('advertencias_ingredientes')) ...[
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
                            if (result.badNutrients.isNotEmpty || result.badIngredients.isNotEmpty) ...[
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  ...result.badNutrients.map((nut) => _buildWarningPill(context, nut, Icons.local_fire_department)),
                                  ...result.badIngredients.map((ing) => _buildWarningPill(context, ing, Icons.block_flipped)),
                                ],
                              ),
                            ] else if (result.ingredientWarnings.isNotEmpty) ...[
                              Column(
                                children: result.ingredientWarnings.map((warning) => Padding(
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
                                  color: SummerTheme.textDark.withOpacity(0.8),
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

                    if (result.dynamicSections.contains('explicacion_biometricos')) ...[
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
                              _getApprovedExplanation(profile, result),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: SummerTheme.textDark.withOpacity(0.8),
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

                    if (result.dynamicSections.contains('alternativas_saludables') && result.foodCards.isNotEmpty) ...[
                      const SizedBox(height: 24),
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
                      ...result.foodCards.map((card) => Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: FoodCard(food: card),
                          )),
                      const SizedBox(height: 16),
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
      ),
    );
  }
}

