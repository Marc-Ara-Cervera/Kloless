import 'package:flutter/material.dart';
import '../services/ai_scanner_service.dart';
import '../services/llm_ai_service.dart';
import '../theme/summer_theme.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_button.dart';
import '../widgets/duo_page_route.dart';
import 'scan_result_approved_screen.dart';
import 'scan_result_warning_screen.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';

class ScanIngredientsReviewScreen extends StatefulWidget {
  final NutritionalData data;

  const ScanIngredientsReviewScreen({Key? key, required this.data}) : super(key: key);

  @override
  State<ScanIngredientsReviewScreen> createState() => _ScanIngredientsReviewScreenState();
}

class _ScanIngredientsReviewScreenState extends State<ScanIngredientsReviewScreen> {
  late TextEditingController _ingredientsCtrl;

  @override
  void initState() {
    super.initState();
    _ingredientsCtrl = TextEditingController(text: widget.data.ingredients);
  }

  @override
  void dispose() {
    _ingredientsCtrl.dispose();
    super.dispose();
  }

  void _analyzeFinal() async {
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
                  color: SummerTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    final updatedData = NutritionalData(
      calories: widget.data.calories,
      fat: widget.data.fat,
      saturatedFat: widget.data.saturatedFat,
      carbs: widget.data.carbs,
      sugar: widget.data.sugar,
      fiber: widget.data.fiber,
      protein: widget.data.protein,
      salt: widget.data.salt,
      polyalcohols: widget.data.polyalcohols,
      rawText: widget.data.rawText,
      ingredients: _ingredientsCtrl.text,
    );

    final userProfile = Provider.of<UserProfileProvider>(context, listen: false);
    
    final llmScanner = LLMAiService();
    final result = await llmScanner.evaluateWithAI(updatedData, userProfile);

    if (mounted) {
      Navigator.pop(context); // Cerrar diálogo de carga
      Navigator.of(context).pushAndRemoveUntil(
        DuoPageRoute(
          child: result.isApproved 
              ? ScanResultApprovedScreen(result: result)
              : ScanResultWarningScreen(result: result),
        ),
        (route) => route.isFirst,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisar Ingredientes'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DuoCard(
                backgroundColor: SummerTheme.secondaryBlue.withOpacity(0.1),
                shadowColor: SummerTheme.secondaryBlue.withOpacity(0.2),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.info_rounded, color: SummerTheme.secondaryBlue, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Revisa el texto extraído por la cámara. Puedes editarlo si falta algún ingrediente o hay palabras incorrectas.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: SummerTheme.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ingredientes detectados',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SummerTheme.textDark,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: SummerTheme.cardShadowColor, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: SummerTheme.cardShadowColor,
                      offset: Offset(0, 4),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: TextFormField(
                  controller: _ingredientsCtrl,
                  maxLines: 8,
                  style: const TextStyle(
                    fontSize: 16,
                    color: SummerTheme.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.all(24),
                    border: InputBorder.none,
                    hintText: 'ej. harina de trigo, azúcar, sal...',
                    hintStyle: TextStyle(color: SummerTheme.textGrey),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              DuoButton(
                text: 'ANALIZAR RESULTADO',
                color: SummerTheme.primaryGreen,
                shadowColor: SummerTheme.primaryGreenShadow,
                onPressed: _analyzeFinal,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
