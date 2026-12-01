import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../widgets/coupon_section.dart';
import 'booking_summary_screen.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Checkout'),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.cart.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Delivery details',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _textField(
                  controller: _nameController,
                  label: 'Full name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _phoneController,
                  label: 'Mobile number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  validator: (value) {
                    if (value == null || !RegExp(r'^\d{10}$').hasMatch(value)) {
                      return 'Enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _addressController,
                  label: 'Full address',
                  icon: Icons.home_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _cityController,
                        label: 'City',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _textField(
                        controller: _stateController,
                        label: 'State',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _pinController,
                  label: 'PIN code',
                  icon: Icons.location_on_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  validator: (value) {
                    if (value == null || !RegExp(r'^\d{6}$').hasMatch(value)) {
                      return 'Enter a valid 6-digit PIN code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                const Text('Payment method',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading:
                        const Icon(Icons.radio_button_checked, color: Colors.pink),
                    title: const Text('Cash on Delivery'),
                    subtitle: const Text('Pay when your order is delivered'),
                    trailing: const Icon(Icons.payments_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CouponSection(),
                        const Divider(height: 24),
                        _summaryRow('Subtotal', cart.subtotal),
                        _summaryRow(
                            'Coupon discount', -cart.couponDiscount,
                            discount: true),
                        _summaryRow(
                          cart.couponCode == 'FREESHIP'
                              ? 'Delivery (free)'
                              : 'Delivery',
                          cart.deliveryCharge,
                        ),
                        const Divider(),
                        _summaryRow('Total payable', cart.payableAmount,
                            emphasize: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      final customer = <String, String>{
                        'name': _nameController.text.trim(),
                        'phone': _phoneController.text.trim(),
                        'address': _addressController.text.trim(),
                        'city': _cityController.text.trim(),
                        'state': _stateController.text.trim(),
                        'pin': _pinController.text.trim(),
                        'payment': 'Cash on Delivery',
                      };
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookingSummaryScreen(customer: customer),
                        ),
                      );
                    },
                    child: Text(
                      'Review Order · ₹${cart.payableAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    IconData? icon,
    TextInputType? keyboardType,
    int? maxLength,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      maxLines: maxLines,
      validator: validator ??
          (value) =>
              value == null || value.trim().isEmpty ? '$label is required' : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon == null ? null : Icon(icon),
        border: const OutlineInputBorder(),
        counterText: '',
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _summaryRow(String label, double amount,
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
