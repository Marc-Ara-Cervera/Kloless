import 'package:flutter/material.dart';
import '../screens/food_details_screen.dart';

class FoodDetailsManager {
  /// Abre la pantalla de detalles de un alimento a partir de su EAN.
  static void show(BuildContext context, String ean) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FoodDetailsScreen(ean: ean),
      ),
    );
  }
}
