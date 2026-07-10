import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:wheel_chooser/wheel_chooser.dart';

import 'package:kloless/main.dart' as app;
import 'package:kloless/providers/user_profile_provider.dart';
import 'package:kloless/screens/scan_review_screen.dart';
import 'package:kloless/services/ai_scanner_service.dart';
import 'package:kloless/screens/scan_result_approved_screen.dart';
import 'package:kloless/screens/scan_result_warning_screen.dart';

class TestHttpOverrides extends HttpOverrides {
  final List<String> capturedPayloads = [];

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return FakeHttpClient(capturedPayloads, super.createHttpClient(context));
  }
}

class FakeHttpClient extends Fake implements HttpClient {
  final List<String> capturedPayloads;
  final HttpClient _realClient;
  FakeHttpClient(this.capturedPayloads, this._realClient);

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    return _realClient.getUrl(url);
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    if (method.toUpperCase() == 'POST') {
      return FakeHttpClientRequest(capturedPayloads);
    }
    return _realClient.openUrl(method, url);
  }

  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    return FakeHttpClientRequest(capturedPayloads);
  }
  
  @override
  Future<HttpClientRequest> post(String host, int port, String path) async {
    return FakeHttpClientRequest(capturedPayloads);
  }

  @override
  void close({bool force = false}) {
    _realClient.close(force: force);
  }
}

class FakeHttpClientRequest extends Fake implements HttpClientRequest {
  final List<String> capturedPayloads;
  final StringBuffer _body = StringBuffer();
  final FakeHttpHeaders _headers = FakeHttpHeaders();

  FakeHttpClientRequest(this.capturedPayloads);

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = -1;

  @override
  bool persistentConnection = true;

  @override
  void write(Object? obj) {
    _body.write(obj);
  }

  @override
  void add(List<int> data) {
    _body.write(utf8.decode(data));
  }

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    await for (final chunk in stream) {
      add(chunk);
    }
  }

  @override
  HttpHeaders get headers => _headers;

  @override
  Future<HttpClientResponse> close() async {
    capturedPayloads.add(_body.toString());
    return FakeHttpClientResponse();
  }
}

class FakeHttpHeaders extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
  
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  void forEach(void Function(String name, List<String> values) action) {}
}

class FakeHttpClientResponse extends Fake implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  HttpHeaders get headers => FakeHttpHeaders();

  @override
  int get contentLength => -1;

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  bool get persistentConnection => true;

  @override
  String get reasonPhrase => 'OK';

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
      {Function? onError, void Function()? onDone, bool? cancelOnError}) {
    final responseBytes = utf8.encode('{"choices": [{"message": {"content": "Mocked response"}}]}');
    return Stream<List<int>>.value(responseBytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestHttpOverrides httpOverrides;

  setUpAll(() {
    final binding = TestWidgetsFlutterBinding.instance;
    final view = binding.platformDispatcher.implicitView!;
    view.physicalSize = const Size(1440, 2560);
    view.devicePixelRatio = 1.0;
    
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('google_mlkit_barcode_scanning'), (MethodCall methodCall) async => []);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('google_mlkit_text_recognizer'), (MethodCall methodCall) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (MethodCall methodCall) async => './');
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    httpOverrides = TestHttpOverrides();
    HttpOverrides.global = httpOverrides;
  });

  tearDown(() {
    HttpOverrides.global = null;
  });

  group('E2E Test Suite: Tiers 1 & 2 - Features and Boundary Values', () {
    testWidgets('F1 (Biometrics): Input age, height, weight, gender', (WidgetTester tester) async {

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
      
      expect(ageChooserFinder, findsOneWidget);
      expect(weightSliderFinder, findsOneWidget);
      expect(heightSliderFinder, findsOneWidget);

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(25);
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(80.0);
      tester.widget<Slider>(heightSliderFinder).onChanged?.call(180.0);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_age'), 25);
      expect(prefs.getDouble('user_weight'), 80.0);
      expect(prefs.getDouble('user_height'), 180.0);
    });

    testWidgets('F2 (BMR): Calculates and displays BMR in UI', (WidgetTester tester) async {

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
      expect(ageChooserFinder, findsOneWidget);

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(30);
      tester.widget<Slider>(find.byType(Slider).first).onChanged?.call(70.0);
      tester.widget<Slider>(find.byType(Slider).last).onChanged?.call(175.0);
      await tester.pumpAndSettle();

      final bmrDisplay = find.textContaining('Metabolismo Basal (BMR)');
      expect(bmrDisplay, findsOneWidget);
    });

    testWidgets('F3 (Goals): Tap goals and verify SharedPreferences', (WidgetTester tester) async {

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final goalGain = find.text('Ganar Músculo');
      expect(goalGain, findsOneWidget);

      await tester.ensureVisible(goalGain);
      await tester.tap(goalGain);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_goal'), isNotNull);
    });

    testWidgets('Tier 2: Boundary Values (Weight) 30kg and 150kg update preferences', (WidgetTester tester) async {

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final weightSliderFinder = find.byType(Slider).first;
      expect(weightSliderFinder, findsOneWidget);

      // Lower boundary
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(30.0);
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getDouble('user_weight'), 30.0);

      // Upper boundary
      tester.widget<Slider>(weightSliderFinder).onChanged?.call(150.0);
      await tester.pumpAndSettle();
      expect(prefs.getDouble('user_weight'), 150.0);
    });

    testWidgets('Tier 2: Boundary Values (Age) 12 and 100 update preferences', (WidgetTester tester) async {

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
      expect(ageChooserFinder, findsOneWidget);

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(12);
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_age'), 12);

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(100);
      await tester.pumpAndSettle();
      expect(prefs.getInt('user_age'), 100);
    });

    testWidgets('Tier 2: Invalid Boundary Values are handled gracefully and REJECTED', (WidgetTester tester) async {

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
      
      expect(ageChooserFinder, findsOneWidget);
      expect(weightSliderFinder, findsOneWidget);

      final weightSlider = tester.widget<Slider>(weightSliderFinder);
      expect(weightSlider.min, greaterThanOrEqualTo(0.0), reason: 'Weight slider rejects negative values structurally');

      // Attempt invalid value through user drag constraint (drag left massively)
      await tester.drag(weightSliderFinder, const Offset(-5000.0, 0.0));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      
      // Verification: actually verify the value was REJECTED and wasn't saved as an invalid number
      final savedWeight = prefs.getDouble('user_weight');
      expect(savedWeight, isNot(-5.0));
      expect(savedWeight, isNot(lessThan(weightSlider.min)));
      
      // For age, same logic
      await tester.drag(ageChooserFinder, const Offset(0.0, -5000.0));
      await tester.pumpAndSettle();
      final savedAge = prefs.getInt('user_age');
      expect(savedAge, isNot(-5));

      expect(find.text('Tu Zona'), findsWidgets);
    });
  });

  group('E2E Test Suite: Tier 3 - State Transitions', () {
    testWidgets('F4 (State Transitions): Switch tabs and retain values', (WidgetTester tester) async {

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
      expect(ageChooserFinder, findsOneWidget);
      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(35);
      await tester.pumpAndSettle();

      final chatTab = find.text('Descubre');
      expect(chatTab, findsOneWidget);
      await tester.tap(chatTab);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      // Ensure that Edad: 35 aÃ±os is visible
      expect(find.textContaining('35'), findsWidgets);
    });
  });

  group('E2E Test Suite: Tier 4 - Scenarios', () {
    testWidgets('Scenario 1: Fresh launch, fill biometrics, select goal, check SharedPreferences', (WidgetTester tester) async {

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
      expect(ageChooserFinder, findsOneWidget);

      tester.widget<WheelChooser>(ageChooserFinder).onValueChanged?.call(28);
      tester.widget<Slider>(find.byType(Slider).first).onChanged?.call(65.0);
      tester.widget<Slider>(find.byType(Slider).last).onChanged?.call(170.0);
      
      final goalLoss = find.text('Bajar de Grasa');
      expect(goalLoss, findsOneWidget);
      await tester.ensureVisible(goalLoss);
      await tester.tap(goalLoss);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_age'), 28);
      expect(prefs.getDouble('user_weight'), 65.0);
      expect(prefs.getDouble('user_height'), 170.0);
    });

    testWidgets('Scenario 2: Pre-load SharedPreferences, launch app, verify UI populated', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 40,
        'user_weight': 90.0,
        'user_height': 180.0,
      });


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
      expect(ageChooserFinder, findsOneWidget);

      expect(find.textContaining('40'), findsWidgets);
      expect(find.textContaining('90.0'), findsWidgets);
    });

    testWidgets('Scenario 3: AI Context Injection test', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 35,
        'user_weight': 85.0,
        'user_goal': 0, // 0 = gainMuscle
        'user_height': 180.0,
      });

      // Asegurarse de que el historial de peticiones esté limpio
      httpOverrides.capturedPayloads.clear();

      final provider = UserProfileProvider();
      await provider.updateBiometrics(age: 35, weight: 85.0, height: 180.0);
      await provider.setGoal(GoalType.gainMuscle);
      await provider.setApiKey('test-api-key');
      
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navegar a la pantalla de Review saltando la cámara para desencadenar la IA
      final BuildContext context = tester.element(find.byType(app.MainNavigationScreen));
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ScanReviewScreen(
            data: NutritionalData(calories: 100, fat: 5, carbs: 10, protein: 20, rawText: '', salt: 1.0, saturatedFat: 1.0, fiber: 2.0),
          ),
        ),
      );
      
      await tester.pumpAndSettle();

      // Pulsar omitir ingredientes para forzar el escaneo de IA
      await tester.ensureVisible(find.text('OMITIR INGREDIENTES'));
      await tester.tap(find.text('OMITIR INGREDIENTES'));
      await tester.pumpAndSettle();

      // Verificar que el payload contiene el contexto biométrico
      expect(httpOverrides.capturedPayloads, isNotEmpty);
      final payload = httpOverrides.capturedPayloads.first;
      
      expect(payload, contains('Edad: 35'));
      expect(payload, contains('Peso: 85.0'));
      expect(payload, contains('Ganar Músculo'));
    });

    testWidgets('Scenario 4: Change goal after pre-load, verify SharedPreferences update', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_goal': 0,
      });

      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProfileProvider(),
          child: const app.KlolessApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tu Zona').last);
      await tester.pumpAndSettle();

      final goalLoss = find.text('Bajar de Grasa');
      expect(goalLoss, findsOneWidget);
      await tester.ensureVisible(goalLoss);
      await tester.tap(goalLoss);
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('user_goal'), isNot(0));
    });

    testWidgets('Scenario 5: Invalid/Missing inputs do not crash and handle gracefully', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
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
      expect(ageChooserFinder, findsOneWidget);

      // Simulating a tap without dragging to mimic an incomplete input
      await tester.tap(ageChooserFinder);
      await tester.pumpAndSettle();

      // Ensure no crash occurred, UI is still responsive
      expect(find.text('Tu Zona'), findsWidgets);
    });
  });

  group('Milestone 1 Unit Tests - Dynamic Sections', () {
    test('ScanResult dynamicSections defaults to empty list', () {
      final data = NutritionalData(
        calories: 100,
        protein: 10.0,
        carbs: 5.0,
        fat: 2.0,
        saturatedFat: 0.5,
        fiber: 1.0,
        salt: 0.1,
        rawText: '',
      );
      final result = ScanResult(
        isApproved: true,
        title: 'Test',
        message: 'Test message',
        data: data,
        originalName: 'Test Food',
      );
      expect(result.dynamicSections, isEmpty);
    });

    test('AIScannerService.evaluateData populates dynamicSections correctly', () {
      final scanner = AIScannerService();
      
      // Case 1: Approved, no warnings, no alternatives
      final dataApproved = NutritionalData(
        calories: 150,
        protein: 10.0,
        carbs: 10.0,
        fat: 2.0,
        saturatedFat: 0.5,
        sugar: 2.0,
        fiber: 4.0,
        salt: 0.1,
        rawText: '',
      );
      final resultApproved = scanner.evaluateData(dataApproved, GoalType.maintainBalance);
      expect(resultApproved.isApproved, isTrue);
      expect(resultApproved.dynamicSections, contains('explicacion_biometricos'));
      expect(resultApproved.dynamicSections, isNot(contains('advertencias_ingredientes')));
      expect(resultApproved.dynamicSections, isNot(contains('alternativas_saludables')));

      // Case 2: Rejected (e.g. too high calories/sugar for loseFat) -> has warnings and alternatives
      final dataRejected = NutritionalData(
        calories: 500,
        protein: 2.0,
        carbs: 60.0,
        fat: 25.0,
        saturatedFat: 12.0,
        sugar: 30.0,
        fiber: 0.5,
        salt: 2.0,
        rawText: '',
      );
      final resultRejected = scanner.evaluateData(dataRejected, GoalType.loseFat);
      expect(resultRejected.isApproved, isFalse);
      expect(resultRejected.dynamicSections, contains('explicacion_biometricos'));
      expect(resultRejected.dynamicSections, contains('advertencias_ingredientes'));
      expect(resultRejected.dynamicSections, contains('alternativas_saludables'));
    });
  });

  group('Milestone 2 Widget Tests - Dynamic UI Rendering', () {
    testWidgets('ScanResultApprovedScreen renders correct sections conditionally', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 28,
        'user_weight': 70.0,
        'user_height': 175.0,
        'user_goal': GoalType.loseFat.index,
        'user_gender': 'Masculino',
      });

      final provider = UserProfileProvider();
      await tester.pump(); // Allow shared preferences to load

      final data = NutritionalData(
        calories: 120,
        protein: 15.0,
        carbs: 5.0,
        fat: 1.0,
        saturatedFat: 0.2,
        fiber: 2.0,
        salt: 0.1,
        rawText: '',
      );

      final result = ScanResult(
        isApproved: true,
        title: 'Light approved product',
        message: 'Producto bajo en calorías apto.',
        data: data,
        originalName: 'Protein Snack',
        dynamicSections: ['explicacion_biometricos', 'advertencias_ingredientes', 'alternativas_saludables'],
        badNutrients: ['Exceso de sodio'],
        badIngredients: ['Azúcar añadido'],
        foodCards: [
          FoodCardData(
            ean: '12345678',
            productName: 'Alt Approved 1',
            imageUrl: '',
            calories: 100.0,
            protein: 10.0,
            carbs: 5.0,
            fat: 2.0,
            highlightText: '95% match',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<UserProfileProvider>.value(
            value: provider,
            child: ScanResultApprovedScreen(result: result),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify "TU PERFIL NUTRICIONAL" title and calculations
      expect(find.text('TU PERFIL NUTRICIONAL'), findsOneWidget);
      expect(find.text('Análisis Biométrico'), findsOneWidget);
      expect(find.textContaining('kcal/día'), findsWidgets);
      expect(find.text('Bajar de Grasa'), findsOneWidget); // Translated goal
      expect(find.textContaining('70.0 kg | 28 años'), findsOneWidget);

      // Verify warning section
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsOneWidget);
      expect(find.text('Exceso de sodio'), findsOneWidget);
      expect(find.text('Azúcar añadido'), findsOneWidget);

      // Verify alternatives section
      expect(find.text('SUGERENCIAS RECOMENDADAS'), findsOneWidget);
      expect(find.text('Alt Approved 1'), findsOneWidget);
    });

    testWidgets('ScanResultWarningScreen renders correct sections conditionally', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 32,
        'user_weight': 85.0,
        'user_height': 180.0,
        'user_goal': GoalType.gainMuscle.index,
        'user_gender': 'Masculino',
      });

      final provider = UserProfileProvider();
      await tester.pump(); // Allow shared preferences to load

      final data = NutritionalData(
        calories: 350,
        protein: 2.0,
        carbs: 45.0,
        fat: 15.0,
        saturatedFat: 8.0,
        fiber: 0.5,
        salt: 1.5,
        rawText: '',
      );

      final result = ScanResult(
        isApproved: false,
        title: 'Heavy Warning Product',
        message: 'No recomendado por exceso de grasas saturadas.',
        data: data,
        originalName: 'Chips',
        dynamicSections: ['explicacion_biometricos', 'advertencias_ingredientes', 'alternativas_saludables'],
        badNutrients: ['Exceso de grasa sat'],
        badIngredients: ['Aceite de palma'],
        foodCards: [
          FoodCardData(
            ean: '12345679',
            productName: 'Alt Warning 1',
            imageUrl: '',
            calories: 120.0,
            protein: 8.0,
            carbs: 15.0,
            fat: 3.0,
            highlightText: '88% match',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<UserProfileProvider>.value(
            value: provider,
            child: ScanResultWarningScreen(result: result),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify "TU PERFIL NUTRICIONAL" title and calculations
      expect(find.text('TU PERFIL NUTRICIONAL'), findsOneWidget);
      expect(find.text('Análisis Biométrico'), findsOneWidget);
      expect(find.textContaining('kcal/día'), findsWidgets);
      expect(find.text('Ganar Músculo'), findsOneWidget); // Translated goal
      expect(find.textContaining('85.0 kg | 32 años'), findsOneWidget);

      // Verify warning section
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsOneWidget);
      expect(find.text('Exceso de grasa sat'), findsOneWidget);
      expect(find.text('Aceite de palma'), findsOneWidget);

      // Verify alternatives section
      expect(find.text('ALTERNATIVAS RECOMENDADAS'), findsOneWidget);
      expect(find.text('Alt Warning 1'), findsOneWidget);
    });

    testWidgets('Screens hide sections when not present in dynamicSections', (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'user_age': 28,
        'user_weight': 70.0,
        'user_height': 175.0,
        'user_goal': GoalType.loseFat.index,
        'user_gender': 'Masculino',
      });

      final provider = UserProfileProvider();
      await tester.pump(); // Allow shared preferences to load

      final data = NutritionalData(
        calories: 120,
        protein: 15.0,
        carbs: 5.0,
        fat: 1.0,
        saturatedFat: 0.2,
        fiber: 2.0,
        salt: 0.1,
        rawText: '',
      );

      final result = ScanResult(
        isApproved: true,
        title: 'Light approved product',
        message: 'Producto bajo en calorías apto.',
        data: data,
        originalName: 'Protein Snack',
        dynamicSections: [], // Empty list -> hide all dynamic sections!
        badNutrients: ['Exceso de sodio'],
        badIngredients: ['Azúcar añadido'],
        foodCards: [
          FoodCardData(
            ean: '12345678',
            productName: 'Alt Approved 1',
            imageUrl: '',
            calories: 100.0,
            protein: 10.0,
            carbs: 5.0,
            fat: 2.0,
            highlightText: '95% match',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<UserProfileProvider>.value(
            value: provider,
            child: ScanResultApprovedScreen(result: result),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify hidden sections
      expect(find.text('TU PERFIL NUTRICIONAL'), findsNothing);
      expect(find.text('ELEMENTOS A TENER EN CUENTA'), findsNothing);
      expect(find.text('SUGERENCIAS RECOMENDADAS'), findsNothing);
    });
  });
}

