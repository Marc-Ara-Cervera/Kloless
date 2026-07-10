import 'dart:convert';

class ShoppingListItem {
  final String id;
  final String productName;
  final int calories;
  final bool isApproved;
  final DateTime addedAt;
  final String? ean;
  bool isPurchased;

  ShoppingListItem({
    required this.id,
    required this.productName,
    required this.calories,
    required this.isApproved,
    required this.addedAt,
    this.ean,
    this.isPurchased = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productName': productName,
      'calories': calories,
      'isApproved': isApproved,
      'addedAt': addedAt.toIso8601String(),
      'ean': ean,
      'isPurchased': isPurchased,
    };
  }

  factory ShoppingListItem.fromMap(Map<String, dynamic> map) {
    return ShoppingListItem(
      id: map['id'] ?? '',
      productName: map['productName'] ?? 'Producto Desconocido',
      calories: map['calories']?.toInt() ?? 0,
      isApproved: map['isApproved'] ?? false,
      addedAt: map['addedAt'] != null ? DateTime.parse(map['addedAt']) : DateTime.now(),
      ean: map['ean'],
      isPurchased: map['isPurchased'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory ShoppingListItem.fromJson(String source) => ShoppingListItem.fromMap(json.decode(source));

  ShoppingListItem copyWith({
    String? id,
    String? productName,
    int? calories,
    bool? isApproved,
    DateTime? addedAt,
    String? ean,
    bool? isPurchased,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      calories: calories ?? this.calories,
      isApproved: isApproved ?? this.isApproved,
      addedAt: addedAt ?? this.addedAt,
      ean: ean ?? this.ean,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }
}
