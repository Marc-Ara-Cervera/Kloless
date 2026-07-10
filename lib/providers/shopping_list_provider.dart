import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping_list_item.dart';

class ShoppingListProvider extends ChangeNotifier {
  List<ShoppingListItem> _items = [];
  bool _isLoading = true;

  List<ShoppingListItem> get items => _items;
  bool get isLoading => _isLoading;

  ShoppingListProvider() {
    _loadItems();
  }

  Future<void> _loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String? itemsJson = prefs.getString('shopping_list_items');
    
    if (itemsJson != null && itemsJson.isNotEmpty) {
      try {
        final List<dynamic> decodedList = json.decode(itemsJson);
        _items = decodedList.map((item) => ShoppingListItem.fromMap(item)).toList();
      } catch (e) {
        debugPrint('Error loading shopping list: $e');
        _items = [];
      }
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    final String itemsJson = json.encode(_items.map((e) => e.toMap()).toList());
    await prefs.setString('shopping_list_items', itemsJson);
  }

  Future<void> addItem(ShoppingListItem item) async {
    _items.insert(0, item);
    notifyListeners();
    await _saveItems();
  }

  Future<void> removeItem(String id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
    await _saveItems();
  }

  Future<void> togglePurchased(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].isPurchased = !_items[index].isPurchased;
      notifyListeners();
      await _saveItems();
    }
  }

  Future<void> clearAll() async {
    _items.clear();
    notifyListeners();
    await _saveItems();
  }

  Future<void> clearPurchased() async {
    _items.removeWhere((item) => item.isPurchased);
    notifyListeners();
    await _saveItems();
  }
}
