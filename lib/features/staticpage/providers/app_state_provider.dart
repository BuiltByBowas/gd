import 'package:flutter/material.dart';
import '../models/products.dart';

class AppStateProvider extends ChangeNotifier {
  // --- EXISTING THEME ---
  Color _accentColor = const Color(0xFF5b6aff);
  Color _bgColor = const Color(0xFFF8F9FA);
  Color get accentColor => _accentColor;
  Color get bgColor => _bgColor;

  void updateTheme(Color newAccent, Color newBg) {
    _accentColor = newAccent;
    _bgColor = newBg;
    notifyListeners();
  }

  // --- NEW: DYNAMIC PROMO BANNER ---
  String _promoTitle = '🎇 DIWALI MEGA FESTIVAL!';
  String _promoSubtitle = 'Up to 50% OFF on all Electronics & Hardware. Limited time only!';
  Color _promoColor = const Color(0xFF1e1b4b); // Deep rich indigo by default
  String _promoImageUrl = 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=1200&q=80'; // Festival background

  String get promoTitle => _promoTitle;
  String get promoSubtitle => _promoSubtitle;
  Color get promoColor => _promoColor;
  String get promoImageUrl => _promoImageUrl;

  void updatePromo(String title, String sub, Color color, String imgUrl) {
    _promoTitle = title;
    _promoSubtitle = sub;
    _promoColor = color;
    _promoImageUrl = imgUrl;
    notifyListeners();
  }

  // --- DYNAMIC PRODUCTS ---
  final List<Product> _products = List.from(mockProducts);
  List<Product> get products => _products;
// ... existing add/delete methods
}