import 'package:flutter/material.dart';

class CartProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _items = [];

  List<Map<String, dynamic>> get items => _items;

  double get totalPrice {
    double total = 0.0;
    for (var item in _items) {
      total += (double.tryParse(item['price'].toString()) ?? 0.0) * (item['quantity'] ?? 1);
    }
    return total;
  }

  void addToCart(Map<String, dynamic> food) {
    int index = _items.indexWhere((item) => item['id'] == food['id']);
    if (index >= 0) {
      _items[index]['quantity'] = (_items[index]['quantity'] ?? 1) + 1;
    } else {
      _items.add({
        ...food,
        'quantity': 1,
      });
    }
    notifyListeners();
  }

  void removeFromCart(int id) {
    _items.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void updateQuantity(int id, int delta) {
    int index = _items.indexWhere((item) => item['id'] == id);
    if (index >= 0) {
      _items[index]['quantity'] = (_items[index]['quantity'] ?? 1) + delta;
      if (_items[index]['quantity'] <= 0) {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
