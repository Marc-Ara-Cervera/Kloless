import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();
    final recommendedFoods = provider.recommendedFoods;

    String headerText = '';
    switch (provider.currentGoal) {
      case GoalType.loseFat:
      case GoalType.definition:
        headerText = 'Opciones Ligeras para ti';
        break;
      case GoalType.gainMuscle:
      case GoalType.volume:
        headerText = 'Proteína para tus músculos';
        break;
      case GoalType.maintainBalance:
      case GoalType.sportsPerformance:
      case GoalType.generalHealth:
      default:
        headerText = 'Equilibrio Perfecto';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Descubre',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.pinkWatermelon,
              ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: SizedBox(
              width: 300,
              height: 300,
              child: CustomPaint(
                painter: SunPainter(),
              ),
            ),
          ),
          provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: SummerTheme.primaryGreen,
                  ),
                )
              : SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headerText,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.black87,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Basado en tu objetivo actual de ${provider.currentGoal == GoalType.loseFat ? 'bajar grasa' : provider.currentGoal == GoalType.gainMuscle ? 'ganar músculo' : 'mantener equilibrio'}.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.black54,
                              ),
                        ),
                        const SizedBox(height: 24),
                        
                        ...recommendedFoods.map((food) => Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _buildFoodCard(context, food),
                            )),
                        const SizedBox(height: 100), // Espacio para la barra de navegación flotante
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildFoodCard(BuildContext context, RecommendedFood food) {
    return DuoCard(
      padding: EdgeInsets.zero,
      shadowColor: SummerTheme.cardShadowColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mock Image Area
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SummerTheme.yellowSunshine.withOpacity(0.4),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Center(
              child: Icon(food.icon, size: 80, color: SummerTheme.orangeSunset),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.black87,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  food.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: food.tags.map((tag) => _buildTag(context, tag)).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: SummerTheme.blueOcean.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.black54,
            ),
      ),
    );
  }
}
