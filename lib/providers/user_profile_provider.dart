import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum GoalType {
  gainMuscle,
  loseFat,
  maintainBalance,
  volume,
  definition,
  sportsPerformance,
  generalHealth,
}

/// Longitud de las respuestas del nutricionista IA
enum ResponseLength {
  concise,  // Breve y al grano (1-2 frases)
  balanced, // Equilibrado (2-4 frases, por defecto)
  detailed, // Detallado y explicativo (5+ frases)
}

/// Tono de comunicación del nutricionista IA
enum CommunicationTone {
  formal,   // Lenguaje técnico y profesional
  informal, // Lenguaje cercano y coloquial (por defecto)
}

/// Estilo de entrega del consejo
enum CommunicationStyle {
  warm,   // Empático, con analogías y motivación (por defecto)
  direct, // Directo al dato, sin rodeos ni analogías
}

class RecommendedFood {
  final String title;
  final String description;
  final List<String> tags;
  final String imageUrl; // Mock image or color
  final IconData icon;

  RecommendedFood({
    required this.title,
    required this.description,
    required this.tags,
    required this.imageUrl,
    required this.icon,
  });
}

class UserProfileProvider extends ChangeNotifier {
  GoalType _currentGoal = GoalType.maintainBalance;
  String _preferredSupermarket = 'Ninguno';
  List<String> _allergies = [];
  bool _isLoading = true;

  int _age = 30;
  double _weight = 70.0;
  double _height = 170.0;
  String _gender = 'Masculino';
  double _bmr = 0.0;

  // API Key de DeepSeek (la introduce el usuario en ajustes)
  String _apiKey = '';

  // Personalidad del nutricionista IA
  ResponseLength _responseLength = ResponseLength.balanced;
  CommunicationTone _communicationTone = CommunicationTone.informal;
  CommunicationStyle _communicationStyle = CommunicationStyle.warm;

  GoalType get currentGoal => _currentGoal;
  String get preferredSupermarket => _preferredSupermarket;
  List<String> get allergies => _allergies;
  bool get isLoading => _isLoading;

  int get age => _age;
  double get weight => _weight;
  double get height => _height;
  String get gender => _gender;
  double get bmr => _bmr;
  String get apiKey => _apiKey;

  ResponseLength get responseLength => _responseLength;
  CommunicationTone get communicationTone => _communicationTone;
  CommunicationStyle get communicationStyle => _communicationStyle;

  UserProfileProvider() {
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final savedGoalIndex = prefs.getInt('user_goal');
    if (savedGoalIndex != null && savedGoalIndex >= 0 && savedGoalIndex < GoalType.values.length) {
      _currentGoal = GoalType.values[savedGoalIndex];
    }
    _preferredSupermarket = prefs.getString('user_supermarket') ?? 'Ninguno';
    _allergies = prefs.getStringList('user_allergies') ?? [];

    _age = prefs.getInt('user_age') ?? 30;
    _weight = prefs.getDouble('user_weight') ?? 70.0;
    _height = prefs.getDouble('user_height') ?? 170.0;
    _gender = prefs.getString('user_gender') ?? 'Masculino';
    _bmr = prefs.getDouble('user_bmr') ?? 0.0;

    _apiKey = prefs.getString('deepseek_api_key') ?? '';

    // Personalidad del nutricionista IA
    final savedResponseLength = prefs.getInt('ai_response_length');
    if (savedResponseLength != null && savedResponseLength < ResponseLength.values.length) {
      _responseLength = ResponseLength.values[savedResponseLength];
    }
    final savedTone = prefs.getInt('ai_communication_tone');
    if (savedTone != null && savedTone < CommunicationTone.values.length) {
      _communicationTone = CommunicationTone.values[savedTone];
    }
    final savedStyle = prefs.getInt('ai_communication_style');
    if (savedStyle != null && savedStyle < CommunicationStyle.values.length) {
      _communicationStyle = CommunicationStyle.values[savedStyle];
    }
    
    // Si el BMR es 0 (primera carga), lo calculamos
    if (_bmr == 0.0) {
      _calculateBmr();
    }
    
    _isLoading = false;
    notifyListeners();
  }

  void _calculateBmr() {
    if (_gender == 'Masculino' || _gender == 'Hombre') {
      _bmr = 10 * _weight + 6.25 * _height - 5 * _age + 5;
    } else {
      _bmr = 10 * _weight + 6.25 * _height - 5 * _age - 161;
    }
  }

  Future<void> updateBiometrics({int? age, double? weight, double? height, String? gender}) async {
    if (age != null) _age = age;
    if (weight != null) _weight = weight;
    if (height != null) _height = height;
    if (gender != null) _gender = gender;

    _calculateBmr();

    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_age', _age);
    await prefs.setDouble('user_weight', _weight);
    await prefs.setDouble('user_height', _height);
    await prefs.setString('user_gender', _gender);
    await prefs.setDouble('user_bmr', _bmr);
  }

  Future<void> setGoal(GoalType goal) async {
    _currentGoal = goal;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_goal', goal.index);
  }

  Future<void> setSupermarket(String supermarket) async {
    _preferredSupermarket = supermarket;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_supermarket', supermarket);
  }

  Future<void> toggleAllergy(String allergy) async {
    if (_allergies.contains(allergy)) {
      _allergies.remove(allergy);
    } else {
      _allergies.add(allergy);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('user_allergies', _allergies);
  }

  Future<void> setApiKey(String key) async {
    _apiKey = key;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('deepseek_api_key', key);
  }

  Future<void> setResponseLength(ResponseLength length) async {
    _responseLength = length;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ai_response_length', length.index);
  }

  Future<void> setCommunicationTone(CommunicationTone tone) async {
    _communicationTone = tone;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ai_communication_tone', tone.index);
  }

  Future<void> setCommunicationStyle(CommunicationStyle style) async {
    _communicationStyle = style;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ai_communication_style', style.index);
  }

  List<RecommendedFood> get recommendedFoods {
    switch (_currentGoal) {
      case GoalType.loseFat:
      case GoalType.definition:
        return [
          RecommendedFood(
            title: 'Sandía Fresca',
            description: 'Muy baja en calorías y altamente hidratante. Perfecta para saciar el hambre.',
            tags: ['Baja Caloría', 'Hidratante'],
            imageUrl: '',
            icon: Icons.water_drop,
          ),
          RecommendedFood(
            title: 'Ensalada de Pepino',
            description: 'Crujiente, refrescante y excelente para la digestión.',
            tags: ['Fibra', 'Ligero'],
            imageUrl: '',
            icon: Icons.grass,
          ),
        ];
      case GoalType.gainMuscle:
      case GoalType.volume:
        return [
          RecommendedFood(
            title: 'Pechuga de Pollo a la Plancha',
            description: 'Alta en proteínas para la construcción muscular con poca grasa.',
            tags: ['Alto en Proteína', 'Magro'],
            imageUrl: '',
            icon: Icons.fitness_center,
          ),
          RecommendedFood(
            title: 'Batido de Proteína y Avena',
            description: 'Carbohidratos complejos y proteína de rápida absorción.',
            tags: ['Energía', 'Recuperación'],
            imageUrl: '',
            icon: Icons.sports_gymnastics,
          ),
        ];
      case GoalType.maintainBalance:
      case GoalType.sportsPerformance:
      case GoalType.generalHealth:
        return [
          RecommendedFood(
            title: 'Bol de Quinoa y Salmón',
            description: 'Equilibrio perfecto de grasas saludables, carbohidratos y proteínas.',
            tags: ['Omega 3', 'Balanceado'],
            imageUrl: '',
            icon: Icons.set_meal,
          ),
          RecommendedFood(
            title: 'Aguacate en Tostada Integral',
            description: 'Grasas saludables que te mantienen lleno y con energía estable.',
            tags: ['Grasa Saludable', 'Energía'],
            imageUrl: '',
            icon: Icons.breakfast_dining,
          ),
        ];
    }
  }
}
