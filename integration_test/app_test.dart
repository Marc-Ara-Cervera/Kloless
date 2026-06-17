import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:wheel_chooser/wheel_chooser.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:kloless/main.dart' as app;
import 'package:kloless/providers/user_profile_provider.dart';
import 'package:kloless/screens/scan_result_approved_screen.dart';
import 'package:kloless/screens/scan_result_warning_screen.dart';

// Test status indicator to control which scenario response is returned
enum ActiveTestScenario {
  yogurGriego,
  galletasChocolate,
  refrescoCola
}

class TestHttpOverrides extends HttpOverrides {
  static ActiveTestScenario currentScenario = ActiveTestScenario.yogurGriego;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return MockHttpClient();
  }
}

class MockHttpClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    return MockHttpClientRequest(method, url);
  }

  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    return MockHttpClientRequest('POST', url);
  }

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return MockHttpClientRequest('GET', url);
  }

  @override
  void close({bool force = false}) {}
}

class MockHttpClientRequest extends Fake implements HttpClientRequest {
  @override
  final String method;
  final Uri url;
  final List<int> _body = [];

  MockHttpClientRequest(this.method, this.url);

  @override
  Uri get uri => url;

  @override
  final HttpHeaders headers = MockHttpHeaders();

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  int contentLength = -1;

  @override
  bool bufferOutput = true;

  @override
  void add(List<int> data) {
    _body.addAll(data);
  }

  @override
  void write(Object? obj) {
    if (obj != null) {
      add(utf8.encode(obj.toString()));
    }
  }

  @override
  Future<dynamic> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      _body.addAll(chunk);
    }
  }

  @override
  Future<dynamic> flush() async {}

  @override
  Future<HttpClientResponse> get done => Completer<HttpClientResponse>().future;

  @override
  Future<HttpClientResponse> close() async {
    final bodyString = utf8.decode(_body);
    return MockHttpClientResponse(method, url, bodyString);
  }
}

class MockHttpHeaders extends Fake implements HttpHeaders {
  final Map<String, List<String>> _headers = {};

  @override
  ContentType? contentType;

  @override
  int contentLength = -1;

  @override
  List<String>? operator [](String name) => _headers[name.toLowerCase()];

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _headers.putIfAbsent(name.toLowerCase(), () => []).add(value.toString());
  }

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _headers[name.toLowerCase()] = [value.toString()];
  }

  @override
  void remove(String name, Object value) {
    _headers[name.toLowerCase()]?.remove(value.toString());
  }

  @override
  void removeAll(String name) {
    _headers.remove(name.toLowerCase());
  }

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _headers.forEach(action);
  }

  @override
  String? value(String name) {
    final values = _headers[name.toLowerCase()];
    if (values == null || values.isEmpty) return null;
    return values.first;
  }
}

class MockHttpClientResponse extends Fake implements HttpClientResponse {
  final String method;
  final Uri url;
  final String requestBody;

  MockHttpClientResponse(this.method, this.url, this.requestBody);

  @override
  int get statusCode => 200;

  @override
  String get reasonPhrase => 'OK';

  @override
  int get contentLength => bodyBytes.length;

  @override
  final HttpHeaders headers = MockHttpHeaders();

  @override
  bool get isRedirect => false;

  @override
  bool get persistentConnection => true;

  @override
  List<RedirectInfo> get redirects => const [];

  List<int> get bodyBytes {
    if (url.host == 'fonts.gstatic.com' || url.path.endsWith('.ttf') || url.path.endsWith('.otf')) {
      final paths = [
        'build/unit_test_assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
        'build/app/intermediates/flutter/debug/flutter_assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
        'build/app/intermediates/assets/debug/mergeDebugAssets/flutter_assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
      ];
      for (final p in paths) {
        final f = File(p);
        if (f.existsSync()) {
          try {
            return f.readAsBytesSync();
          } catch (_) {}
        }
      }
    }
    if (url.host == 'api.deepseek.com') {
      Map<String, dynamic> responseJson = {};
      
      switch (TestHttpOverrides.currentScenario) {
        case ActiveTestScenario.yogurGriego:
          responseJson = {
            "choices": [
              {
                "message": {
                  "role": "assistant",
                  "tool_calls": [
                    {
                      "id": "call_s1",
                      "type": "function",
                      "function": {
                        "name": "registrar_evaluacion_nutricional",
                        "arguments": jsonEncode({
                          "reasoning_step": "El yogur griego tiene buen perfil proteico.",
                          "is_approved": true,
                          "message": "Excelente aporte proteico para tus músculos.",
                          "bad_nutrients": [],
                          "bad_ingredients": [],
                          "estimated_category": "yogur",
                          "dynamic_sections": ["explicacion_biometricos"]
                        })
                      }
                    }
                  ]
                }
              }
            ]
          };
          break;
        case ActiveTestScenario.galletasChocolate:
          responseJson = {
            "choices": [
              {
                "message": {
                  "role": "assistant",
                  "tool_calls": [
                    {
                      "id": "call_s2_alt",
                      "type": "function",
                      "function": {
                        "name": "crear_tarjeta_alimento",
                        "arguments": jsonEncode({
                          "ean": "alt_galleta_ean"
                        })
                      }
                    },
                    {
                      "id": "call_s2_verdict",
                      "type": "function",
                      "function": {
                        "name": "registrar_evaluacion_nutricional",
                        "arguments": jsonEncode({
                          "reasoning_step": "Las galletas de chocolate no son aptas por exceso de azúcares y grasas saturadas.",
                          "is_approved": false,
                          "message": "No apto para perder grasa.",
                          "bad_nutrients": ["Azúcar (25g)", "Grasas sat. (8g)"],
                          "bad_ingredients": ["Aceite de palma", "Dextrosa"],
                          "estimated_category": "galletas",
                          "dynamic_sections": ["explicacion_biometricos", "advertencias_ingredientes", "alternativas_saludables"]
                        })
                      }
                    }
                  ]
                }
              }
            ]
          };
          break;
        case ActiveTestScenario.refrescoCola:
          responseJson = {
            "choices": [
              {
                "message": {
                  "role": "assistant",
                  "tool_calls": [
                    {
                      "id": "call_s3",
                      "type": "function",
                      "function": {
                        "name": "registrar_evaluacion_nutricional",
                        "arguments": jsonEncode({
                          "reasoning_step": "El refresco de cola tiene exceso de azúcar y aditivos perjudiciales.",
                          "is_approved": false,
                          "message": "No apto para salud general.",
                          "bad_nutrients": ["Azúcar (10.6g)"],
                          "bad_ingredients": ["Ácido fosfórico", "Jarabe de maíz"],
                          "estimated_category": "refrescos",
                          "dynamic_sections": ["explicacion_biometricos", "advertencias_ingredientes"]
                        })
                      }
                    }
                  ]
                }
              }
            ]
          };
          break;
      }
      return utf8.encode(jsonEncode(responseJson));
    } else if (url.host == 'world.openfoodfacts.org') {
      if (url.path.contains('/api/v0/product/')) {
        final segments = url.pathSegments;
        final ean = segments.isNotEmpty ? segments.last.replaceAll('.json', '') : '';
        
        Map<String, dynamic> productJson = {};
        if (ean == 'yogur_griego_ean') {
          productJson = {
            "status": 1,
            "product": {
              "code": "yogur_griego_ean",
              "product_name_es": "Yogur Griego Natural",
              "ingredients_text_es": "Leche entera pasteurizada de vaca, nata, proteínas de la leche, fermentos lácticos.",
              "image_front_url": "https://example.com/yogur.jpg",
              "nutriments": {
                "energy-kcal_100g": 120,
                "proteins_100g": 10.0,
                "carbohydrates_100g": 4.0,
                "fat_100g": 9.0,
                "saturated-fat_100g": 6.0,
                "sugars_100g": 3.5,
                "fiber_100g": 0.0,
                "salt_100g": 0.1
              }
            }
          };
        } else if (ean == 'galletas_chocolate_ean') {
          productJson = {
            "status": 1,
            "product": {
              "code": "galletas_chocolate_ean",
              "product_name_es": "Galletas de Chocolate",
              "ingredients_text_es": "Harina de trigo, azúcar, grasa vegetal de palma, cacao desgrasado en polvo, jarabe de glucosa.",
              "image_front_url": "https://example.com/galletas.jpg",
              "nutriments": {
                "energy-kcal_100g": 480,
                "proteins_100g": 6.0,
                "carbohydrates_100g": 65.0,
                "fat_100g": 20.0,
                "saturated-fat_100g": 10.0,
                "sugars_100g": 35.0,
                "fiber_100g": 3.0,
                "salt_100g": 0.6
              }
            }
          };
        } else if (ean == 'refresco_cola_ean') {
          productJson = {
            "status": 1,
            "product": {
              "code": "refresco_cola_ean",
              "product_name_es": "Refresco de Cola",
              "ingredients_text_es": "Agua carbonatada, azúcar, colorante e-150d, acidulante ácido fosfórico, aromas naturales.",
              "image_front_url": "https://example.com/refresco.jpg",
              "nutriments": {
                "energy-kcal_100g": 42,
                "proteins_100g": 0.0,
                "carbohydrates_100g": 10.6,
                "fat_100g": 0.0,
                "saturated-fat_100g": 0.0,
                "sugars_100g": 10.6,
                "fiber_100g": 0.0,
                "salt_100g": 0.0
              }
            }
          };
        } else if (ean == 'alt_galleta_ean') {
          productJson = {
            "status": 1,
            "product": {
              "code": "alt_galleta_ean",
              "product_name_es": "Tortitas de Avena y Manzana",
              "image_front_url": "https://example.com/alt_galleta.jpg",
              "nutriments": {
                "energy-kcal_100g": 180,
                "proteins_100g": 8.0,
                "carbohydrates_100g": 30.0,
                "fat_100g": 2.0,
                "saturated-fat_100g": 0.5,
                "sugars_100g": 2.0,
                "fiber_100g": 5.0,
                "salt_100g": 0.1
              }
            }
          };
        }
        return utf8.encode(jsonEncode(productJson));
      } else if (url.path.contains('/cgi/search.pl')) {
        final categoria = url.queryParameters['tag_0'] ?? '';
        List<Map<String, dynamic>> productsList = [];
        if (categoria == 'galletas') {
          productsList = [
            {
              "code": "alt_galleta_ean",
              "product_name_es": "Tortitas de Avena y Manzana",
              "brands": "Marca Fit",
              "nutriscore_grade": "B"
            }
          ];
        }
        return utf8.encode(jsonEncode({
          "products": productsList
        }));
      }
    }
    return utf8.encode('{}');
  }

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(bodyBytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

}

void main() {
  // 1. Initialize integration test binding
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    // Standard mock handlers to avoid native camera or barcode channel crashes
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('google_mlkit_barcode_scanning'), (MethodCall methodCall) async => []);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('google_mlkit_text_recognizer'), (MethodCall methodCall) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (MethodCall methodCall) async => './');
  });

  setUp(() async {
    // 6. Reset SharedPreferences before each test
    SharedPreferences.setMockInitialValues({});
    HttpOverrides.global = TestHttpOverrides();
  });

  tearDown(() async {
    // 6. Reset SharedPreferences after each test
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    HttpOverrides.global = null;
  });

  group('Autonomous Nutrition Agent - E2E Integration Suite', () {
    
    testWidgets('Escenario 1 (Ganar Músculo + Yogur Griego)', (WidgetTester tester) async {
      TestHttpOverrides.currentScenario = ActiveTestScenario.yogurGriego;

      // Launch application
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Configure user profile
      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final ageChooserFinder = find.byType(WheelChooser);
      final weightSliderFinder = find.byType(Slider).first;
      final heightSliderFinder = find.byType(Slider).last;

      expect(ageChooserFinder, findsOneWidget);
      expect(weightSliderFinder, findsOneWidget);
      expect(heightSliderFinder, findsOneWidget);

      // Input age: 25, weight: 80, height: 180
      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(25);
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(80.0);
      tester.widget<Slider>(heightSliderFinder).onChanged?.call(180.0);
      await tester.pumpAndSettle();

      // Set goal: Ganar Músculo
      final goalMuscle = find.text('Ganar Músculo');
      expect(goalMuscle, findsOneWidget);
      await tester.ensureVisible(goalMuscle);
      await tester.tap(goalMuscle);
      await tester.pumpAndSettle();

      // Navigate back to Scanner tab
      await tester.tap(find.text('Escanear').last);
      await tester.pumpAndSettle();

      // Enter mock EAN using the test hidden input
      final barcodeInput = find.byKey(const Key('barcode_scanner_test_input'));
      expect(barcodeInput, findsOneWidget);
      await tester.enterText(barcodeInput, 'yogur_griego_ean');
      await tester.testTextInput.receiveAction(TextInputAction.done);

      // Wait for network requests, loading, and navigation animations to settle
      await tester.pumpAndSettle();

      // Assert ScanResultApprovedScreen is shown
      expect(find.byType(ScanResultApprovedScreen), findsOneWidget);

      // Verify profile is displayed correctly (Age: 25, weight: 80, height: 180)
      expect(find.text('TU PERFIL NUTRICIONAL'), findsOneWidget);
      expect(find.textContaining('80.0 kg | 25 años'), findsOneWidget);
      expect(find.text('Ganar Músculo'), findsOneWidget);

      // Verify no warning section is shown
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsNothing);

      // Verify no alternatives section is shown
      expect(find.text('SUGERENCIAS RECOMENDADAS'), findsNothing);
    });

    testWidgets('Escenario 2 (Perder Grasa + Galletas de Chocolate)', (WidgetTester tester) async {
      TestHttpOverrides.currentScenario = ActiveTestScenario.galletasChocolate;

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final ageChooserFinder = find.byType(WheelChooser);
      final weightSliderFinder = find.byType(Slider).first;
      final heightSliderFinder = find.byType(Slider).last;

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(30);
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(95.0);
      tester.widget<Slider>(heightSliderFinder).onChanged?.call(175.0);
      await tester.pumpAndSettle();

      final goalLoseFat = find.text('Bajar de Grasa');
      expect(goalLoseFat, findsOneWidget);
      await tester.ensureVisible(goalLoseFat);
      await tester.tap(goalLoseFat);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escanear').last);
      await tester.pumpAndSettle();

      final barcodeInput = find.byKey(const Key('barcode_scanner_test_input'));
      expect(barcodeInput, findsOneWidget);
      await tester.enterText(barcodeInput, 'galletas_chocolate_ean');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Assert ScanResultWarningScreen is shown
      expect(find.byType(ScanResultWarningScreen), findsOneWidget);

      // Verify profile is displayed correctly (Age: 30, weight: 95, height: 175)
      expect(find.text('TU PERFIL NUTRICIONAL'), findsOneWidget);
      expect(find.textContaining('95.0 kg | 30 años'), findsOneWidget);
      expect(find.text('Bajar de Grasa'), findsOneWidget);

      // Verify warning section (exhibits both nutrients and ingredients warnings)
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsOneWidget);
      expect(find.text('Azúcar (25g)'), findsOneWidget);
      expect(find.text('Grasas sat. (8g)'), findsOneWidget);
      expect(find.text('Aceite de palma'), findsOneWidget);
      expect(find.text('Dextrosa'), findsOneWidget);

      // Verify alternatives section
      expect(find.text('ALTERNATIVAS RECOMENDADAS'), findsOneWidget);
      expect(find.text('Tortitas de Avena y Manzana'), findsOneWidget);
    });

    testWidgets('Escenario 3 (Salud General + Refresco)', (WidgetTester tester) async {
      TestHttpOverrides.currentScenario = ActiveTestScenario.refrescoCola;

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final ageChooserFinder = find.byType(WheelChooser);
      final weightSliderFinder = find.byType(Slider).first;
      final heightSliderFinder = find.byType(Slider).last;

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(45);
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(70.0);
      tester.widget<Slider>(heightSliderFinder).onChanged?.call(165.0);
      await tester.pumpAndSettle();

      final goalHealth = find.text('Mantener Equilibrio');
      expect(goalHealth, findsOneWidget);
      await tester.ensureVisible(goalHealth);
      await tester.tap(goalHealth);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Escanear').last);
      await tester.pumpAndSettle();

      final barcodeInput = find.byKey(const Key('barcode_scanner_test_input'));
      expect(barcodeInput, findsOneWidget);
      await tester.enterText(barcodeInput, 'refresco_cola_ean');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Assert ScanResultWarningScreen is shown
      expect(find.byType(ScanResultWarningScreen), findsOneWidget);

      // Verify profile is displayed correctly (Age: 45, weight: 70, height: 165)
      expect(find.text('TU PERFIL NUTRICIONAL'), findsOneWidget);
      expect(find.textContaining('70.0 kg | 45 años'), findsOneWidget);

      // Verify warning section contains nutrients and ingredients
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsOneWidget);
      expect(find.text('Azúcar (10.6g)'), findsOneWidget);
      expect(find.text('Ácido fosfórico'), findsOneWidget);
      expect(find.text('Jarabe de maíz'), findsOneWidget);

      // Verify alternatives section remains hidden
      expect(find.text('ALTERNATIVAS RECOMENDADAS'), findsNothing);
    });
  });
}
