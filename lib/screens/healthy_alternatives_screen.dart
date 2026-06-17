import 'package:flutter/material.dart';
import '../theme/summer_theme.dart';

import '../services/ai_scanner_service.dart';

class HealthyAlternativesScreen extends StatelessWidget {
  final ScanResult originalResult;

  const HealthyAlternativesScreen({Key? key, required this.originalResult}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black54),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Kloless',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.pinkWatermelon,
              ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alternativas Saludables',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Encontramos opciones más frescas para ti.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                    ),
              ),
              const SizedBox(height: 24),

              // Original Scanned Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.sports_bar, color: Colors.red, size: 40),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning_amber, size: 14, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                'ORIGINAL ESCANEADO',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: Colors.red,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            originalResult.originalName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.black87,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildMiniPill(context, '${originalResult.data.sugar}g Azúcar', Icons.cookie, Colors.red.withOpacity(0.1), Colors.black87),
                              const SizedBox(width: 8),
                              _buildMiniPill(context, '${originalResult.data.calories} kcal', Icons.local_fire_department, Colors.grey.shade200, Colors.black54),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              Text(
                'Mejores Opciones',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.black87,
                    ),
              ),
              const SizedBox(height: 16),
              
              // Option 1
              _buildAlternativeCard(
                context,
                title: 'Agua Infusionada con Cítricos',
                description: 'Refrescante, natural y perfecta para la hidratación sin calorías vacías.',
                tags: [
                  _buildMiniPill(context, '0% Azúcar', Icons.water_drop, SummerTheme.yellowSunshine, SummerTheme.orangeSunset),
                  const SizedBox(width: 8),
                  _buildMiniPill(context, 'Hidratante', Icons.bolt, SummerTheme.blueOcean, Colors.white),
                ],
                topPick: true,
                imageColor: Colors.yellow.shade100,
                icon: Icons.local_drink,
                iconColor: Colors.yellow.shade700,
                borderColor: SummerTheme.yellowSunshine,
              ),
              const SizedBox(height: 16),
              
              // Option 2
              _buildAlternativeCard(
                context,
                title: 'Té Helado de Melocotón',
                description: 'Preparado en casa con endulzante natural. Un toque dulce sin culpas.',
                tags: [
                  _buildMiniPill(context, 'Antioxidante', Icons.spa, SummerTheme.yellowSunshine.withOpacity(0.3), Colors.black87),
                  const SizedBox(width: 8),
                  _buildMiniPill(context, 'Baja en Calorías', Icons.local_fire_department, SummerTheme.yellowSunshine, SummerTheme.orangeSunset),
                ],
                imageColor: Colors.orange.shade100,
                icon: Icons.coffee_maker,
                iconColor: Colors.orange.shade700,
                borderColor: SummerTheme.yellowSunshine,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAlternativeCard(BuildContext context, {
    required String title,
    required String description,
    required List<Widget> tags,
    bool topPick = false,
    required Color imageColor,
    required IconData icon,
    required Color iconColor,
    required Color borderColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Placeholder
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: imageColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(icon, size: 80, color: iconColor),
                ),
                if (topPick)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: SummerTheme.orangeSunset,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.white, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Top Pick',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.black87,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                ),
                const SizedBox(height: 16),
                Row(children: tags),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniPill(BuildContext context, String text, IconData icon, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: textColor,
                ),
          ),
        ],
      ),
    );
  }
}
