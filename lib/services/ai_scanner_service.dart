import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import '../providers/user_profile_provider.dart';

class NutritionalData {
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double saturatedFat;
  final double sugar;
  final double fiber;
  final double salt;
  final double polyalcohols;
  final String rawText;
  final String ingredients;
  final String productName;
  final String? store;
  final String? imageUrl;
  final String? brand;
  final String? nutriscoreGrade;
  final String? ean;

  NutritionalData({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.saturatedFat,
    this.sugar = 0.0,
    required this.fiber,
    required this.salt,
    this.polyalcohols = 0.0,
    required this.rawText,
    this.ingredients = '',
    this.productName = 'Producto Analizado',
    this.store,
    this.imageUrl,
    this.brand,
    this.nutriscoreGrade,
    this.ean,
  });
}

class FoodCardData {
  final String ean;
  final String productName;
  final String imageUrl;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String highlightText;

  FoodCardData({
    required this.ean,
    required this.productName,
    required this.imageUrl,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.highlightText,
  });

  Map<String, dynamic> toJson() => {
    'ean': ean,
    'productName': productName,
    'imageUrl': imageUrl,
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'highlightText': highlightText,
  };

  factory FoodCardData.fromJson(Map<String, dynamic> json) => FoodCardData(
    ean: json['ean'] ?? '',
    productName: json['productName'] ?? '',
    imageUrl: json['imageUrl'] ?? '',
    calories: (json['calories'] ?? 0).toDouble(),
    protein: (json['protein'] ?? 0).toDouble(),
    carbs: (json['carbs'] ?? 0).toDouble(),
    fat: (json['fat'] ?? 0).toDouble(),
    highlightText: json['highlightText'] ?? '',
  );
}

class ScanResult {
  final bool isApproved;
  final String title;
  final String message;
  final NutritionalData data;
  final String originalName;
  final List<String> ingredientWarnings;
  final List<String> badNutrients;
  final List<String> badIngredients;
  final List<FoodCardData> foodCards;
  final String? estimatedCategory;
  final List<String> dynamicSections;
  final String? ean;

  ScanResult({
    required this.isApproved,
    required this.title,
    required this.message,
    required this.data,
    required this.originalName,
    this.ingredientWarnings = const [],
    this.badNutrients = const [],
    this.badIngredients = const [],
    this.foodCards = const [],
    this.estimatedCategory,
    this.dynamicSections = const [],
    this.ean,
  });
}

class AIScannerService {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  final _barcodeScanner = BarcodeScanner(formats: [BarcodeFormat.ean13, BarcodeFormat.ean8]);

  Future<String?> scanBarcodeFromImage(InputImage inputImage) async {
    try {
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);
      for (Barcode barcode in barcodes) {
        if (barcode.displayValue != null && barcode.displayValue!.isNotEmpty) {
          return barcode.displayValue;
        }
      }
      return null;
    } catch (e) {
      debugPrint('[AIScannerService] Error scanning barcode: $e');
      return null;
    }
  }

  Future<NutritionalData> extractDataFromImage(String imagePath) async {
    try {
      if (imagePath.isEmpty) {
        throw Exception('La ruta de la imagen está vacía.');
      }

      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      // MÉTÓDO AVANZADO: Reconstruir la tabla alineando coordenadas Y
      final String reconstructedText = _reconstructTextByBoundingBoxes(recognizedText);

      final String rawOriginal = recognizedText.text;
      
      debugPrint('\n\n======================================================');
      debugPrint('=== TEXTO CRUDO ORIGINAL DE ML KIT ===');
      debugPrint(rawOriginal);
      debugPrint('======================================================\n\n');

      final String cleanedText = _cleanAndNormalizeText(reconstructedText);
      final String isolatedTable = _isolateNutritionTable(cleanedText);
      
      debugPrint('\n=== TEXTO RECONSTRUIDO, PROCESADO Y AISLADO ===');
      debugPrint(isolatedTable);
      debugPrint('======================================================\n\n');
      
      // Parse values line by line using the reconstructed table
      int calories = _parseLineByLineInt(isolatedTable, ['kcal', 'energia', 'energía', 'calorias', 'calorías', 'kl']) ?? 0;
      double protein = _parseLineByLineDouble(isolatedTable, ['proteina', 'proteína', 'proteinas', 'proteínas']) ?? 0.0;
      double carbs = _parseLineByLineDouble(isolatedTable, ['hidrato', 'hidratos', 'carbohidrato', 'carbohidratos', 'carbo']) ?? 0.0;
      double fat = _parseLineByLineDouble(isolatedTable, ['grasa', 'grasas', 'lipidos', 'lípidos']) ?? 0.0;
      double saturatedFat = _parseLineByLineDouble(isolatedTable, ['saturadas', 'saturada', 'saturados']) ?? 0.0;
      double sugar = _parseLineByLineDouble(isolatedTable, ['azucar', 'azúcar', 'azucares', 'azúcares']) ?? 0.0;
      double fiber = _parseLineByLineDouble(isolatedTable, ['fibra']) ?? 0.0;
      double salt = _parseLineByLineDouble(isolatedTable, ['sal']) ?? 0.0;
      if (salt == 0.0) {
        double sodium = _parseLineByLineDouble(isolatedTable, ['sodio']) ?? 0.0;
        salt = sodium * 2.5; // Conversión: 1g sodio = 2.5g sal
      }
      double polyalcohols = _parseLineByLineDouble(isolatedTable, ['polialcohol', 'polialcoholes', 'polioles']) ?? 0.0;

      final String debugTextOutput = "=== TEXTO ALINEADO Y LIMPIO ===\n$isolatedTable";

      return NutritionalData(
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        saturatedFat: saturatedFat,
        sugar: sugar,
        fiber: fiber,
        salt: salt,
        polyalcohols: polyalcohols,
        rawText: debugTextOutput,
      );
    } catch (e) {
      debugPrint('[AIScannerService] Error en ML Kit: $e');
      rethrow;
    }
  }

  Future<String> extractIngredientsFromImage(String imagePath) async {
    try {
      if (imagePath.isEmpty) return '';

      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
      
      // Para ingredientes, a menudo es un párrafo continuo. Unimos los bloques.
      String text = recognizedText.text.toLowerCase();
      text = text.replaceAll('\n', ' ');
      
      // 1. Buscar inicio de ingredientes
      final startMatch = RegExp(r'ingredientes\s*:?\s*(.*)', caseSensitive: false).firstMatch(text);
      if (startMatch != null && startMatch.groupCount >= 1) {
        text = startMatch.group(1) ?? text;
      }

      // 2. Limpiar texto basura al final (fin de ingredientes)
      final stopKeywords = [
        'conservar', 'mantener en', 'lote', 'consumir', 'fecha', 'peso neto',
        'fabricado', 'producido', 'distribuido', 'importado', 'atención',
        'advertencia', 'puede contener', 'trazas', 'envasado', 'origen',
        'información nutricional', 'valor energético', 'energía'
      ];

      int bestEndIndex = text.length;
      for (String keyword in stopKeywords) {
        int idx = text.indexOf(keyword);
        if (idx != -1 && idx < bestEndIndex) {
          bestEndIndex = idx;
        }
      }
      
      if (bestEndIndex < text.length) {
        text = text.substring(0, bestEndIndex);
      }

      // 3. Limpiar caracteres sobrantes al final o inicio
      text = text.trim();
      if (text.endsWith('.') || text.endsWith(',') || text.endsWith(':') || text.endsWith('-')) {
        text = text.substring(0, text.length - 1).trim();
      }

      // 4. Asegurar que las comas tengan espacio y limpiar múltiples espacios
      text = text.replaceAll(RegExp(r'\s+'), ' ');
      text = text.replaceAll(RegExp(r'\s*,\s*'), ', ');

      return text;
    } catch (e) {
      debugPrint('[AIScannerService] Error extrayendo ingredientes: $e');
      return '';
    }
  }

  ScanResult evaluateData(NutritionalData data, GoalType userGoal, {String? category}) {
    if (data.calories == 0 && data.protein == 0.0 && data.carbs == 0.0 && data.fat == 0.0) {
      return ScanResult(
        isApproved: false,
        title: 'No detectado',
        message: 'No pudimos encontrar datos nutricionales claros. Asegúrate de enfocar bien la etiqueta o introduce los datos manualmente.',
        data: data,
        originalName: data.productName,
        estimatedCategory: category,
        dynamicSections: const ['advertencias_ingredientes', 'alternativas_saludables', 'explicacion_biometricos'],
        ean: data.ean,
      );
    }

    bool isApproved = false;
    String message = '';
    List<String> badNutrients = [];
    List<String> badIngredientsList = [];

    // [C-5] Switch exhaustivo que cubre los 7 GoalTypes con lógica diferenciada.
    // Antes era un if/else donde volume, definition, sportsPerformance y generalHealth
    // caían en el else genérico sin ningún criterio propio.
    switch (userGoal) {
      case GoalType.loseFat:
        // Obj: Déficit calórico máximo. Estricto en calorías, grasas y azúcar.
        isApproved = data.calories <= 250 && data.fat <= 10.0 && data.saturatedFat <= 3.0 && data.sugar <= 5.0;
        if (isApproved) {
          message = data.protein >= 8.0
              ? '¡Perfecto para definición! Además es alto en proteína, ideal para saciarte.'
              : '¡Perfecto para definición! Bajo en calorías, grasa y azúcar.';
        } else {
          if (data.calories > 250 && data.fat <= 5.0 && data.sugar <= 5.0) {
            message = 'Precaución por calorías. OJO: Si es pasta, arroz o legumbre cruda, ignora este aviso, al cocerlo bajará de calorías.';
          } else {
            message = 'Cuidado: Supera tus límites estrictos de grasas, grasas saturadas o azúcares para bajar grasa.';
          }
          if (data.calories > 250) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.fat > 10.0) badNutrients.add('Grasas (${data.fat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.saturatedFat > 3.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 5.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.definition:
        // Obj: Conservar músculo perdiendo grasa. Más protéico que loseFat, pero igual de estricto con azúcar.
        // Algo más permisivo en calorías (hasta 300 kcal) para soportar el entrenamiento.
        isApproved = data.calories <= 300 && data.protein >= 6.0 && data.saturatedFat <= 4.0 && data.sugar <= 5.0;
        if (isApproved) {
          message = data.protein >= 15.0
              ? '¡Excelente para definición! Alto en proteína, te ayudará a preservar el músculo en déficit.'
              : 'Aceptable para definición. Considera combinarlo con una fuente de proteína más alta.';
        } else {
          message = 'No ideal para definición: la proteína es baja o el azúcar/grasa saturada excede tu objetivo.';
          if (data.calories > 300) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.protein < 6.0) badNutrients.add('Proteína baja (${data.protein.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.saturatedFat > 4.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 5.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.gainMuscle:
        // Obj: Volúmen limpio. Superhávit calórico, priorizando proteína y calidad.
        isApproved = data.calories <= 450 && data.saturatedFat <= 5.0 && data.sugar <= 10.0 && data.salt <= 1.2;
        if (isApproved) {
          message = data.protein >= 10.0
              ? '¡Excelente para tus músculos! Buenos macros y alto en proteínas.'
              : 'Aprobado para volumen, pero podrías buscar opciones con más proteína.';
          if (data.fiber < 3.0) {
            message += ' Mejorable: te falta fibra (cuidado con el "volumen sucio" de harinas refinadas).';
          }
        } else {
          message = 'Precaución: Volumen sucio. Demasiada grasa saturada, azúcar o sal.';
          if (data.calories > 450) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.saturatedFat > 5.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 10.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.salt > 1.2) badNutrients.add('Sal (${data.salt.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.volume:
        // Obj: Idéntico a gainMuscle pero con mayor tolerancia calórica para el superávit.
        // Permitimos hasta 550 kcal/100g (ej: mantequilla de cacahuete, frutos secos).
        isApproved = data.calories <= 550 && data.saturatedFat <= 6.0 && data.sugar <= 12.0 && data.salt <= 1.5;
        if (isApproved) {
          message = data.protein >= 8.0
              ? '¡Buena opción para volumen! Combina bien con tu objetivo de ganancia muscular.'
              : 'Aceptable para volumen. Rica en energía, úsala con moderación.';
        } else {
          message = 'Demasiado procesado o con mala calidad nutricional incluso para volumen.';
          if (data.calories > 550) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.saturatedFat > 6.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 12.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.salt > 1.5) badNutrients.add('Sal (${data.salt.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.sportsPerformance:
        // Obj: Rendimiento deportivo. Prioriza carbohidratos de calidad para energía.
        // Más permisivo en calorías y azúcares naturales, estricto con grasas saturadas.
        isApproved = data.saturatedFat <= 4.0 && data.salt <= 1.0;
        if (isApproved) {
          message = data.carbs >= 30.0
              ? '¡Excelente para rendir! Los carbohidratos serán tu combustible durante el ejercicio.'
              : 'Aceptable. Podrías complementar con más hidratos de carbono para mejor rendimiento.';
        } else {
          message = 'No óptimo para rendimiento: la grasa saturada o la sal son demasiado altas.';
          if (data.saturatedFat > 4.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.salt > 1.0) badNutrients.add('Sal (${data.salt.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.maintainBalance:
        // Obj: Equilibrio. Criterios moderados en todos los macros.
        isApproved = data.calories <= 350 && data.saturatedFat <= 4.0 && data.sugar <= 8.0 && data.salt <= 1.0;
        if (isApproved) {
          message = data.fiber >= 3.0
              ? '¡Excelente! Macros equilibrados y buena fuente de fibra.'
              : 'Aprobado. Macros saludables, pero es mejorable: le falta fibra.';
        } else {
          message = '¡Atención! Supera los límites diarios recomendados de grasas saturadas, azúcar o sal para tu salud.';
          if (data.calories > 350) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.saturatedFat > 4.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 8.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.salt > 1.0) badNutrients.add('Sal (${data.salt.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;

      case GoalType.generalHealth:
        // Obj: Salud general. El más estricto: penaliza fuerte cualquier ultraprocesado.
        // Umbrales similares a maintainBalance pero penalty extra en azúcar.
        isApproved = data.calories <= 300 && data.saturatedFat <= 3.0 && data.sugar <= 6.0 && data.salt <= 0.8;
        if (isApproved) {
          message = data.fiber >= 3.0
              ? '¡Saludable! Bajo en azúcar y sal, con buena fibra. Un hábito excelente.'
              : 'Aceptable. Cuida que tus otros alimentos del día aporten suficiente fibra.';
        } else {
          message = 'Este producto no es ideal para salud general: supera los límites de azúcar, grasas saturadas o sal.';
          if (data.calories > 300) badNutrients.add('Calorías (${data.calories} kcal)');
          if (data.saturatedFat > 3.0) badNutrients.add('Grasas sat. (${data.saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.sugar > 6.0) badNutrients.add('Azúcar (${data.sugar.toStringAsFixed(1).replaceAll('.0', '')}g)');
          if (data.salt > 0.8) badNutrients.add('Sal (${data.salt.toStringAsFixed(1).replaceAll('.0', '')}g)');
        }
        break;
    }

    if (data.polyalcohols > 10.0) {
        message += '\n\nNota: Tiene muchos edulcorantes (polialcoholes) y en exceso puede causar molestias digestivas.';
        badNutrients.add('Polialcoholes (${data.polyalcohols.toStringAsFixed(1).replaceAll('.0', '')}g)');
    }

    // --- ANÁLISIS DE INGREDIENTES ---
    List<String> ingredientWarnings = [];
    if (data.ingredients.isNotEmpty) {
      final String ing = data.ingredients.toLowerCase();
      
      // Diccionario de ingredientes a penalizar
      final badIngredients = {
        'aceite de palma': 'Contiene aceite de palma (grasas saturadas pro-inflamatorias).',
        'aceite de colza': 'Contiene aceite de colza/canola refinado.',
        'aceite de girasol': 'Contiene aceite de girasol (alto en omega-6, pro-inflamatorio si se abusa).',
        'jarabe': 'Contiene jarabes (azúcar oculto).',
        'maltodextrina': 'Contiene maltodextrina (alto índice glucémico).',
        'dextrosa': 'Contiene dextrosa (azúcar añadido).',
        'glutamato': 'Contiene glutamato monosódico (potenciador del sabor).',
        'nitrito': 'Contiene nitritos (conservante cuestionado).',
        'aspartamo': 'Contiene aspartamo (edulcorante artificial).',
        'sucralosa': 'Contiene sucralosa (edulcorante artificial).',
      };

      final badIngredientsLabels = {
        'aceite de palma': 'Aceite de palma',
        'aceite de colza': 'Aceite de colza',
        'aceite de girasol': 'Aceite de girasol',
        'jarabe': 'Jarabes añadidos',
        'maltodextrina': 'Maltodextrina',
        'dextrosa': 'Dextrosa',
        'glutamato': 'Glutamato monosódico',
        'nitrito': 'Nitritos',
        'aspartamo': 'Aspartamo',
        'sucralosa': 'Sucralosa',
      };

      badIngredients.forEach((key, warning) {
        // Ignorar si está precedido por "sin", "libre de", "0%"
        final regex = RegExp(r'(?<!sin\s)(?<!libre de\s)(?<!0%\s)\b' + RegExp.escape(key) + r'\b', caseSensitive: false);
        if (regex.hasMatch(ing)) {
          ingredientWarnings.add(warning);
          final label = badIngredientsLabels[key];
          if (label != null) {
            badIngredientsList.add(label);
          }
        }
      });

      if (ingredientWarnings.isNotEmpty) {
        if (isApproved && (userGoal == GoalType.maintainBalance || userGoal == GoalType.generalHealth)) {
          isApproved = false; // Penalizamos fuerte si el objetivo es salud
          message = 'Macros correctos, pero contiene ingredientes ultraprocesados perjudiciales para la salud.';
        } else {
          message += '\n\nAdvertencias de ingredientes: se han detectado ingredientes poco saludables.';
        }
      }
    }

    final List<String> dynamicSections = [];
    if (!isApproved || badNutrients.isNotEmpty || ingredientWarnings.isNotEmpty || badIngredientsList.isNotEmpty) {
      dynamicSections.add('advertencias_ingredientes');
    }
    if (!isApproved) {
      dynamicSections.add('alternativas_saludables');
    }
    dynamicSections.add('explicacion_biometricos');

    return ScanResult(
      isApproved: isApproved,
      title: isApproved ? 'Aprobado' : '¡Atención!',
      message: message,
      data: data,
      originalName: data.productName,
      ingredientWarnings: ingredientWarnings,
      badNutrients: badNutrients,
      badIngredients: badIngredientsList,
      estimatedCategory: category,
      dynamicSections: dynamicSections,
      ean: data.ean,
    );
  }

  /// Reconstruye el texto agrupando líneas que estén en la misma altura (Y)
  /// para evitar el problema de que ML Kit lea en columnas en lugar de filas.
  String _reconstructTextByBoundingBoxes(RecognizedText recognizedText) {
    List<TextLine> allLines = [];
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        allLines.add(line);
      }
    }

    if (allLines.isEmpty) return "";

    // --- FILTRO INTELIGENTE DE COLUMNA ---
    // Buscar la posición X (izquierda) donde empieza la tabla nutricional.
    // Las etiquetas de la tabla suelen tener muy pocas palabras (ej: "Grasas", "Hidratos de carbono")
    // a diferencia de los ingredientes ("harina de trigo, grasas vegetales, ...").
    List<double> tableHeaderLefts = [];
    final tableKeywords = ['grasas', 'hidratos', 'proteinas', 'proteínas', 'azucares', 'azúcares'];
    
    for (var line in allLines) {
      final textLower = line.text.toLowerCase();
      if (tableKeywords.any((k) => textLower.contains(k))) {
         // Si la línea tiene 4 palabras o menos, es casi seguro un encabezado de tabla, no ingredientes.
         if (line.text.trim().split(' ').length <= 4) {
             tableHeaderLefts.add(line.boundingBox.left);
         }
      }
    }

    if (tableHeaderLefts.isNotEmpty) {
      // Ordenar para encontrar la mediana
      tableHeaderLefts.sort();
      double medianLeft = tableHeaderLefts[tableHeaderLefts.length ~/ 2];
      
      // Eliminar bloques que EMPIECEN demasiado a la izquierda de la tabla.
      // Usamos el alto de la caja como una métrica relativa segura (ej. 2 veces la altura de la letra)
      allLines.removeWhere((line) => line.boundingBox.left < medianLeft - (line.boundingBox.height * 2));
    }
    // ------------------------------------

    // Ordenar todas las líneas restantes por su posición superior (Y)
    allLines.sort((a, b) => a.boundingBox.top.compareTo(b.boundingBox.top));

    List<List<TextLine>> rows = [];
    List<TextLine> currentRow = [allLines.first];
    
    // Agrupar líneas si su posición vertical difiere en menos de la mitad de su propia altura
    for (int i = 1; i < allLines.length; i++) {
      final currentLine = allLines[i];
      final rowTop = currentRow.first.boundingBox.top;
      final rowHeight = currentRow.first.boundingBox.height;
      
      // Si la diferencia Y con el INICIO de la fila es menor a la mitad de la altura de la letra, es la misma línea
      if ((currentLine.boundingBox.top - rowTop).abs() < rowHeight * 0.5) {
        currentRow.add(currentLine);
      } else {
        rows.add(currentRow);
        currentRow = [currentLine];
      }
    }
    rows.add(currentRow);

    // Para cada fila agrupada, ordenar las líneas de izquierda a derecha (X)
    String reconstructed = "";
    for (var row in rows) {
      row.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      String rowText = row.map((line) => line.text).join(" ");
      reconstructed = '$reconstructed$rowText\n';
    }

    return reconstructed;
  }

  String _cleanAndNormalizeText(String text) {
    String t = text.toLowerCase();
    
    // 1. Correcciones de letras/números confundidos (OCR)
    t = t.replaceAll(RegExp(r'\b[oO]\b'), '0');
    t = t.replaceAll(RegExp(r'([0-9])[oO]'), r'${1}0');
    t = t.replaceAll(RegExp(r'[oO]([0-9])'), r'0${1}');
    t = t.replaceAll(RegExp(r'([0-9])[lI|]'), r'${1}1');
    t = t.replaceAll(RegExp(r'[lI|]([0-9])'), r'1${1}');
    
    // Errores comunes de unidades
    t = t.replaceAll('kcai', 'kcal');
    t = t.replaceAll(RegExp(r'kca\b'), 'kcal');
    t = t.replaceAll('k]', 'kj');
    
    // 2. Correcciones de orden de palabras. 
    // Usamos replaceAllMapped para poder inyectar el grupo capturado (m[1]) correctamente en Dart.
    t = t.replaceAllMapped(RegExp(r'valor\s+(.*?)\s+energ[eé]tico'), (m) => 'valor energético ${m[1]}');
    t = t.replaceAllMapped(RegExp(r'hidratos\s+(.*?)\s+de carbono'), (m) => 'hidratos de carbono ${m[1]}');
    t = t.replaceAllMapped(RegExp(r'de las cuales\s+(.*?)\s+saturadas'), (m) => 'de las cuales saturadas ${m[1]}');
    t = t.replaceAllMapped(RegExp(r'de los cuales\s+(.*?)\s+az[uú]cares'), (m) => 'de los cuales azúcares ${m[1]}');
    
    // 3. Limpieza de caracteres extraños al inicio de las palabras
    t = t.replaceAll('|', '');
    
    // 4. Corrección avanzada de la letra "g" leída como "9" en los macros.
    final lineas = t.split('\n');
    final macrosKeywords = ['grasa', 'hidrato', 'carbo', 'azucar', 'azúcar', 'proteina', 'proteína', 'sal', 'fibra'];
    for (int i = 0; i < lineas.length; i++) {
      String l = lineas[i];
      if (macrosKeywords.any((k) => l.contains(k))) {
        // Caso A: El 9 está separado por un espacio (ej: "1,2 9" o "7 9") -> Siempre es una "g"
        l = l.replaceAllMapped(RegExp(r'(\d)\s+9\s*$'), (m) => '${m[1]} g');
        
        // Caso B: El 9 está pegado (ej: "799" o "39").
        // Solo lo corregimos a "g" si el número resultante (sin el 9) tiene al menos 2 dígitos (ej 79), 
        // lo que significa que el número original era > 100 (ej 799). 
        // Un macro > 100g es imposible, así que es seguro corregirlo.
        // Si es "39", podría ser 39 gramos reales, así que no lo tocamos por precaución.
        // Evitamos aplicar esto a 'sal' o 'sodio' o si contiene 'mg' donde los números >100 son posibles.
        if (!l.contains('mg') && !l.contains('sal') && !l.contains('sodio')) {
          l = l.replaceAllMapped(RegExp(r'(\d{2,})9\s*$'), (m) => '${m[1]} g');
        }
      }
      lineas[i] = l;
    }
    t = lineas.join('\n');
    
    return t;
  }

  String _isolateNutritionTable(String text) {
    final keywords = ['información nutricional', 'informacion nutricional', 'valores medios', 'declaracion nutricional', 'declaración nutricional', 'energia', 'energía', 'valor energético', 'valor energetico'];
    
    int bestIndex = -1;
    for (String k in keywords) {
      int idx = text.indexOf(k);
      if (idx != -1 && (bestIndex == -1 || idx < bestIndex)) {
        bestIndex = idx;
      }
    }

    if (bestIndex != -1) {
      return text.substring(bestIndex);
    }
    return text;
  }

  int? _parseLineByLineInt(String text, List<String> keywords) {
    final lines = text.split('\n');
    for (String line in lines) {
      if (keywords.any((k) => line.contains(k))) {
        // Para las calorías, si la línea tiene "kj" y "kcal", priorizamos el número que está justo antes de "kcal"
        if (line.contains('kcal')) {
          final regexKcal = RegExp(r'(\d+)\s*kcal');
          final matchKcal = regexKcal.firstMatch(line);
          if (matchKcal != null && matchKcal.groupCount >= 1) {
            final numberStr = matchKcal.group(1);
            if (numberStr != null) return int.tryParse(numberStr);
          }
        }
        
        // Comportamiento por defecto (captura el primer número)
        final regex = RegExp(r'(\d+)');
        final match = regex.firstMatch(line);
        if (match != null && match.groupCount >= 1) {
          final numberStr = match.group(1);
          if (numberStr != null) return int.tryParse(numberStr);
        }
      }
    }
    return null;
  }

  double? _parseLineByLineDouble(String text, List<String> keywords) {
    final lines = text.split('\n');
    for (String line in lines) {
      if (keywords.any((k) => line.contains(k))) {
        // Capture the number including optional comma/dot and decimals
        final regex = RegExp(r'(\d+[.,]?\d*)');
        final match = regex.firstMatch(line);
        if (match != null && match.groupCount >= 1) {
          String? numberStr = match.group(1);
          if (numberStr != null) {
            numberStr = numberStr.replaceAll(',', '.');
            return double.tryParse(numberStr);
          }
        }
      }
    }
    return null;
  }

  void dispose() {
    _textRecognizer.close();
    _barcodeScanner.close();
  }
}
