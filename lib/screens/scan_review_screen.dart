import 'package:flutter/material.dart';
import '../services/ai_scanner_service.dart';
import '../services/llm_ai_service.dart';
import '../theme/summer_theme.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_page_route.dart';
import 'scan_ingredients_screen.dart';
import 'scan_result_approved_screen.dart';
import 'scan_result_warning_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';

class ScanReviewScreen extends StatefulWidget {
  final NutritionalData data;

  const ScanReviewScreen({Key? key, required this.data}) : super(key: key);

  @override
  State<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends State<ScanReviewScreen> {
  late TextEditingController _caloriesCtrl;
  late TextEditingController _fatCtrl;
  late TextEditingController _saturatedFatCtrl;
  late TextEditingController _carbsCtrl;
  late TextEditingController _sugarCtrl;
  late TextEditingController _fiberCtrl;
  late TextEditingController _proteinCtrl;
  late TextEditingController _saltCtrl;
  late TextEditingController _polyalcoholsCtrl;

  @override
  void initState() {
    super.initState();
    _caloriesCtrl = TextEditingController(text: widget.data.calories.toString());
    _fatCtrl = TextEditingController(text: _format(widget.data.fat));
    _saturatedFatCtrl = TextEditingController(text: _format(widget.data.saturatedFat));
    _carbsCtrl = TextEditingController(text: _format(widget.data.carbs));
    _sugarCtrl = TextEditingController(text: _format(widget.data.sugar));
    _fiberCtrl = TextEditingController(text: _format(widget.data.fiber));
    _proteinCtrl = TextEditingController(text: _format(widget.data.protein));
    _saltCtrl = TextEditingController(text: _format(widget.data.salt));
    _polyalcoholsCtrl = TextEditingController(text: _format(widget.data.polyalcohols));
  }

  String _format(double value) {
    return value.toStringAsFixed(1).replaceAll('.0', '');
  }

  @override
  void dispose() {
    _caloriesCtrl.dispose();
    _fatCtrl.dispose();
    _saturatedFatCtrl.dispose();
    _carbsCtrl.dispose();
    _sugarCtrl.dispose();
    _fiberCtrl.dispose();
    _proteinCtrl.dispose();
    _saltCtrl.dispose();
    _polyalcoholsCtrl.dispose();
    super.dispose();
  }

  void _analyze() {
    final updatedData = NutritionalData(
      calories: int.tryParse(_caloriesCtrl.text) ?? widget.data.calories,
      fat: double.tryParse(_fatCtrl.text.replaceAll(',', '.')) ?? widget.data.fat,
      saturatedFat: double.tryParse(_saturatedFatCtrl.text.replaceAll(',', '.')) ?? widget.data.saturatedFat,
      carbs: double.tryParse(_carbsCtrl.text.replaceAll(',', '.')) ?? widget.data.carbs,
      sugar: double.tryParse(_sugarCtrl.text.replaceAll(',', '.')) ?? widget.data.sugar,
      fiber: double.tryParse(_fiberCtrl.text.replaceAll(',', '.')) ?? widget.data.fiber,
      protein: double.tryParse(_proteinCtrl.text.replaceAll(',', '.')) ?? widget.data.protein,
      salt: double.tryParse(_saltCtrl.text.replaceAll(',', '.')) ?? widget.data.salt,
      polyalcohols: double.tryParse(_polyalcoholsCtrl.text.replaceAll(',', '.')) ?? widget.data.polyalcohols,
      rawText: widget.data.rawText,
      ingredients: widget.data.ingredients,
    );

    Navigator.push(
      context,
      DuoPageRoute(
        child: ScanIngredientsScreen(data: updatedData),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9999),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9999),
            borderSide: const BorderSide(color: SummerTheme.tertiary, width: 2),
          ),
          filled: true,
          fillColor: SummerTheme.backgroundGrey,
        ),
        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Revisar Datos',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: SummerTheme.pinkWatermelon),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: SummerTheme.yellowSunshine.withOpacity(0.3),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: SummerTheme.greenPalm),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Confirma que los valores (por 100g) son correctos. Si el OCR falló en una coma (ej. 67 en vez de 6.7), corrígelo aquí.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildField('Calorías (kcal)', _caloriesCtrl),
            Row(
              children: [
                Expanded(child: _buildField('Grasas (g)', _fatCtrl)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('Saturadas (g)', _saturatedFatCtrl)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildField('Hidratos (g)', _carbsCtrl)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('Azúcares (g)', _sugarCtrl)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildField('Proteínas (g)', _proteinCtrl)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('Sal (g)', _saltCtrl)),
              ],
            ),
            Row(
              children: [
                Expanded(child: _buildField('Fibra (g)', _fiberCtrl)),
                const SizedBox(width: 16),
                Expanded(child: _buildField('Polialcoholes (g)', _polyalcoholsCtrl)),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _analyze,
              style: ElevatedButton.styleFrom(
                backgroundColor: SummerTheme.pinkWatermelon,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: const Text('SIGUIENTE: INGREDIENTES', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                 // Mostrar carga
                 showDialog(
                   context: context,
                   barrierDismissible: false,
                   builder: (context) => Dialog(
                     backgroundColor: Colors.transparent,
                     elevation: 0,
                     child: DuoCard(
                       backgroundColor: Colors.white,
                       shadowColor: SummerTheme.cardShadowColor,
                       child: Column(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           const SizedBox(
                             width: 60,
                             height: 60,
                             child: CircularProgressIndicator(
                               color: SummerTheme.secondaryBlue,
                               strokeWidth: 8,
                             ),
                           ),
                           const SizedBox(height: 24),
                           Text(
                             'La IA está analizando tu alimento...',
                             style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                   fontWeight: FontWeight.bold,
                                 ),
                             textAlign: TextAlign.center,
                           ),
                         ],
                       ),
                     ),
                   ),
                 );

                 // Opción para saltarse los ingredientes e ir directo a los resultados
                 final updatedData = NutritionalData(
                  calories: int.tryParse(_caloriesCtrl.text) ?? widget.data.calories,
                  fat: double.tryParse(_fatCtrl.text.replaceAll(',', '.')) ?? widget.data.fat,
                  saturatedFat: double.tryParse(_saturatedFatCtrl.text.replaceAll(',', '.')) ?? widget.data.saturatedFat,
                  carbs: double.tryParse(_carbsCtrl.text.replaceAll(',', '.')) ?? widget.data.carbs,
                  sugar: double.tryParse(_sugarCtrl.text.replaceAll(',', '.')) ?? widget.data.sugar,
                  fiber: double.tryParse(_fiberCtrl.text.replaceAll(',', '.')) ?? widget.data.fiber,
                  protein: double.tryParse(_proteinCtrl.text.replaceAll(',', '.')) ?? widget.data.protein,
                  salt: double.tryParse(_saltCtrl.text.replaceAll(',', '.')) ?? widget.data.salt,
                  polyalcohols: double.tryParse(_polyalcoholsCtrl.text.replaceAll(',', '.')) ?? widget.data.polyalcohols,
                  rawText: widget.data.rawText,
                  ingredients: '',
                );
                
                final userProfile = Provider.of<UserProfileProvider>(context, listen: false);
                final llmScanner = LLMAiService();
                final result = await llmScanner.evaluateWithAI(updatedData, userProfile);

                if (mounted) {
                  Navigator.pop(context); // Quitar carga
                  Navigator.pushReplacement(
                    context,
                    DuoPageRoute(
                      child: result.isApproved 
                          ? ScanResultApprovedScreen(result: result)
                          : ScanResultWarningScreen(result: result),
                    ),
                  );
                }
              },
              child: const Text('Omitir ingredientes', style: TextStyle(color: SummerTheme.pinkWatermelon)),
            )
          ],
        ),
      ),
    );
  }
}
