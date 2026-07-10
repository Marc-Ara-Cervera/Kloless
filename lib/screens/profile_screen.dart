import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wheel_chooser/wheel_chooser.dart';
import '../theme/summer_theme.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_text_field.dart';
import '../widgets/duo_animated_waves.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const List<String> _supermarkets = ['Mercadona', 'Carrefour', 'Lidl', 'Aldi', 'Consum', 'Ninguno'];
  static const List<String> _availableAllergies = ['Lactosa', 'Gluten', 'Frutos Secos', 'Marisco', 'Huevo'];
  static const List<String> _genders = ['Masculino', 'Femenino'];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProfileProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tu Zona',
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
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DuoAnimatedWaves(
              height: 150,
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
                        _buildSectionTitle(context, 'Mis Datos Biométricos', 'Para calcular tu metabolismo basal (BMR).'),
                        const SizedBox(height: 16),
                        _buildBiometricsSection(context, provider),
                        
                        const SizedBox(height: 40),
                        _buildSectionTitle(context, 'API Key de DeepSeek', 'Tu propia clave para análisis con IA. Sin ella, usamos evaluación local básica.'),
                        const SizedBox(height: 16),
                        _buildApiKeySection(context, provider),

                        const SizedBox(height: 40),
                        _buildSectionTitle(context, 'Mi Meta Principal', 'Kloless te recomendará alimentos basados en esto.'),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Ganar Músculo', description: 'Desarrollo muscular.', icon: Icons.fitness_center, isSelected: provider.currentGoal == GoalType.gainMuscle, onTap: () => provider.setGoal(GoalType.gainMuscle)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Bajar de Grasa', description: 'Opciones saciantes.', icon: Icons.monitor_weight_outlined, isSelected: provider.currentGoal == GoalType.loseFat, onTap: () => provider.setGoal(GoalType.loseFat)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Mantener Equilibrio', description: 'Salud óptima a largo plazo.', icon: Icons.balance, isSelected: provider.currentGoal == GoalType.maintainBalance, onTap: () => provider.setGoal(GoalType.maintainBalance)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Volumen', description: 'Superávit calórico.', icon: Icons.sports_martial_arts, isSelected: provider.currentGoal == GoalType.volume, onTap: () => provider.setGoal(GoalType.volume)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Definición', description: 'Pérdida de grasa agresiva.', icon: Icons.accessibility_new, isSelected: provider.currentGoal == GoalType.definition, onTap: () => provider.setGoal(GoalType.definition)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Rendimiento Deportivo', description: 'Energía y recuperación.', icon: Icons.directions_run, isSelected: provider.currentGoal == GoalType.sportsPerformance, onTap: () => provider.setGoal(GoalType.sportsPerformance)),
                        const SizedBox(height: 16),
                        DuoGoalCard(title: 'Salud General', description: 'Comida real y bienestar.', icon: Icons.favorite, isSelected: provider.currentGoal == GoalType.generalHealth, onTap: () => provider.setGoal(GoalType.generalHealth)),

                        const SizedBox(height: 40),
                        _buildSectionTitle(context, 'Mis Preferencias', 'Supermercado y alergias.'),
                        const SizedBox(height: 16),
                        _buildPreferencesSection(context, provider),

                        const SizedBox(height: 40),
                        _buildSectionTitle(context, 'Personalidad del Nutricionista IA', 'Así quieres que te hable tu asistente.'),
                        const SizedBox(height: 16),
                        _buildPersonalitySection(context, provider),

                        const SizedBox(height: 100), // Espacio para la barra flotante
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildApiKeySection(BuildContext context, UserProfileProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DuoTextField(
          labelText: 'API Key de DeepSeek',
          hintText: provider.apiKey.isNotEmpty ? '••••••••••••••••' : 'sk-...',
          obscureText: true,
          obscuringCharacter: '•',
          suffixIcon: provider.apiKey.isNotEmpty
              ? const Icon(Icons.check_circle, color: SummerTheme.primaryGreen)
              : null,
          onSubmitted: (val) => provider.setApiKey(val.trim()),
        ),
        const SizedBox(height: 8),
        Text(
          provider.apiKey.isNotEmpty
              ? '✓ API Key configurada'
              : 'Obtén tu API Key en platform.deepseek.com (gratuita). Sin ella, la evaluación será básica.',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: provider.apiKey.isNotEmpty ? SummerTheme.primaryGreen : Colors.black45,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.black87, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildBiometricsSection(BuildContext context, UserProfileProvider provider) {
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edad: ${provider.age} años', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          SizedBox(
            height: 60,
            child: WheelChooser.integer(
              onValueChanged: (val) => provider.updateBiometrics(age: val),
              maxValue: 100,
              minValue: 12,
              initValue: provider.age,
              horizontal: true,
              unSelectTextStyle: const TextStyle(color: Colors.grey),
              selectTextStyle: const TextStyle(color: SummerTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          const SizedBox(height: 16),

          const Text('Peso', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          DuoBubbleSlider(
            value: provider.weight,
            min: 30.0,
            max: 150.0,
            labelSuffix: 'kg',
            activeColor: SummerTheme.primaryGreen,
            shadowColor: SummerTheme.primaryGreenShadow,
            onChanged: (val) => provider.updateBiometrics(weight: val),
          ),
          const SizedBox(height: 16),

          const Text('Altura', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          DuoBubbleSlider(
            value: provider.height,
            min: 100.0,
            max: 220.0,
            labelSuffix: 'cm',
            activeColor: SummerTheme.pinkWatermelon,
            shadowColor: SummerTheme.primaryShadow,
            onChanged: (val) => provider.updateBiometrics(height: val),
          ),
          const SizedBox(height: 16),

          const Text('Género', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: provider.gender,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: SummerTheme.textDark, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g, style: const TextStyle(fontWeight: FontWeight.bold)))).toList(),
            onChanged: (val) => provider.updateBiometrics(gender: val),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SummerTheme.yellowSunshine.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SummerTheme.textDark, width: 2),
            ),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Metabolismo Basal (BMR):\n${provider.bmr.toStringAsFixed(0)} kcal/día',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildPreferencesSection(BuildContext context, UserProfileProvider provider) {
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Supermercado Habitual', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: SummerTheme.textDark, width: 2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: provider.preferredSupermarket,
                icon: const Icon(Icons.shopping_cart, color: SummerTheme.pinkWatermelon),
                items: _supermarkets.map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)));
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) provider.setSupermarket(newValue);
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Alergias e Intolerancias', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: _availableAllergies.map((allergy) {
              final isSelected = provider.allergies.contains(allergy);
              return FilterChip(
                label: Text(allergy),
                selected: isSelected,
                selectedColor: SummerTheme.yellowSunshine.withValues(alpha: 0.5),
                checkmarkColor: Colors.black87,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: SummerTheme.textDark, width: 1.5),
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black87 : Colors.black54,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) => provider.toggleAllergy(allergy),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalitySection(BuildContext context, UserProfileProvider provider) {
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Longitud de respuesta ---
          const Text('Longitud de respuesta', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('¿Cuánto detalle quieres en cada análisis?', style: TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _buildSegmentedRow<ResponseLength>(
            options: const [
              (ResponseLength.concise,  '⚡ Conciso',    'Solo lo esencial'),
              (ResponseLength.balanced, '⚖️ Equilibrado', 'Recomendado'),
              (ResponseLength.detailed, '📖 Detallado',   'Con contexto'),
            ],
            selected: provider.responseLength,
            onSelect: provider.setResponseLength,
            activeColor: SummerTheme.primaryGreen,
          ),

          const SizedBox(height: 24),

          // --- Tono de comunicación ---
          const Text('Tono de comunicación', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('¿Cómo prefieres que te hable?', style: TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _buildSegmentedRow<CommunicationTone>(
            options: const [
              (CommunicationTone.informal, '😊 Informal', 'Como un amigo'),
              (CommunicationTone.formal,   '🩺 Formal',   'Estilo clínico'),
            ],
            selected: provider.communicationTone,
            onSelect: provider.setCommunicationTone,
            activeColor: SummerTheme.pinkWatermelon,
          ),

          const SizedBox(height: 24),

          // --- Estilo de entrega ---
          const Text('Estilo de consejo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('¿Con analogías o directo al dato?', style: TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _buildSegmentedRow<CommunicationStyle>(
            options: const [
              (CommunicationStyle.warm,   '🤗 Cercano', 'Con analogías'),
              (CommunicationStyle.direct, '🎯 Directo',  'Solo datos'),
            ],
            selected: provider.communicationStyle,
            onSelect: provider.setCommunicationStyle,
            activeColor: SummerTheme.yellowSunshine,
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedRow<T>({
    required List<(T, String, String)> options,
    required T selected,
    required void Function(T) onSelect,
    required Color activeColor,
  }) {
    return Row(
      children: options.map((opt) {
        final (value, label, sublabel) = opt;
        final isSelected = selected == value;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? activeColor.withValues(alpha: 0.12) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? activeColor : Colors.grey.shade200,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? activeColor.withValues(alpha: 0.85) : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 9, color: Colors.black38, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Bouncy / Elastic selection Goal Card
class DuoGoalCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const DuoGoalCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<DuoGoalCard> createState() => _DuoGoalCardState();
}

class _DuoGoalCardState extends State<DuoGoalCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 350),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    if (widget.isSelected) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant DuoGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = _scaleAnimation.value - (_isPressed ? 0.02 : 0.0);
          final dy = _isPressed ? 2.0 : 0.0;
          final currentBg = widget.isSelected 
              ? SummerTheme.yellowSunshine.withValues(alpha: 0.15) 
              : Colors.white;
          final currentBorder = widget.isSelected 
              ? SummerTheme.primary
              : SummerTheme.textDark;
          final currentShadow = widget.isSelected
              ? SummerTheme.orangeSunset
              : SummerTheme.cardShadowColor;
          
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: DuoCard(
                backgroundColor: currentBg,
                borderColor: currentBorder,
                shadowColor: currentShadow,
                shadowOffset: _isPressed ? 1.0 : 4.0,
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.elasticOut,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: widget.isSelected ? SummerTheme.yellowSunshine : Colors.black87,
                        shape: BoxShape.circle,
                        border: Border.all(color: SummerTheme.textDark, width: 2),
                      ),
                      child: Icon(
                        widget.icon,
                        color: widget.isSelected ? Colors.black87 : Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: SummerTheme.textDark,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.description,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: SummerTheme.textGrey,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: SummerTheme.primary,
                        size: 28,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Custom Slider with dynamic floating bubble indicator
class DuoBubbleSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final String labelSuffix;
  final Color activeColor;
  final Color shadowColor;
  final ValueChanged<double> onChanged;

  const DuoBubbleSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.labelSuffix,
    required this.activeColor,
    required this.shadowColor,
    required this.onChanged,
  });

  @override
  State<DuoBubbleSlider> createState() => _DuoBubbleSliderState();
}

class _DuoBubbleSliderState extends State<DuoBubbleSlider> with SingleTickerProviderStateMixin {
  bool _isDragging = false;
  late AnimationController _bubbleController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _translateAnimation;

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.15).animate(
      CurvedAnimation(parent: _bubbleController, curve: Curves.easeOutBack),
    );
    _translateAnimation = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _bubbleController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final percent = ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);
        const sliderPadding = 22.0;
        final trackWidth = constraints.maxWidth - (sliderPadding * 2);
        final bubbleLeft = sliderPadding + (percent * trackWidth) - 30.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 48,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: bubbleLeft,
                    bottom: 4,
                    child: AnimatedBuilder(
                      animation: _bubbleController,
                      builder: (context, child) {
                        final scale = _isDragging ? _scaleAnimation.value : 1.0;
                        final translateY = _isDragging ? _translateAnimation.value : 0.0;
                        
                        return Transform.translate(
                          offset: Offset(0, translateY),
                          child: Transform.scale(
                            scale: scale,
                            alignment: Alignment.bottomCenter,
                            child: child,
                          ),
                        );
                      },
                      child: CustomPaint(
                        painter: _BubblePointerPainter(
                          color: widget.activeColor,
                          borderColor: SummerTheme.textDark,
                          shadowColor: widget.shadowColor,
                        ),
                        child: Container(
                          width: 60,
                          height: 36,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            widget.value.toStringAsFixed(widget.labelSuffix == 'kg' ? 1 : 0),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 8.0,
                activeTrackColor: widget.activeColor,
                inactiveTrackColor: SummerTheme.backgroundGrey,
                thumbColor: widget.activeColor,
                overlayColor: widget.activeColor.withValues(alpha: 0.15),
                valueIndicatorColor: Colors.transparent,
                showValueIndicator: ShowValueIndicator.never,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 12.0,
                  elevation: 4.0,
                ),
                trackShape: const RoundedRectSliderTrackShape(),
              ),
              child: Slider(
                value: widget.value,
                min: widget.min,
                max: widget.max,
                onChangeStart: (_) {
                  setState(() => _isDragging = true);
                  _bubbleController.forward();
                },
                onChangeEnd: (_) {
                  setState(() => _isDragging = false);
                  _bubbleController.reverse();
                },
                onChanged: widget.onChanged,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  final Color color;
  final Color borderColor;
  final Color shadowColor;

  _BubblePointerPainter({
    required this.color,
    required this.borderColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height - 6),
      const Radius.circular(10),
    );

    final path = Path()..addRRect(rrect);

    final px = size.width / 2;
    final py = size.height - 6;
    path.moveTo(px - 6, py);
    path.lineTo(px, py + 6);
    path.lineTo(px + 6, py);
    path.close();

    // 3D hard shadow
    final shadowPath = path.shift(const Offset(0, 3));
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = shadowColor
        ..style = PaintingStyle.fill,
    );

    // Main Fill
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    // Main stroke border
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
