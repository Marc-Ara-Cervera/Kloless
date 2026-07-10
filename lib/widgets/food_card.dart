import 'package:flutter/material.dart';
import '../services/ai_scanner_service.dart';
import '../theme/summer_theme.dart';
import 'duo_card.dart';

class FoodCard extends StatelessWidget {
  final FoodCardData food;

  const FoodCard({super.key, required this.food});

  @override
  Widget build(BuildContext context) {
    return DuoCard(
      backgroundColor: Colors.white,
      shadowColor: SummerTheme.cardShadowColor,
      padding: const EdgeInsets.all(16),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Área de Imagen de Open Food Facts
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: SummerTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SummerTheme.textDark, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: food.imageUrl.isNotEmpty
                      ? Image.network(
                          food.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: SummerTheme.secondary,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.fastfood_rounded,
                                color: SummerTheme.primary,
                                size: 30,
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(
                            Icons.fastfood_rounded,
                            color: SummerTheme.primary,
                            size: 30,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Nombre y Mensaje Destacado
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: SummerTheme.textDark,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                    ),
                    const SizedBox(height: 6),
                    
                    // Badge destacado
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: SummerTheme.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: SummerTheme.secondary.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        food.highlightText,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: SummerTheme.secondaryShadow,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Fila de Macros rápidos 3D
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMacroItem(
                context,
                'Kcal',
                food.calories.toInt().toString(),
                SummerTheme.primary,
                SummerTheme.primary.withValues(alpha: 0.08),
              ),
              _buildMacroItem(
                context,
                'Prot',
                '${food.protein.toStringAsFixed(1).replaceAll('.0', '')}g',
                SummerTheme.secondary,
                SummerTheme.secondary.withValues(alpha: 0.08),
              ),
              _buildMacroItem(
                context,
                'Gras',
                '${food.fat.toStringAsFixed(1).replaceAll('.0', '')}g',
                SummerTheme.warningOrange,
                SummerTheme.warningOrange.withValues(alpha: 0.08),
              ),
              _buildMacroItem(
                context,
                'Carb',
                '${food.carbs.toStringAsFixed(1).replaceAll('.0', '')}g',
                SummerTheme.tertiary,
                SummerTheme.tertiary.withValues(alpha: 0.08),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroItem(
    BuildContext context,
    String label,
    String value,
    Color accentColor,
    Color bgColor,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SummerTheme.textDark, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.35),
              offset: const Offset(0, 2),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: SummerTheme.textGrey.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
