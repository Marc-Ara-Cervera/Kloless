import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../services/ai_scanner_service.dart';
import '../../../../providers/user_profile_provider.dart';
import '../domain/models/agent_state.dart';
import '../domain/models/nutritional_result.dart';

class NutritionalAgentService {
  final String apiKey = 'sk-f19212e113e64811b0897a42a823597b'; // Same as existing service

  Stream<AgentState> analyzeProduct(NutritionalData data, UserProfileProvider profile) async* {
    yield AgentThinking("Preparando el análisis inicial...");

    String goalString = _getGoalString(profile.currentGoal);
    final alergiasString = profile.allergies.isNotEmpty ? profile.allergies.join(', ') : 'Ninguna declarada';

    final systemPrompt = '''
You are an expert Nutritional Agent. Your objective is to analyze a food product based on its Open Food Facts data and the user's personal profile (allergies, diet, health goals).

### Output Structure
Your response MUST be strictly structured in two sequential parts:

PART 1: Chain of Thought (Real-time UI updates)
You must perform your reasoning inside a <thinking> block. Within this block, you must explicitly declare each phase of your analysis using <step> tags. Keep the text inside each <step> concise and user-friendly.

Required thinking steps format:
<thinking>
<step>Analizando perfil nutricional y macronutrientes...</step>
[Your internal reasoning]
<step>Cruzando datos con tus alergias y dieta...</step>
[Your internal reasoning]
<step>Evaluando aditivos e ingredientes...</step>
[Your internal reasoning]
<step>Calculando la puntuación final...</step>
[Your internal reasoning]
</thinking>

PART 2: Final JSON Result
Immediately after the </thinking> tag, output a strictly valid JSON object containing the final evaluation. 
DO NOT wrap the JSON in markdown formatting (e.g., do not use ```json). DO NOT output any text after the JSON.

### JSON Schema
{
  "score": <integer between 0 and 100>,
  "pros": ["<string>"],
  "cons": ["<string>"],
  "additives_warnings": [
    {
      "name": "<string>",
      "risk_level": "<string: 'low', 'medium', or 'high'>",
      "description": "<string>"
    }
  ],
  "recommendations": [
    {
      "product_name": "<string>",
      "reason": "<string>"
    }
  ]
}

### Evaluation Guidelines
1. Personalization is paramount: If a product contains an ingredient the user is allergic to, score MUST be 0.
2. Tone: Objective, scientific, yet easy to understand for a general consumer. Spanish language.
''';

    final userPrompt = '''
<user_profile>
Objetivo: \$goalString
Alergias e Intolerancias: \$alergiasString
</user_profile>

<product_scanned>
Nombre: \${data.productName}
Ingredientes: \${data.ingredients}
Nutrición (x100g): 
- Calorías: \${data.calories} kcal
- Proteínas: \${data.protein}g
- Grasas totales: \${data.fat}g (Saturadas: \${data.saturatedFat}g)
- Carbohidratos: \${data.carbs}g (Azúcares: \${data.sugar}g)
- Fibra: \${data.fiber}g
- Sal: \${data.salt}g
</product_scanned>
''';

    final request = http.Request('POST', Uri.parse('https://api.deepseek.com/chat/completions'));
    request.headers.addAll({
      'Content-Type': 'application/json',
      'Authorization': 'Bearer \$apiKey',
    });
    request.body = jsonEncode({
      "model": "deepseek-chat",
      "messages": [
        {"role": "system", "content": systemPrompt},
        {"role": "user", "content": userPrompt}
      ],
      "stream": true,
      "temperature": 0.1
    });

    try {
      final client = http.Client();
      final response = await client.send(request);
      
      String buffer = "";
      bool isThinking = false;
      String currentJson = "";

      await for (final chunk in response.stream.transform(utf8.decoder)) {
        final lines = chunk.split('\\n');
        for (final line in lines) {
          if (line.trim().isEmpty || !line.startsWith('data: ')) continue;
          final chunkData = line.substring(6).trim();
          if (chunkData == '[DONE]') break;

          try {
            final jsonChunk = jsonDecode(chunkData);
            final content = jsonChunk['choices'][0]['delta']['content'] ?? "";
            buffer += content;

            if (!isThinking && buffer.contains('<thinking>')) {
               isThinking = true;
               buffer = buffer.substring(buffer.indexOf('<thinking>') + 10);
            }

            if (isThinking) {
               final startStepIdx = buffer.indexOf('<step>');
               final endStepIdx = buffer.indexOf('</step>');
               
               if (startStepIdx != -1 && endStepIdx != -1 && endStepIdx > startStepIdx) {
                  final stepText = buffer.substring(startStepIdx + 6, endStepIdx);
                  yield AgentThinking(stepText.trim());
                  // Remove parsed step from buffer
                  buffer = buffer.substring(endStepIdx + 7);
               }
               
               final endThinkingIdx = buffer.indexOf('</thinking>');
               if (endThinkingIdx != -1) {
                  isThinking = false;
                  currentJson = buffer.substring(endThinkingIdx + 11);
                  buffer = "";
               }
            } else if (currentJson.isNotEmpty || (!isThinking && !buffer.contains('<thinking>'))) {
               currentJson += content;
            }

          } catch (e) {
            // Ignore parse errors for partial chunks
          }
        }
      }

      final cleanJson = currentJson.trim();
      if (cleanJson.isEmpty) {
        yield AgentError("La respuesta JSON del agente está vacía.");
        return;
      }
      
      final jsonMap = jsonDecode(cleanJson);
      final result = NutritionalResult.fromJson(jsonMap);
      yield AgentSuccess(result);
      
    } catch (e) {
      yield AgentError("Hubo un error evaluando el producto: \$e");
    }
  }

  String _getGoalString(GoalType goal) {
    switch (goal) {
      case GoalType.gainMuscle:
        return 'Ganar Músculo: proteína alta, superávit calórico.';
      case GoalType.loseFat:
        return 'Perder Grasa: déficit calórico.';
      case GoalType.maintainBalance:
        return 'Mantenimiento y Equilibrio.';
      case GoalType.volume:
        return 'Volumen (Bulking): superávit alto.';
      case GoalType.definition:
        return 'Definición: déficit estricto, proteína muy alta.';
      case GoalType.sportsPerformance:
        return 'Rendimiento Deportivo.';
      case GoalType.generalHealth:
        return 'Salud General: enfoque en comida real.';
    }
  }
}
