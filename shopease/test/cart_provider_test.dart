import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopease_luxe/models/product.dart';
import 'package:shopease_luxe/providers/cart_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CartProvider cart;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    cart = CartProvider();
    await cart.loadData();
  });

  test('quantity, percentage coupon, and shipping calculate correctly', () {
    final product = ProductList.all.first;
    cart.add(product, variant: 'Size: M • Color: Blue', quantity: 2);

    expect(cart.count, 2);
    expect(cart.subtotal, product.price * 2);
    expect(cart.applyCoupon(' save10 '), 'SAVE10 applied successfully.');
    expect(cart.couponDiscount, product.price * 2 * 0.1);
    expect(
      cart.payableAmount,
      product.price * 2 * 0.9 + CartProvider.standardDeliveryCharge,
    );

    cart.removeCoupon();
    expect(cart.couponCode, isNull);
    expect(cart.couponDiscount, 0);
  });

  test('coupon validation, first-order offer, and free shipping work', () {
    cart.add(ProductList.all.first);

    expect(cart.applyCoupon('not-a-coupon'), contains('Invalid'));
    expect(cart.applyCoupon('FIRST50'), 'FIRST50 applied successfully.');
    expect(cart.couponDiscount, 50);
    expect(cart.applyCoupon('FREESHIP'), 'FREESHIP applied successfully.');
    expect(cart.deliveryCharge, 0);
  });

  test('cart selections and applied coupon survive reload', () async {
    final product = ProductList.all.first;
    cart.add(product, variant: 'Size: M • Color: Blue', quantity: 3);
    cart.applyCoupon('SAVE20');
    await cart.save();

    final restoredCart = CartProvider();
    await restoredCart.loadData();

    expect(restoredCart.count, 3);
    expect(restoredCart.cart.single.variant, 'Size: M • Color: Blue');
    expect(restoredCart.couponCode, 'SAVE20');
    expect(restoredCart.payableAmount, cart.payableAmount);
  });

  test('order saves options, totals, and customer details and clears cart',
      () async {
    final product = ProductList.all.first;
    cart.add(product, variant: 'Size: M • Color: Blue', quantity: 2);
    cart.applyCoupon('SAVE20');
    final customer = <String, String>{
      'name': 'Test Customer',
      'phone': '1234567890',
      'address': '1 Test Street',
      'city': 'Test City',
      'state': 'Test State',
      'pin': '123456',
      'payment': 'Cash on Delivery',
    };

    final order = await cart.bookOrder(customer);

    expect(order.items.single.qty, 2);
    expect(order.items.single.variant, 'Size: M • Color: Blue');
    expect(order.subtotal, product.price * 2);
    expect(order.discount, product.price * 2 * 0.2);
    expect(order.delivery, CartProvider.standardDeliveryCharge);
    expect(order.customer['state'], 'Test State');
    expect(cart.cart, isEmpty);
    expect(cart.couponCode, isNull);

    final restoredCart = CartProvider();
    await restoredCart.loadData();
    expect(restoredCart.bookings.single.id, order.id);
    expect(restoredCart.bookings.single.items.single.variant,
        'Size: M • Color: Blue');
    expect(restoredCart.bookings.single.total, order.total);
    restoredCart.add(product);
    expect(restoredCart.applyCoupon('FIRST50'), contains('first order'));
  });
}
