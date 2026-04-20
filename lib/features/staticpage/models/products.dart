import 'package:flutter/material.dart';

class Product {
  final int id;
  final String name;
  final String brand;
  final double price;
  final double oldPrice;
  final String cat;
  final List<String> media;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.oldPrice,
    required this.cat,
    required this.media,
    required this.description,
  });

  // Default brand logic
  String get effectiveBrand => (brand.isEmpty || brand.toLowerCase() == 'none') ? 'Gargi' : brand;

  // ── NEW: SMART IMAGE RESOLVER ──
  // This helper returns the correct Widget based on the path string
  Widget getPrimaryImage({BoxFit fit = BoxFit.cover}) {
    if (media.isEmpty) return const Icon(Icons.broken_image);
    String path = media[0];

    if (path.startsWith('http')) {
      return Image.network(path, fit: fit);
    } else {
      // ── BULLETPROOF PATH LOGIC ──
      // This ensures we never get "assets/assets/"
      String cleanPath = path.startsWith('assets/') ? path : 'assets/$path';
      return Image.asset(cleanPath, fit: fit);
    }
  }
 }


// ── UPDATED MOCK DATA ──
// Helper list for auto-generating descriptions
final List<String> _features = [
  "High-performance", "Ergonomic design", "Premium build quality",
  "Durable and long-lasting", "Latest technology", "Best-in-class performance",
  "Seamless connectivity", "Compact and portable"
];

// This list will hold your final 200 products
final List<Product> mockProducts = _generateProducts(200);

List<Product> _generateProducts(int count) {
  List<Product> temp = [];

  for (int i = 1; i <= count; i++) {
    // This logic rotates through your product_1 and product_2 images
    // If you add product_3 later, change (i % 2) to (i % 3)
    int imgNumber = (i % 2) == 0 ? 2 : 1;

    temp.add(
      Product(
        id: i,
        name: 'Portronics Gadget v$i', // e.g. Portronics Gadget v12
        brand: 'Portronics',
        price: (500 + (i * 10)).toDouble(), // Auto-generates varying prices
        oldPrice: (1000 + (i * 10)).toDouble(),
        cat: i % 2 == 0 ? 'Accessories' : 'Headphones',
        media: ['products/product_$imgNumber.jpg'],
        description: "${_features[i % _features.length]} device. Ideal for daily use with ${_features[(i+1) % _features.length].toLowerCase()}.",
      ),
    );
  }

  // Add your manual "Gargi" products at the end if you want
  temp.add(
    Product(
      id: 0,
      name: 'ProBuds X1 ANC',
      brand: 'Gargi',
      price: 1999, oldPrice: 3999,
      cat: 'electronics',
      media: ['https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=400&q=80'],
      description: 'Immersive Active Noise Cancellation with 40-hour battery life.',
    ),
  );

  return temp;
}