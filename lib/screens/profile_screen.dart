import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wheel_chooser/wheel_chooser.dart';
import '../theme/summer_theme.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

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
              ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ClipPath(
            clipper: WaveClipper(),
            child: Container(
              color: SummerTheme.yellowSunshine.withOpacity(0.3),
              height: 250,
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
                        _buildSectionTitle(context, 'Mi Meta Principal', 'Kloless te recomendará alimentos basados en esto.'),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Ganar Músculo', description: 'Desarrollo muscular.', icon: Icons.fitness_center, goal: GoalType.gainMuscle, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.gainMuscle)),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Bajar de Grasa', description: 'Opciones saciantes.', icon: Icons.monitor_weight_outlined, goal: GoalType.loseFat, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.loseFat)),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Mantener Equilibrio', description: 'Salud óptima a largo plazo.', icon: Icons.balance, goal: GoalType.maintainBalance, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.maintainBalance)),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Volumen', description: 'Superávit calórico.', icon: Icons.sports_martial_arts, goal: GoalType.volume, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.volume)),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Definición', description: 'Pérdida de grasa agresiva.', icon: Icons.accessibility_new, goal: GoalType.definition, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.definition)),
                        const SizedBox(height: 16),
                        _buildGoalCard(context, title: 'Rendimiento Deportivo', description: 'Energía y recuperación.', icon: Icons.directions_run, goal: GoalType.sportsPerformance, currentGoal: provider.currentGoal, onTap: () => provider.setGoal(GoalType.sportsPerformance)),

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

  Widget _buildSectionTitle(BuildContext context, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildBiometricsSection(BuildContext context, UserProfileProvider provider) {
    return DuoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Edad: ${provider.age} años', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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

          Text('Peso: ${provider.weight.toStringAsFixed(1)} kg', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Slider(
            value: provider.weight,
            min: 30.0,
            max: 150.0,
            activeColor: SummerTheme.primaryGreen,
            onChanged: (val) => provider.updateBiometrics(weight: val),
          ),
          const SizedBox(height: 16),

          Text('Altura: ${provider.height.toStringAsFixed(0)} cm', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          Slider(
            value: provider.height,
            min: 100.0,
            max: 220.0,
            activeColor: SummerTheme.pinkWatermelon,
            onChanged: (val) => provider.updateBiometrics(height: val),
          ),
          const SizedBox(height: 16),

          const Text('Género', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: provider.gender,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (val) => provider.updateBiometrics(gender: val),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: SummerTheme.yellowSunshine.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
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
          const Text('Supermercado Habitual', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: provider.preferredSupermarket,
                icon: const Icon(Icons.shopping_cart, color: SummerTheme.pinkWatermelon),
                items: _supermarkets.map((String value) {
                  return DropdownMenuItem<String>(value: value, child: Text(value, style: const TextStyle(fontSize: 16)));
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) provider.setSupermarket(newValue);
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Alergias e Intolerancias', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: _availableAllergies.map((allergy) {
              final isSelected = provider.allergies.contains(allergy);
              return FilterChip(
                label: Text(allergy),
                selected: isSelected,
                selectedColor: SummerTheme.yellowSunshine.withOpacity(0.5),
                checkmarkColor: Colors.black87,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black87 : Colors.black54,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
          const Text('Longitud de respuesta', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('¿Cuánto detalle quieres en cada análisis?', style: TextStyle(fontSize: 12, color: Colors.black45)),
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
          const Text('Tono de comunicación', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('¿Cómo prefieres que te hable?', style: TextStyle(fontSize: 12, color: Colors.black45)),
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
          const Text('Estilo de consejo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('¿Con analogías o directo al dato?', style: TextStyle(fontSize: 12, color: Colors.black45)),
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
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? activeColor.withValues(alpha: 0.85) : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sublabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 9, color: Colors.black38),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGoalCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required GoalType goal,
    required GoalType currentGoal,
    required VoidCallback onTap,
  }) {
    final isSelected = goal == currentGoal;

    return GestureDetector(
      onTap: onTap,
      child: DuoCard(
        backgroundColor: isSelected ? SummerTheme.yellowSunshine.withOpacity(0.1) : Colors.white,
        shadowColor: isSelected ? SummerTheme.yellowSunshine : SummerTheme.cardShadowColor,
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? SummerTheme.yellowSunshine : Colors.black87,
                shape: BoxShape.circle,
              ),
              transform: Matrix4.identity()..scale(isSelected ? 1.1 : 1.0),
              transformAlignment: Alignment.center,
              child: Icon(icon, color: isSelected ? Colors.black87 : Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54)),
                ],
              ),
            ),
            if (isSelected) 
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: const Icon(Icons.check_circle, color: SummerTheme.yellowSunshine, size: 28),
              ),
          ],
        ),
      ),
    );
  }
}
