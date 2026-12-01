import 'package:flutter/material.dart';

import '../models/product.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final Booking order;

  const OrderConfirmationScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final customer = order.customer;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Order confirmed'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 64),
          const SizedBox(height: 8),
          const Text(
            'Thank you for your order!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text('Order ID: ${order.id}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order items',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.product.title}${item.variant == null ? '' : ' · ${item.variant}'} × ${item.qty}',
                            ),
                          ),
                          Text(
                              '₹${(item.product.price * item.qty).toStringAsFixed(2)}'),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  _priceRow('Subtotal', order.subtotal),
                  if (order.couponCode != null)
                    _priceRow('Coupon (${order.couponCode})', -order.discount,
                        discount: true),
                  _priceRow('Delivery', order.delivery),
                  const Divider(),
                  _priceRow('Paid on delivery', order.total, emphasize: true),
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
                  const Text('Delivery address',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(customer['name'] ?? ''),
                  Text(customer['phone'] ?? ''),
                  Text(customer['address'] ?? ''),
                  Text(
                      '${customer['city']}, ${customer['state']} ${customer['pin']}'),
                  const SizedBox(height: 8),
                  Text('Payment: ${order.paymentMethod}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, double amount,
      {bool discount = false, bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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
              fontWeight: emphasize ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
