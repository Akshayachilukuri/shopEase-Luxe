import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/coupon_section.dart';
import '../widgets/product_image.dart';
import 'order_confirmation_screen.dart';

class BookingSummaryScreen extends StatefulWidget {
  final Map<String, String> customer;

  const BookingSummaryScreen({super.key, required this.customer});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  bool _placingOrder = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Review your order'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.cart.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Items',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...cart.cart.map((item) => Card(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: ProductImage(
                          product: item.product,
                          width: 48,
                          height: 52,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(item.product.title,
                          style: const TextStyle(fontSize: 13)),
                      subtitle: Text([
                        if (item.variant != null) item.variant!,
                        'Qty: ${item.qty}',
                      ].join(' · ')),
                      trailing: Text(
                          '₹${(item.product.price * item.qty).toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Delivery address',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(widget.customer['name'] ?? ''),
                      Text(widget.customer['phone'] ?? ''),
                      Text(widget.customer['address'] ?? ''),
                      Text(
                          '${widget.customer['city']}, ${widget.customer['state']} ${widget.customer['pin']}'),
                      const SizedBox(height: 8),
                      const Text('Payment: Cash on Delivery'),
                    ],
                  ),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CouponSection(),
                      const Divider(height: 24),
                      _priceRow('Subtotal', cart.subtotal),
                      _priceRow('Coupon discount', -cart.couponDiscount,
                          discount: true),
                      _priceRow(
                        cart.couponCode == 'FREESHIP'
                            ? 'Delivery (free)'
                            : 'Delivery',
                        cart.deliveryCharge,
                      ),
                      const Divider(),
                      _priceRow('Total payable', cart.payableAmount,
                          emphasize: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  onPressed: _placingOrder ? null : () => _placeOrder(cart),
                  child: Text(
                    _placingOrder
                        ? 'Placing order...'
                        : 'Place Order · ₹${cart.payableAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _placeOrder(CartProvider cart) async {
    setState(() => _placingOrder = true);
    try {
      final order = await cart.bookOrder(widget.customer);
      if (!mounted) return;
      await Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (_) => OrderConfirmationScreen(order: order)),
        (route) => route.isFirst,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not place the order: $error')),
      );
    } finally {
      if (mounted) setState(() => _placingOrder = false);
    }
  }

  Widget _priceRow(String label, double amount,
      {bool discount = false, bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: emphasize ? FontWeight.bold : FontWeight.normal)),
          Text(
            '${discount && amount < 0 ? '−' : ''}₹${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: discount ? Colors.green : null,
              fontWeight: emphasize ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
