import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> with SingleTickerProviderStateMixin {
  late AnimationController _sunController;

  @override
  void initState() {
    super.initState();
    _sunController = AnimationController(
      duration: const Duration(seconds: 24),
      vsync: this,
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (isTest) {
      _sunController.value = 0.0;
    } else {
      _sunController.repeat();
    }
  }

  @override
  void dispose() {
    _sunController.dispose();
    super.dispose();
  }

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
        headerText = 'Equilibrio Perfecto';
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Descubre',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.pinkWatermelon,
                fontWeight: FontWeight.w900,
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
            child: RotationTransition(
              turns: _sunController,
              child: SizedBox(
                width: 300,
                height: 300,
                child: CustomPaint(
                  painter: SunPainter(),
                ),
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
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Basado en tu objetivo actual de ${_goalDescription(provider.currentGoal)}.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 24),
                        
                        ...List.generate(recommendedFoods.length, (index) {
                          final food = recommendedFoods[index];
                          return DuoElasticStaggeredEntry(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _buildFoodCard(context, food),
                            ),
                          );
                        }),
                        const SizedBox(height: 100), // Espacio para la barra de navegación flotante
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  String _goalDescription(GoalType goal) {
    switch (goal) {
      case GoalType.loseFat: return 'bajar grasa';
      case GoalType.gainMuscle: return 'ganar músculo';
      case GoalType.volume: return 'volumen';
      case GoalType.definition: return 'definición';
      case GoalType.sportsPerformance: return 'rendimiento deportivo';
      case GoalType.generalHealth: return 'salud general';
      case GoalType.maintainBalance: return 'mantener equilibrio';
    }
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
              color: SummerTheme.yellowSunshine.withValues(alpha: 0.4),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  food.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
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
        color: SummerTheme.blueOcean.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: SummerTheme.textDark, width: 1.5),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Colors.black87,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class DuoElasticStaggeredEntry extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;

  const DuoElasticStaggeredEntry({
    super.key,
    required this.child,
    required this.index,
    this.delay = const Duration(milliseconds: 120),
  });

  @override
  State<DuoElasticStaggeredEntry> createState() => _DuoElasticStaggeredEntryState();
}

class _DuoElasticStaggeredEntryState extends State<DuoElasticStaggeredEntry> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.elasticOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 80.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.elasticOut),
      ),
    );

    Future.delayed(widget.delay * widget.index, () {
      if (mounted) {
        _controller.forward();
      }
    });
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
        final opacity = _controller.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, _slideAnimation.value),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: widget.child,
            ),
          ),
        );
      },
    );
  }
}
