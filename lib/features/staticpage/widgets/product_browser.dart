import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/products.dart';
import 'product_card.dart';

class ProductBrowser extends StatefulWidget {
  final List<Product> products;
  final Color accentColor;

  const ProductBrowser({super.key, required this.products, required this.accentColor});

  @override
  State<ProductBrowser> createState() => _ProductBrowserState();
}

class _ProductBrowserState extends State<ProductBrowser> {
  String _selectedCat = 'All';
  String _selectedBrand = '';
  RangeValues _priceRange = const RangeValues(0, 30000);

  // Categories with Icons
  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Icons.grid_view_rounded},
    {'name': 'Earbuds', 'icon': Icons.earbuds_rounded},
    {'name': 'Headphones', 'icon': Icons.headphones_rounded},
    {'name': 'Smart Watches', 'icon': Icons.watch_rounded},
    {'name': 'Speakers', 'icon': Icons.speaker_group_rounded},
    {'name': 'Cables', 'icon': Icons.cable_rounded},
  ];

  // Top 5 Brand Sale Banners
  final List<Map<String, String>> promoBanners = [
    {'brand': 'Portronics', 'offer': 'Up to 50% Off', 'image': 'assets/promo/portronics_banner.jpg'},
    {'brand': 'boAt', 'offer': 'Flash Sale', 'image': 'assets/promo/boat_banner.jpg'},
    {'brand': 'Gargi', 'offer': 'New Arrivals', 'image': 'assets/promo/gargi_banner.jpeg'},
    {'brand': 'Noise', 'offer': 'Buy 1 Get 1', 'image': 'assets/promo/noise_banner.jpg'},
    {'brand': 'Apple', 'offer': 'Premium Tech', 'image': 'assets/promo/apple_banner.jpg'},
  ];

  IconData _getIconForCat(String catName) {
    return categories.firstWhere((c) => c['name'] == catName)['icon'];
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.products.where((p) {
      bool matchesCat = _selectedCat == 'All' || p.cat.toLowerCase().contains(_selectedCat.toLowerCase());
      bool matchesBrand = _selectedBrand.isEmpty || p.effectiveBrand == _selectedBrand;
      bool matchesPrice = p.price >= _priceRange.start && p.price <= _priceRange.end;
      return matchesCat && matchesBrand && matchesPrice;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── SECTION 1: MODERN CUSTOM CATEGORY SELECTOR ──
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPremiumCategoryButton(),
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.black, size: 28),
                onPressed: _openFilterModal,
              )
            ],
          ),
        ),

        // ── SECTION 2: TOP 5 PROMO CARDS (Cinematic Look) ──
        _buildPromoCards(),

        // ── SECTION 3: CLEAN HORIZONTAL BRAND CHIPS ──
        _buildCleanFilterBar(),

        // ── SECTION 4: PRODUCT GRID ──
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
          child: Text(
            "${filtered.length} products in ${_selectedCat == 'All' ? 'Latest' : _selectedCat}",
            style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w700, fontSize: 13, letterSpacing: 0.5),
          ),
        ),

        filtered.isEmpty
            ? _buildEmptyState()
            : GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.6,
          ),
          itemCount: filtered.length,
          itemBuilder: (context, index) => ProductCard(product: filtered[index]),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════════
  //  THE PREMIUM CATEGORY BUTTON (Replaces the 90s Dropdown)
  // ═══════════════════════════════════════════════════════════════════════════════
  Widget _buildPremiumCategoryButton() {
    return GestureDetector(
      onTap: () => _openCategorySheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))
            ]
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getIconForCat(_selectedCat), color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
                _selectedCat,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5)
            ),
            const SizedBox(width: 10),
            const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white54, size: 20),
          ],
        ),
      ),
    );
  }

  // ── THE APPLE-STYLE CATEGORY BOTTOM SHEET ──
  void _openCategorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, -10))],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 32),
                const Text('Select Category', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                const SizedBox(height: 24),
                ...categories.map((cat) {
                  bool isSel = _selectedCat == cat['name'];
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedCat = cat['name']);
                      Navigator.pop(context);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSel ? Colors.black : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isSel ? Colors.black : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Icon(cat['icon'], color: isSel ? Colors.white : Colors.black87, size: 24),
                          const SizedBox(width: 16),
                          Text(
                              cat['name'],
                              style: TextStyle(
                                  color: isSel ? Colors.white : Colors.black87,
                                  fontSize: 16,
                                  fontWeight: isSel ? FontWeight.w900 : FontWeight.w700
                              )
                          ),
                          const Spacer(),
                          if (isSel) const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════════
  //  THE 5 PROMO CARDS (Cinematic Look)
  // ═══════════════════════════════════════════════════════════════════════════════
  Widget _buildPromoCards() {
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        physics: const BouncingScrollPhysics(),
        itemCount: promoBanners.length,
        itemBuilder: (context, index) {
          final promo = promoBanners[index];
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 10))],
              image: DecorationImage(
                image: AssetImage(promo['image']!),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              // ── SLEEK GRADIENT OVERLAY SO TEXT IS ALWAYS READABLE ──
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: widget.accentColor, borderRadius: BorderRadius.circular(8)),
                      child: Text(promo['brand']!.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                    ),
                    const SizedBox(height: 8),
                    Text(promo['offer']!, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5, height: 1.1)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════════
  //  CLEAN FILTER BAR
  // ═══════════════════════════════════════════════════════════════════════════════
  Widget _buildCleanFilterBar() {
    final brands = widget.products.map((p) => p.effectiveBrand).toSet().toList();

    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text("Popular Brands", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: -0.5)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: brands.length,
              itemBuilder: (context, index) {
                final brand = brands[index];
                bool isSel = _selectedBrand == brand;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBrand = isSel ? '' : brand),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: isSel ? Colors.black : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: isSel ? Colors.black : Colors.grey.shade300, width: 1.5),
                    ),
                    child: Center(
                      child: Text(
                        brand,
                        style: TextStyle(color: isSel ? Colors.white : Colors.black87, fontWeight: FontWeight.w800, fontSize: 14),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        children: [
          Icon(Icons.style_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("No products found", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() { _selectedCat = 'All'; _selectedBrand = ''; }),
            child: const Text("Clear Filters", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
          )
        ],
      ),
    );
  }

  // Note: Add your Price Slider logic to this _openFilterModal if you wish!
  void _openFilterModal() {
    // You can keep the filter modal code from the previous iteration here!
  }
}