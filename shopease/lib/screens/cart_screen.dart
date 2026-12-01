import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/product_image.dart';
import '../widgets/coupon_section.dart';
import 'booking_form_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Consumer<CartProvider>(
          builder: (context, cart, _) => Text(
            'My Cart (${cart.count})',
            style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.cart.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 60, color: Colors.grey[300]),
                  const SizedBox(height: 10),
                  const Text('Your cart is empty',
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              ...List.generate(cart.cart.length, (index) {
                final item = cart.cart[index];
                final lineTotal = item.product.price * item.qty;
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ProductImage(
                            product: item.product,
                            width: 76,
                            height: 92,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.product.brand,
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[700],
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 3),
                              Text(item.product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              if (item.variant != null) ...[
                                const SizedBox(height: 3),
                                Text(item.variant!,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[700])),
                              ],
                              const SizedBox(height: 5),
                              Text('₹${item.product.price.toStringAsFixed(2)} each',
                                  style: const TextStyle(fontSize: 12)),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  _QuantityButton(
                                    icon: Icons.remove,
                                    label: 'Decrease quantity',
                                    onPressed: () => cart.dec(index),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Text('${item.qty}',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                  _QuantityButton(
                                    icon: Icons.add,
                                    label: 'Increase quantity',
                                    onPressed: () => cart.inc(index),
                                  ),
                                  const Spacer(),
                                  Text('₹${lineTotal.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => cart.removeAt(index),
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red, size: 18),
                                  label: const Text('Remove',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CouponSection(),
                      const Divider(height: 24),
                      _PriceRow(label: 'Subtotal', amount: cart.subtotal),
                      const SizedBox(height: 8),
                      _PriceRow(
                          label: 'Coupon discount',
                          amount: -cart.couponDiscount,
                          isDiscount: true),
                      const SizedBox(height: 8),
                      _PriceRow(
                        label: cart.couponCode == 'FREESHIP'
                            ? 'Delivery (free)'
                            : 'Delivery',
                        amount: cart.deliveryCharge,
                      ),
                      const Divider(height: 22),
                      _PriceRow(
                        label: 'Total payable',
                        amount: cart.payableAmount,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cart, _) => cart.cart.isEmpty
            ? const SizedBox.shrink()
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  color: Colors.white,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const BookingFormScreen()),
                    ),
                    child: Text(
                      'Proceed to Checkout · ₹${cart.payableAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _QuantityButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onPressed,
        child: Semantics(
          button: true,
          label: label,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(icon, size: 18, color: Colors.pink),
          ),
        ),
      );
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isDiscount;
  final bool isTotal;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isDiscount = false,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                  fontSize: isTotal ? 16 : 13)),
          Text(
            '${isDiscount && amount != 0 ? '−' : ''}₹${amount.abs().toStringAsFixed(2)}',
            style: TextStyle(
              color: isDiscount ? Colors.green : null,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              fontSize: isTotal ? 16 : 13,
            ),
          ),
        ],
      );
}
