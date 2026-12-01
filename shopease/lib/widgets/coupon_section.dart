import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';

class CouponSection extends StatefulWidget {
  const CouponSection({super.key});

  @override
  State<CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<CouponSection> {
  final _couponController = TextEditingController();
  String? _message;
  bool _isSuccess = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    if (cart.couponCode != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.green.shade100),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined, color: Colors.green),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${cart.couponCode} applied',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              onPressed: () {
                cart.removeCoupon();
                setState(() {
                  _message = 'Coupon removed.';
                  _isSuccess = true;
                });
              },
              child: const Text('Remove'),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Have a coupon?',
            style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  hintText: 'Enter coupon code',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onSubmitted: (_) => _apply(cart),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _apply(cart),
              child: const Text('Apply'),
            ),
          ],
        ),
        if (_message != null) ...[
          const SizedBox(height: 6),
          Text(
            _message!,
            style: TextStyle(
              color: _isSuccess ? Colors.green.shade700 : Colors.red.shade700,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Text(
          'SAVE10 · SAVE20 · FIRST50 · FREESHIP',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
        ),
      ],
    );
  }

  void _apply(CartProvider cart) {
    final message = cart.applyCoupon(_couponController.text);
    setState(() {
      _message = message;
      _isSuccess = message.endsWith('applied successfully.');
    });
  }
}
