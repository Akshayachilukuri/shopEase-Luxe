import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart';
import 'cart_screen.dart';
import 'bookings_screen.dart';
import 'booking_form_screen.dart';
import '../widgets/product_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String cat = 'All';
  final _bannerController = PageController();
  Timer? _bannerTimer;
  int _bannerIndex = 0;
  final cats = [
    "All",
    "Dresses",
    "Makeup",
    "Bags",
    "Jewellery",
    "Footwear",
    "Mobile Phones",
  ];

  final banners = const [
    _PromoBanner(
      title: "Find Your\nSignature Style",
      subtitle: "Fresh looks for every day",
      startColor: Color(0xFF8E2DE2),
      endColor: Color(0xFF4A00E0),
      icon: Icons.checkroom,
    ),
    _PromoBanner(
      title: "Beauty in\nEvery Shade",
      subtitle: "Discover your perfect color",
      startColor: Color(0xFFE91E63),
      endColor: Color(0xFFFF8A65),
      icon: Icons.brush,
    ),
    _PromoBanner(
      title: "New Season\nEssentials",
      subtitle: "Accessories to finish your look",
      startColor: Color(0xFF00897B),
      endColor: Color(0xFF43A047),
      icon: Icons.shopping_bag,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients) return;
      final nextPage = (_bannerIndex + 1) % banners.length;
      _bannerController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _selectCategory(String category) {
    setState(() => cat = category);
  }

  void _addToCart(BuildContext context, Product product) {
    context.read<CartProvider>().add(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.title} added to cart'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _bookNow(BuildContext context, Product product) {
    context.read<CartProvider>().add(product);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BookingFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = cat == 'All'
        ? ProductList.all
        : ProductList.all
            .where((p) => p.category.toLowerCase() == cat.toLowerCase())
            .toList();
    return Scaffold(
      backgroundColor: Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(children: [
          Icon(Icons.shopping_bag, color: Colors.pink),
          SizedBox(width: 6),
          Text("SHOPEASE LUXE",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold))
        ]),
        actions: [
          IconButton(
              icon: Icon(Icons.receipt_long),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => BookingsScreen()))),
          Consumer<CartProvider>(
              builder: (c, cart, _) => Stack(children: [
                    IconButton(
                        icon: Icon(Icons.shopping_bag_outlined),
                        onPressed: () => Navigator.push(c,
                            MaterialPageRoute(builder: (_) => CartScreen()))),
                    if (cart.count > 0)
                      Positioned(
                          right: 4,
                          top: 4,
                          child: CircleAvatar(
                              radius: 9,
                              backgroundColor: Colors.pink,
                              child: Text('${cart.count}',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 10)))),
                  ])),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 152,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _bannerController,
                  itemCount: banners.length,
                  onPageChanged: (index) =>
                      setState(() => _bannerIndex = index),
                  itemBuilder: (context, index) {
                    final banner = banners[index];
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [banner.startColor, banner.endColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  banner.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    height: 1.1,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  banner.subtitle,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Icon(banner.icon,
                              color: Colors.white.withValues(alpha: 0.9),
                              size: 58),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      banners.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: index == _bannerIndex ? 18 : 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                              alpha: index == _bannerIndex ? 1 : 0.55),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 50,
            color: Colors.white,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              itemCount: cats.length,
              itemBuilder: (c, i) {
                final ca = cats[i];
                final sel = cat == ca;
                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(ca,
                        style: TextStyle(
                            fontSize: 12,
                            color: sel ? Colors.white : Colors.black87)),
                    selected: sel,
                    selectedColor: Colors.pink,
                    backgroundColor: Colors.grey[200],
                    onSelected: (_) => _selectCategory(ca),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                Text(
                  "$cat Collection",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const Spacer(),
                Text(
                  "${filtered.length} Items",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text("No products in $cat"))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = constraints.maxWidth >= 900
                          ? 3
                          : constraints.maxWidth >= 600
                              ? 2
                              : constraints.maxWidth >= 380
                                  ? 2
                                  : 1;
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(10, 2, 10, 12),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisExtent: 310,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return _ProductTile(
                            product: product,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: product),
                              ),
                            ),
                            onAddToCart: () => _addToCart(context, product),
                            onBookNow: () => _bookNow(context, product),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PromoBanner {
  final String title;
  final String subtitle;
  final Color startColor;
  final Color endColor;
  final IconData icon;

  const _PromoBanner({
    required this.title,
    required this.subtitle,
    required this.startColor,
    required this.endColor,
    required this.icon,
  });
}

class _ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final VoidCallback onBookNow;

  const _ProductTile({
    required this.product,
    required this.onTap,
    required this.onAddToCart,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ProductImage(
                      product: product,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(7, 6, 7, 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.formattedPrice,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D5B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(5, 2, 5, 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 30,
                  child: ElevatedButton(
                    onPressed: onAddToCart,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      backgroundColor: Colors.pink,
                      foregroundColor: Colors.white,
                      textStyle: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                    child: const FittedBox(child: Text('Add to Cart')),
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 30,
                  child: OutlinedButton(
                    onPressed: onBookNow,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      foregroundColor: Colors.black87,
                      side: const BorderSide(color: Colors.black87),
                      textStyle: const TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w600),
                    ),
                    child: const FittedBox(child: Text('Book Now')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
