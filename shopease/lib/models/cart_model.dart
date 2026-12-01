import 'package:flutter/material.dart';
import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
}

class BookedOrder {
  final String orderId;
  final List<CartItem> items;
  final double total;
  final DateTime date;
  BookedOrder(
      {required this.orderId,
      required this.items,
      required this.total,
      required this.date});
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];
  final List<BookedOrder> _bookedOrders = [];
  List<CartItem> get items => _items;
  List<BookedOrder> get bookedOrders => _bookedOrders;
  int get count => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _items.fold(0, (sum, item) => sum + (item.product.price * item.quantity));

  void add(Product product) {
    final index = _items.indexWhere((e) => e.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.removeWhere((e) => e.product.id == productId);
    notifyListeners();
  }

  void bookOrder() {
    if (_items.isEmpty) return;
    final order = BookedOrder(
        orderId:
            "ORD${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}",
        items: List.from(_items),
        total: totalPrice,
        date: DateTime.now());
    _bookedOrders.insert(0, order);
    _items.clear();
    notifyListeners();
  }
}
