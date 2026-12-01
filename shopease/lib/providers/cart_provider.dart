import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  static const double standardDeliveryCharge = 49;

  final List<CartItem> cart = [];
  final List<Booking> bookings = [];
  String? couponCode;
  Future<void> _saveQueue = Future<void>.value();

  int get count => cart.fold(0, (sum, item) => sum + item.qty);
  double get subtotal =>
      cart.fold(0, (sum, item) => sum + item.product.price * item.qty);
  double get total => subtotal;

  double get couponDiscount {
    switch (couponCode) {
      case 'SAVE10':
        return subtotal * 0.10;
      case 'SAVE20':
        return subtotal * 0.20;
      case 'FIRST50':
        return bookings.isEmpty ? (subtotal < 50 ? subtotal : 50) : 0;
      default:
        return 0;
    }
  }

  double get deliveryCharge {
    if (cart.isEmpty || couponCode == 'FREESHIP') return 0;
    return standardDeliveryCharge;
  }

  double get payableAmount =>
      (subtotal - couponDiscount).clamp(0, double.infinity).toDouble() +
      deliveryCharge;

  void add(Product product,
      {String? variant, int quantity = 1}) {
    if (quantity < 1) {
      throw ArgumentError.value(quantity, 'quantity', 'Must be at least 1');
    }
    final index = cart.indexWhere(
        (item) => item.product.id == product.id && item.variant == variant);
    if (index >= 0) {
      cart[index].qty += quantity;
    } else {
      cart.add(CartItem(product: product, variant: variant, qty: quantity));
    }
    _persistAndNotify();
  }

  void inc(int index) {
    cart[index].qty++;
    _persistAndNotify();
  }

  void dec(int index) {
    if (cart[index].qty > 1) {
      cart[index].qty--;
    } else {
      cart.removeAt(index);
    }
    if (cart.isEmpty) couponCode = null;
    _persistAndNotify();
  }

  void removeAt(int index) {
    cart.removeAt(index);
    if (cart.isEmpty) couponCode = null;
    _persistAndNotify();
  }

  String applyCoupon(String input) {
    final code = input.trim().toUpperCase();
    if (cart.isEmpty) return 'Add items to your cart before applying a coupon.';
    if (!const {'SAVE10', 'SAVE20', 'FIRST50', 'FREESHIP'}.contains(code)) {
      return 'Invalid coupon code. Please check and try again.';
    }
    if (code == 'FIRST50' && bookings.isNotEmpty) {
      return 'FIRST50 is available only on your first order.';
    }
    couponCode = code;
    _persistAndNotify();
    return '$code applied successfully.';
  }

  void removeCoupon() {
    if (couponCode == null) return;
    couponCode = null;
    _persistAndNotify();
  }

  Future<Booking> bookOrder(Map<String, String> customer) async {
    if (cart.isEmpty) {
      throw StateError('Cannot place an order with an empty cart.');
    }
    final orderSubtotal = subtotal;
    final orderDiscount = couponDiscount;
    final orderDelivery = deliveryCharge;
    final orderCoupon = couponCode;
    final order = Booking(
      id: 'SE${DateTime.now().microsecondsSinceEpoch}',
      items: cart
          .map((item) => CartItem(
                product: item.product,
                variant: item.variant,
                qty: item.qty,
              ))
          .toList(),
      subtotal: orderSubtotal,
      discount: orderDiscount,
      delivery: orderDelivery,
      total: (orderSubtotal - orderDiscount).clamp(0, double.infinity) +
          orderDelivery,
      date: DateTime.now().toIso8601String().substring(0, 16),
      customer: Map<String, String>.from(customer),
      couponCode: orderCoupon,
      paymentMethod: 'Cash on Delivery',
    );
    bookings.insert(0, order);
    final previousItems = List<CartItem>.from(cart);
    cart.clear();
    couponCode = null;
    try {
      await save();
    } catch (_) {
      bookings.removeAt(0);
      cart.addAll(previousItems);
      couponCode = orderCoupon;
      notifyListeners();
      rethrow;
    }
    notifyListeners();
    return order;
  }

  void cancelBooking(int index) {
    bookings[index].status = 'Cancelled';
    _persistAndNotify();
  }

  Future<void> save() async {
    final cartJson = jsonEncode(cart.map(_encodeItem).toList());
    final bookingsJson = jsonEncode(bookings.map(_encodeBooking).toList());
    final savedCoupon = couponCode;
    final operation = _saveQueue.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final cartSaved = await preferences.setString('cart', cartJson);
      final bookingsSaved =
          await preferences.setString('bookings', bookingsJson);
      final couponSaved = savedCoupon == null
          ? await preferences.remove('couponCode')
          : await preferences.setString('couponCode', savedCoupon);
      if (!cartSaved || !bookingsSaved || !couponSaved) {
        throw StateError('Could not save shopping data to device storage.');
      }
    });
    _saveQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {
        FlutterError.reportError(FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'shopping cart persistence',
          context: ErrorDescription('while saving the cart and orders'),
        ));
      },
    );
    return operation;
  }

  Future<void> loadData() async {
    final preferences = await SharedPreferences.getInstance();
    final cartJson = preferences.getString('cart');
    final bookingsJson = preferences.getString('bookings');
    final savedCoupon = preferences.getString('couponCode');

    cart
      ..clear()
      ..addAll(cartJson == null
          ? <CartItem>[]
          : (jsonDecode(cartJson) as List<dynamic>)
              .map((item) => _decodeItem(item as Map<String, dynamic>)));

    bookings
      ..clear()
      ..addAll(bookingsJson == null
          ? <Booking>[]
          : (jsonDecode(bookingsJson) as List<dynamic>)
              .map((booking) =>
                  _decodeBooking(booking as Map<String, dynamic>)));

    couponCode = savedCoupon;
    if (couponCode == 'FIRST50' && bookings.isNotEmpty) {
      couponCode = null;
      await preferences.remove('couponCode');
    }
    notifyListeners();
  }

  void _persistAndNotify() {
    unawaited(save());
    notifyListeners();
  }

  Map<String, Object?> _encodeItem(CartItem item) => {
        'id': item.product.id,
        'qty': item.qty,
        'variant': item.variant,
      };

  Map<String, Object?> _encodeBooking(Booking booking) => {
        'id': booking.id,
        'items': booking.items.map(_encodeItem).toList(),
        'subtotal': booking.subtotal,
        'discount': booking.discount,
        'delivery': booking.delivery,
        'total': booking.total,
        'date': booking.date,
        'customer': booking.customer,
        'couponCode': booking.couponCode,
        'paymentMethod': booking.paymentMethod,
        'status': booking.status,
      };

  CartItem _decodeItem(Map<String, dynamic> json) {
    final product = ProductList.all.firstWhere(
      (product) => product.id == json['id'],
      orElse: () => throw FormatException(
          'Saved cart refers to unknown product "${json['id']}".'),
    );
    return CartItem(
      product: product,
      qty: (json['qty'] as num?)?.toInt() ?? 1,
      variant: json['variant'] as String?,
    );
  }

  Booking _decodeBooking(Map<String, dynamic> json) {
    final items = (json['items'] as List<dynamic>)
        .map((item) => _decodeItem(item as Map<String, dynamic>))
        .toList();
    final total = (json['total'] as num).toDouble();
    final discount = (json['discount'] as num?)?.toDouble() ?? 0;
    final delivery = (json['delivery'] as num?)?.toDouble() ?? 0;
    return Booking(
      id: json['id'] as String,
      items: items,
      subtotal: (json['subtotal'] as num?)?.toDouble() ??
          total + discount - delivery,
      discount: discount,
      delivery: delivery,
      total: total,
      date: json['date'] as String,
      customer: Map<String, String>.from(json['customer'] as Map),
      couponCode: json['couponCode'] as String?,
      paymentMethod: json['paymentMethod'] as String? ?? 'Cash on Delivery',
      status: json['status'] as String? ?? 'Confirmed',
    );
  }
}
