class NutritionalResult {
  final int score;
  final List<String> pros;
  final List<String> cons;
  final List<AdditiveWarning> additivesWarnings;
  final List<AlternativeRecommendation> recommendations;

  NutritionalResult({
    required this.score,
    required this.pros,
    required this.cons,
    required this.additivesWarnings,
    required this.recommendations,
  });

  factory NutritionalResult.fromJson(Map<String, dynamic> json) {
    return NutritionalResult(
      score: json['score'] ?? 0,
      pros: List<String>.from(json['pros'] ?? []),
      cons: List<String>.from(json['cons'] ?? []),
      additivesWarnings: (json['additives_warnings'] as List<dynamic>?)
              ?.map((e) => AdditiveWarning.fromJson(e))
              .toList() ??
          [],
      recommendations: (json['recommendations'] as List<dynamic>?)
              ?.map((e) => AlternativeRecommendation.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class AdditiveWarning {
  final String name;
  final String riskLevel; // 'low', 'medium', 'high'
  final String description;

  AdditiveWarning({required this.name, required this.riskLevel, required this.description});

  factory AdditiveWarning.fromJson(Map<String, dynamic> json) {
    return AdditiveWarning(
      name: json['name'] ?? '',
      riskLevel: json['risk_level'] ?? 'low',
      description: json['description'] ?? '',
    );
  }
}

class AlternativeRecommendation {
  final String productName;
  final String reason;

  AlternativeRecommendation({required this.productName, required this.reason});

  factory AlternativeRecommendation.fromJson(Map<String, dynamic> json) {
    return AlternativeRecommendation(
      productName: json['product_name'] ?? '',
      reason: json['reason'] ?? '',
    );
  }
}
