import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_image.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const _lipstickShades = <String, Color>{
    'Classic Red': Color(0xFFC62828),
    'Rosy Nude': Color(0xFFBC7881),
    'Berry': Color(0xFF7B1E4A),
    'Coral': Color(0xFFFF7043),
    'Mocha': Color(0xFF795548),
  };

  static const _productColors = <String, Color>{
    'Black': Color(0xFF212121),
    'Blue': Color(0xFF2878C8),
    'Red': Color(0xFFE53935),
    'White': Color(0xFFF5F5F5),
    'Beige': Color(0xFFD7C3A5),
    'Brown': Color(0xFF795548),
    'Gold': Color(0xFFD4AF37),
    'Silver': Color(0xFFB0BEC5),
    'Rose Gold': Color(0xFFB76E79),
    'Tan': Color(0xFFC19A6B),
  };

  String _selectedShade = 'Classic Red';
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;

  bool get _isLipstick => widget.product.id == 'makeup-001';

  @override
  void initState() {
    super.initState();
    if (!_isLipstick && _colors.isNotEmpty) {
      _selectedColor = _colors.first;
    }
    if (_sizes.isNotEmpty) {
      _selectedSize = _sizes.first;
    }
  }

  List<String> get _sizes {
    switch (widget.product.category) {
      case 'Dresses':
        return const ['XS', 'S', 'M', 'L', 'XL'];
      case 'Footwear':
        return const ['6', '7', '8', '9', '10'];
      default:
        return const [];
    }
  }

  List<String> get _colors {
    if (_isLipstick) return _lipstickShades.keys.toList();
    switch (widget.product.category) {
      case 'Dresses':
        return const ['Black', 'Blue', 'Red', 'White'];
      case 'Bags':
        return const ['Black', 'Beige', 'Brown'];
      case 'Jewellery':
        return const ['Gold', 'Silver', 'Rose Gold'];
      case 'Footwear':
        return const ['Black', 'White', 'Tan'];
      case 'Mobile Phones':
        return const ['Black', 'Blue', 'Silver'];
      default:
        return const [];
    }
  }

  String? get _selectedVariant {
    final options = <String>[];
    if (_isLipstick) {
      options.add('Shade: $_selectedShade');
    } else if (_selectedColor != null) {
      options.add('Color: $_selectedColor');
    }
    if (_selectedSize != null) {
      options.add('Size: $_selectedSize');
    }
    return options.isEmpty ? null : options.join(' • ');
  }

  Color _swatchColor(String color) =>
      _isLipstick ? _lipstickShades[color]! : _productColors[color]!;

  void _addToCart(BuildContext context, {bool openCart = false}) {
    context.read<CartProvider>().add(widget.product,
        variant: _selectedVariant, quantity: _quantity);

    if (openCart) {
      Navigator.push(
          context, MaterialPageRoute(builder: (_) => const CartScreen()));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("${widget.product.title} added to cart"),
        backgroundColor: Colors.green,
        action: SnackBarAction(
            label: "VIEW CART",
            textColor: Colors.white,
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CartScreen())))));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.black),
          elevation: 0,
          title: Text(product.title,
              style: const TextStyle(color: Colors.black, fontSize: 14))),
      body: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ProductImage(
            product: product,
            height: 320,
            width: double.infinity,
            fit: BoxFit.cover),
        Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.brand,
                  style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
              const SizedBox(height: 4),
              Text(product.title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(children: [
                Text("₹${product.price.toInt()}",
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Text("₹${product.oldPrice.toInt()}",
                    style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough)),
                const SizedBox(width: 8),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4)),
                    child: Text("${product.discount}% OFF",
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold))),
              ]),
              if (_colors.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(_isLipstick ? "Choose a shade" : "Choose a color",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _colors.map((color) {
                    final selected =
                        (_isLipstick ? _selectedShade : _selectedColor) ==
                            color;
                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => setState(() {
                        if (_isLipstick) {
                          _selectedShade = color;
                        } else {
                          _selectedColor = color;
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.pink.withValues(alpha: 0.08)
                              : Colors.white,
                          border: Border.all(
                            color: selected ? Colors.pink : Colors.grey.shade300,
                            width: selected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: _swatchColor(color),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black.withValues(alpha: 0.15),
                                ),
                              ),
                              child: selected
                                  ? Icon(
                                      Icons.check,
                                      size: 14,
                                      color: _swatchColor(color).computeLuminance() <
                                              0.35
                                          ? Colors.white
                                          : Colors.black,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              color,
                              style: TextStyle(
                                color:
                                    selected ? Colors.pink.shade800 : null,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected ${_isLipstick ? 'shade' : 'color'}: '
                  '${_isLipstick ? _selectedShade : _selectedColor}',
                  key: const ValueKey('selected-product-color'),
                  style: TextStyle(
                    color: Colors.pink.shade800,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (_sizes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text("Choose a size",
                    style:
                        TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _sizes
                      .map((size) => ChoiceChip(
                            label: Text(size),
                            selected: _selectedSize == size,
                            onSelected: (_) =>
                                setState(() => _selectedSize = size),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text("Quantity",
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Decrease quantity',
                    onPressed: _quantity > 1
                        ? () => setState(() => _quantity--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_quantity',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  IconButton(
                    tooltip: 'Increase quantity',
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE91E63),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8))),
                      onPressed: () => _addToCart(context),
                      child: Text(
                          "Add to Cart - ₹${(product.price * _quantity).toInt()}",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)))),
              const SizedBox(height: 10),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8))),
                      onPressed: () => _addToCart(context, openCart: true),
                      child: const Text("Add & View Cart",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)))),
              const SizedBox(height: 12),
              const Text("Cash on Delivery available",
                  style: TextStyle(fontSize: 11, color: Colors.grey)),
            ])),
      ])),
    );
  }
}
