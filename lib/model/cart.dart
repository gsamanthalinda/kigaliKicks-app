import 'dart:collection';
import 'package:flutter/material.dart';
import 'cart_item.dart';
import 'product.dart';
import 'order.dart';

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];
  final List<Order> _orders = [];

  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items);

  UnmodifiableListView<Order> get orders => UnmodifiableListView(_orders);

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.fold(0, (sum, item) => sum + item.itemTotal());

  void addItem(Product product) {
    final existingIndex = _items.indexWhere((item) => item.product.name == product.name);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeItem(String productName) {
    _items.removeWhere((item) => item.product.name == productName);
    notifyListeners();
  }

  void increment(String productName) {
    final index = _items.indexWhere((item) => item.product.name == productName);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrement(String productName) {
    final index = _items.indexWhere((item) => item.product.name == productName);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void loadDummyItems(List<Product> products) {
    _items.addAll([
      CartItem(product: products[0], quantity: 2),
      CartItem(product: products[1], quantity: 1),
      CartItem(product: products[2], quantity: 3),
    ]);
    notifyListeners();
  }

  void checkout() {
    if (_items.isEmpty) return;
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      items: List.from(_items),
      total: totalAmount,
      date: DateTime.now(),
    );
    _orders.insert(0, order);
    _items.clear();
    notifyListeners();
  }
}
