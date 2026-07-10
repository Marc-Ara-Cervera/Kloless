import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'ai_scanner_service.dart';
import '../providers/user_profile_provider.dart';

class OpenFoodFactsService {
  /// Busca alternativas saludables (ordenadas por mejor Nutri-Score)
  /// de una categoría en un supermercado específico.
  static Future<String> buscarAlternativas(String categoria, String supermercado) async {
    try {
      if (supermercado.toLowerCase() == 'ninguno') {
        supermercado = ''; // Búsqueda general
      }
      
      String url = 'https://world.openfoodfacts.org/cgi/search.pl?action=process'
          '&tagtype_0=categories&tag_contains_0=contains&tag_0=$categoria'
          '&sort_by=nutriscore_score&page_size=3&json=true';
      
      if (supermercado.isNotEmpty) {
        url += '&tagtype_1=stores&tag_contains_1=contains&tag_1=$supermercado';
      }

      final response = await _getWithRetry(url);

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final products = data['products'] as List<dynamic>?;
        
        if (products != null && products.isNotEmpty) {
          final items = <String>[];
          for (var p in products) {
            final name = p['product_name_es'] ?? p['product_name'] ?? 'Producto sin nombre';
            final brands = p['brands'] ?? '';
            final nutriscore = (p['nutriscore_grade'] ?? 'N/A').toString().toUpperCase();
            final brandStr = brands.isNotEmpty ? ' ($brands)' : '';
            items.add('$name$brandStr [$nutriscore]');
          }
          final superm = supermercado.isEmpty ? 'cualquier sitio' : supermercado;
          return 'en $superm: ${items.join(", ")}.';
        } else {
          final superm = supermercado.isEmpty ? 'la base de datos' : supermercado;
          return 'No se encontraron alternativas saludables en $superm para la categoría $categoria.';
        }
      } else {
        return 'Error al conectar con Open Food Facts (${response?.statusCode ?? 'timeout'}).';
      }
    } catch (e) {
      return "Error interno al buscar alternativas: $e";
    }
  }

  /// Busca un producto por su código de barras (EAN/UPC) en Open Food Facts
  /// y lo convierte a `NutritionalData`. Si no existe, devuelve null.
  static Future<NutritionalData?> buscarProductoPorEAN(String ean) async {
    try {
      final url = 'https://world.openfoodfacts.org/api/v0/product/$ean.json';
      final response = await _getWithRetry(url);

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data['status'] == 1 && data['product'] != null) {
          final product = data['product'];
          final nutriments = product['nutriments'] ?? {};

          return NutritionalData(
            calories: (nutriments['energy-kcal_100g'] ?? 0).toInt(),
            protein: (nutriments['proteins_100g'] ?? 0).toDouble(),
            carbs: (nutriments['carbohydrates_100g'] ?? 0).toDouble(),
            fat: (nutriments['fat_100g'] ?? 0).toDouble(),
            saturatedFat: (nutriments['saturated-fat_100g'] ?? 0).toDouble(),
            sugar: (nutriments['sugars_100g'] ?? 0).toDouble(),
            fiber: (nutriments['fiber_100g'] ?? 0).toDouble(),
            salt: (nutriments['salt_100g'] ?? 0).toDouble(),
            polyalcohols: (nutriments['polyols_100g'] ?? 0).toDouble(),
            rawText: "Datos obtenidos de Open Food Facts (EAN: $ean)",
            ingredients: product['ingredients_text_es'] ?? product['ingredients_text'] ?? '',
            productName: product['product_name_es'] ?? product['product_name'] ?? 'Producto Escaneado',
            store: product['stores']?.toString().split(',').first.trim() ?? '',
            imageUrl: product['image_url'] ?? product['image_front_url'],
            brand: product['brands']?.toString().split(',').first.trim(),
            nutriscoreGrade: product['nutriscore_grade']?.toString().toUpperCase(),
            ean: ean,
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint('[OpenFoodFacts] Error al buscar EAN en OFF: $e');
      return null;
    }
  }

  /// Busca alternativas saludables y devuelve datos con su EAN, nombre, marca y nutriscore
  static Future<List<Map<String, dynamic>>> buscarAlternativasConEAN(String categoria, String supermercado) async {
    try {
      if (supermercado.toLowerCase() == 'ninguno') {
        supermercado = '';
      }

      final catEncoded = Uri.encodeComponent(categoria);
      
      Future<List<dynamic>?> fetchProducts(String fetchUrl) async {
        final response = await _getWithRetry(fetchUrl);
        if (response != null && response.statusCode == 200) {
           final data = jsonDecode(utf8.decode(response.bodyBytes));
           return data['products'] as List<dynamic>?;
        }
        return null;
      }

      String urlCats = 'https://world.openfoodfacts.org/cgi/search.pl?action=process'
          '&tagtype_0=categories&tag_contains_0=contains&tag_0=$catEncoded'
          '&page_size=40&json=true';
      if (supermercado.isNotEmpty) {
        final storeEncoded = Uri.encodeComponent(supermercado.toLowerCase());
        urlCats += '&tagtype_1=stores&tag_contains_1=contains&tag_1=$storeEncoded';
      }

      var products = await fetchProducts(urlCats);

      // Si no encuentra con categories, fall back a search_terms
      if (products == null || products.isEmpty) {
        String urlTerms = 'https://world.openfoodfacts.org/cgi/search.pl?action=process'
            '&search_terms=$catEncoded&search_simple=1'
            '&page_size=40&json=true';
        if (supermercado.isNotEmpty) {
          final storeEncoded = Uri.encodeComponent(supermercado.toLowerCase());
          urlTerms += '&tagtype_0=stores&tag_contains_0=contains&tag_0=$storeEncoded';
        }
        products = await fetchProducts(urlTerms);
      }

      if (products != null) {
          final result = <Map<String, dynamic>>[];
          for (var p in products) {
            final ean = p['code']?.toString() ?? '';
            if (ean.isNotEmpty) {
              result.add({
                'ean': ean,
                'nombre': p['product_name_es'] ?? p['product_name'] ?? 'Producto sin nombre',
                'marca': p['brands'] ?? '',
                'nutriscore': (p['nutriscore_grade'] ?? 'N/A').toString().toUpperCase(),
              });
            }
          }
          return result;
        }
    } catch (e) {
      debugPrint('[OpenFoodFacts] Error al buscar alternativas con EAN: $e');
    }
    return [];
  }

  /// Obtiene la tarjeta del alimento con su imagen y calcula el texto destacado según el objetivo del usuario
  static Future<FoodCardData?> obtenerTarjetaAlimento(String ean, GoalType goal) async {
    try {
      final url = 'https://world.openfoodfacts.org/api/v0/product/$ean.json';
      final response = await _getWithRetry(url);

      if (response != null && response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (data['status'] == 1 && data['product'] != null) {
          final product = data['product'];
          final nutriments = product['nutriments'] ?? {};
          final name = product['product_name_es'] ?? product['product_name'] ?? 'Producto Escaneado';
          final imageUrl = product['image_front_url'] ?? product['image_url'] ?? '';

          final double calories = (nutriments['energy-kcal_100g'] ?? 0).toDouble();
          final double protein = (nutriments['proteins_100g'] ?? 0).toDouble();
          final double carbs = (nutriments['carbohydrates_100g'] ?? 0).toDouble();
          final double fat = (nutriments['fat_100g'] ?? 0).toDouble();
          final double saturatedFat = (nutriments['saturated-fat_100g'] ?? 0).toDouble();
          final double sugar = (nutriments['sugars_100g'] ?? 0).toDouble();
          final double fiber = (nutriments['fiber_100g'] ?? 0).toDouble();

          // Determinar información nutricional destacable
          String highlightText = '';
          switch (goal) {
            case GoalType.gainMuscle:
            case GoalType.volume:
              if (protein >= 8.0) {
                highlightText = 'Alto en proteína (${protein.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else if (calories >= 300) {
                highlightText = 'Calórico e ideal volumen (${calories.toInt()} kcal)';
              } else {
                highlightText = 'Proteína: ${protein.toStringAsFixed(1).replaceAll('.0', '')}g';
              }
              break;
            case GoalType.loseFat:
            case GoalType.definition:
              if (sugar <= 2.0 && calories <= 150) {
                highlightText = 'Bajo en kcal y azúcar (${calories.toInt()} kcal)';
              } else if (calories <= 100) {
                highlightText = 'Muy ligero (${calories.toInt()} kcal)';
              } else if (protein >= 10.0) {
                highlightText = 'Saciante y proteico (${protein.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else if (sugar <= 5.0) {
                highlightText = 'Bajo en azúcar (${sugar.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else {
                highlightText = 'Solo ${calories.toInt()} kcal';
              }
              break;
            case GoalType.generalHealth:
              if (fiber >= 3.0) {
                highlightText = 'Rico en fibra (${fiber.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else if (sugar <= 3.0) {
                highlightText = 'Bajo en azúcar (${sugar.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else if (saturatedFat <= 1.5) {
                highlightText = 'Bajo en grasa sat. (${saturatedFat.toStringAsFixed(1).replaceAll('.0', '')}g)';
              } else {
                highlightText = 'Alimento saludable';
              }
              break;
            case GoalType.sportsPerformance:
              if (carbs >= 25.0) {
                highlightText = 'Energía limpia: ${carbs.toStringAsFixed(1).replaceAll('.0', '')}g HC';
              } else if (protein >= 8.0) {
                highlightText = 'Recuperación: ${protein.toStringAsFixed(1).replaceAll('.0', '')}g Prot';
              } else {
                highlightText = 'Carbohidratos: ${carbs.toStringAsFixed(1).replaceAll('.0', '')}g';
              }
              break;
            case GoalType.maintainBalance:
              highlightText = 'Proteínas: ${protein.toStringAsFixed(1).replaceAll('.0', '')}g | Fibra: ${fiber.toStringAsFixed(1).replaceAll('.0', '')}g';
              break;
          }

          return FoodCardData(
            ean: ean,
            productName: name,
            imageUrl: imageUrl,
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            highlightText: highlightText,
          );
        }
      }
    } catch (e) {
      debugPrint('[OpenFoodFacts] Error al obtener tarjeta de alimento: $e');
    }
    return null;
  }

  static Future<http.Response?> _getWithRetry(String url, {int maxRetries = 2}) async {
    int attempts = 0;
    while (attempts <= maxRetries) {
      try {
        final response = await http.get(Uri.parse(url), headers: {
          'User-Agent': 'CalogetApp/1.0',
        }).timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          return response;
        } else if (response.statusCode == 429 || response.statusCode >= 500) {
          debugPrint('[OpenFoodFacts] HTTP ${response.statusCode} en GET. Reintentando...');
        } else {
          return response;
        }
      } catch (e) {
        debugPrint('[OpenFoodFacts] Exception HTTP GET: $e. Reintentando...');
      }
      
      attempts++;
      if (attempts <= maxRetries) {
        await Future.delayed(Duration(seconds: 2 * attempts));
      }
    }
    return null;
  }
}
