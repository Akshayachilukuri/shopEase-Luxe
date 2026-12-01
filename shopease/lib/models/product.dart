class Product {
  final String id;
  final String title;
  final String brand;
  final String category;
  final String img;
  final double price;
  final double oldPrice;
  final int discount;
  final String emoji;

  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.img,
    required this.price,
    required this.oldPrice,
    required this.discount,
    this.emoji = '🛍️',
  });

  String get name => title;
  String get formattedPrice => '₹${price.toStringAsFixed(2)}';
}

class ProductList {
  static const List<Product> all = [
    Product(
      id: 'dress-001',
      title: 'Floral Summer Dress',
      brand: 'Luxe Studio',
      category: 'Dresses',
      img: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=800',
      price: 59,
      oldPrice: 79,
      discount: 25,
      emoji: '👗',
    ),
    Product(
      id: 'makeup-001',
      title: 'Velvet Matte Lipstick',
      brand: 'Rose Beauty',
      category: 'Makeup',
      img: 'https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=800',
      price: 18,
      oldPrice: 24,
      discount: 25,
      emoji: '💄',
    ),
    Product(
      id: 'makeup-002',
      title: 'Length & Lift Mascara',
      brand: 'Rose Beauty',
      category: 'Makeup',
      img: 'assets/images/mascara.jpg',
      price: 22,
      oldPrice: 29,
      discount: 24,
      emoji: '👁️',
    ),
    Product(
      id: 'makeup-003',
      title: 'Soft Glow Blush',
      brand: 'Petal Cosmetics',
      category: 'Makeup',
      img: 'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=800',
      price: 26,
      oldPrice: 34,
      discount: 24,
      emoji: '🌸',
    ),
    Product(
      id: 'makeup-004',
      title: 'Everyday Eyeshadow Palette',
      brand: 'Rose Beauty',
      category: 'Makeup',
      img: 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?w=800',
      price: 38,
      oldPrice: 48,
      discount: 21,
      emoji: '🎨',
    ),
    Product(
      id: 'makeup-005',
      title: 'Precision Liquid Eyeliner',
      brand: 'Petal Cosmetics',
      category: 'Makeup',
      img: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=800',
      price: 16,
      oldPrice: 21,
      discount: 24,
      emoji: '🖌️',
    ),
    Product(
      id: 'bag-001',
      title: 'Classic Shoulder Bag',
      brand: 'Mode House',
      category: 'Bags',
      img: 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800',
      price: 72,
      oldPrice: 96,
      discount: 25,
      emoji: '👜',
    ),
    Product(
      id: 'jewellery-001',
      title: 'Gold Plated Hoop Earrings',
      brand: 'Aurum',
      category: 'Jewellery',
      img: 'https://images.unsplash.com/photo-1535632066927-ab7c9ab60908?w=800',
      price: 32,
      oldPrice: 40,
      discount: 20,
      emoji: '💍',
    ),
    Product(
      id: 'footwear-001',
      title: 'Everyday Classic Sneakers',
      brand: 'Street Edit',
      category: 'Footwear',
      img: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
      price: 64,
      oldPrice: 80,
      discount: 20,
      emoji: '👟',
    ),
    Product(
      id: 'dress-002',
      title: 'Elegant Evening Dress',
      brand: 'Luxe Studio',
      category: 'Dresses',
      img: 'https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=800',
      price: 88,
      oldPrice: 110,
      discount: 20,
      emoji: '👗',
    ),
    Product(
      id: 'dress-003',
      title: 'Classic Wrap Midi Dress',
      brand: 'Luxe Studio',
      category: 'Dresses',
      img: 'https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=800',
      price: 68,
      oldPrice: 85,
      discount: 20,
      emoji: '👗',
    ),
    Product(
      id: 'dress-004',
      title: 'Soft Knit Day Dress',
      brand: 'Everyday Luxe',
      category: 'Dresses',
      img: 'https://images.unsplash.com/photo-1612336307429-8a898d10e223?w=800',
      price: 54,
      oldPrice: 72,
      discount: 25,
      emoji: '👗',
    ),
    Product(
      id: 'dress-005',
      title: 'Satin Occasion Dress',
      brand: 'Mode House',
      category: 'Dresses',
      img: 'https://images.unsplash.com/photo-1566174053879-31528523f8ae?w=800',
      price: 96,
      oldPrice: 120,
      discount: 20,
      emoji: '👗',
    ),
    Product(
      id: 'bag-002',
      title: 'Mini Crossbody Bag',
      brand: 'Mode House',
      category: 'Bags',
      img: 'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=800',
      price: 48,
      oldPrice: 60,
      discount: 20,
      emoji: '👜',
    ),
    Product(
      id: 'bag-003',
      title: 'Structured Tote Bag',
      brand: 'Everyday Luxe',
      category: 'Bags',
      img: 'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=800',
      price: 84,
      oldPrice: 105,
      discount: 20,
      emoji: '👜',
    ),
    Product(
      id: 'bag-004',
      title: 'Quilted Evening Clutch',
      brand: 'Aurum',
      category: 'Bags',
      img: 'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=800',
      price: 56,
      oldPrice: 70,
      discount: 20,
      emoji: '👛',
    ),
    Product(
      id: 'jewellery-002',
      title: 'Dainty Layered Necklace',
      brand: 'Aurum',
      category: 'Jewellery',
      img: 'https://images.unsplash.com/photo-1611591437281-460bfbe1220a?w=800',
      price: 36,
      oldPrice: 45,
      discount: 20,
      emoji: '📿',
    ),
    Product(
      id: 'jewellery-003',
      title: 'Minimal Gold Bracelet',
      brand: 'Rose & Gold',
      category: 'Jewellery',
      img: 'https://images.unsplash.com/photo-1573408301185-9146fe634ad0?w=800',
      price: 28,
      oldPrice: 35,
      discount: 20,
      emoji: '✨',
    ),
    Product(
      id: 'jewellery-004',
      title: 'Pearl Drop Earrings',
      brand: 'Aurum',
      category: 'Jewellery',
      img: 'https://images.unsplash.com/photo-1630019852942-f89202989a59?w=800',
      price: 42,
      oldPrice: 56,
      discount: 25,
      emoji: '💎',
    ),
    Product(
      id: 'footwear-002',
      title: 'Strappy Block Heel Sandals',
      brand: 'Street Edit',
      category: 'Footwear',
      img: 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=800',
      price: 58,
      oldPrice: 72,
      discount: 19,
      emoji: '👡',
    ),
    Product(
      id: 'footwear-003',
      title: 'Classic Ballet Flats',
      brand: 'Mode House',
      category: 'Footwear',
      img: 'https://images.unsplash.com/photo-1535043934128-cf0b28d52f95?w=800',
      price: 46,
      oldPrice: 58,
      discount: 21,
      emoji: '🥿',
    ),
    Product(
      id: 'footwear-004',
      title: 'Everyday Leather Loafers',
      brand: 'Street Edit',
      category: 'Footwear',
      img: 'https://images.unsplash.com/photo-1531310197839-ccf54634509e?w=800',
      price: 76,
      oldPrice: 95,
      discount: 20,
      emoji: '👞',
    ),
    Product(
      id: 'phone-001',
      title: 'Aster Pro 5G Smartphone',
      brand: 'Aster',
      category: 'Mobile Phones',
      img: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=800',
      price: 799,
      oldPrice: 899,
      discount: 11,
      emoji: '📱',
    ),
    Product(
      id: 'phone-002',
      title: 'Nova Max 5G Smartphone',
      brand: 'Nova',
      category: 'Mobile Phones',
      img: 'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?w=800',
      price: 649,
      oldPrice: 749,
      discount: 13,
      emoji: '📱',
    ),
    Product(
      id: 'phone-003',
      title: 'Orbit Lite 5G Smartphone',
      brand: 'Orbit',
      category: 'Mobile Phones',
      img: 'https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=800',
      price: 399,
      oldPrice: 449,
      discount: 11,
      emoji: '📱',
    ),
  ];
}

class CartItem {
  final Product product;
  final String? variant;
  int quantity;

  CartItem({
    required this.product,
    this.variant,
    int qty = 1,
    int? quantity,
  }) : quantity = quantity ?? qty;

  int get qty => quantity;
  set qty(int value) => quantity = value;
}

class Booking {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double delivery;
  final double total;
  final String date;
  final Map<String, String> customer;
  final String? couponCode;
  final String paymentMethod;
  String status;

  Booking({
    required this.id,
    required this.items,
    double? subtotal,
    this.discount = 0,
    this.delivery = 0,
    required this.total,
    required this.date,
    required this.customer,
    this.couponCode,
    this.paymentMethod = 'Cash on Delivery',
    this.status = 'Confirmed',
  }) : subtotal =
            subtotal ?? total + discount - delivery;
}
