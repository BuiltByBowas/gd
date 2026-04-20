import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gd/features/staticpage/constants.dart' show accentColor;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants.dart';
import '../providers/app_state_provider.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/dynamic_island.dart';
import '../widgets/glowing_cart_button.dart';
import '../widgets/product_browser.dart'; // <-- Import the new widget!

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String currentCat = 'all';
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();

    // We only filter by the Island Category here.
    // The ProductBrowser widget handles its own sub-categories and brands internally!
    final islandProducts = appState.products.where((p) {
      final matchesCat = currentCat == 'all' || p.cat == currentCat;
      final matchesSearch = p.name.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCat && matchesSearch;
    }).toList();

    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: Stack(
        children: [
          // ── MAIN SCROLLING CONTENT ──
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: HeroCarousel(),
                ),
              ),

              // ── THE NEW PRODUCT BROWSER WIDGET ──
              SliverToBoxAdapter(
                child: ProductBrowser(
                  products: islandProducts,
                  accentColor: appState.accentColor,
                ),
              ),

              SliverPadding(padding: EdgeInsets.only(bottom: isDesktop ? 120 : 180)),
            ],
          ),

          // ── TOP NAVIGATION LAYER ──
          SafeArea(
            child: SizedBox(
              height: 100,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 16, top: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                        border: Border.all(color: appState.accentColor.withOpacity(0.3), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(color: appState.accentColor.withOpacity(0.15), shape: BoxShape.circle),
                            child: Icon(Icons.hexagon_rounded, color: appState.accentColor, size: 20),
                          ),
                          const SizedBox(width: 10),
                          const Text('GARGI DIGITAL', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Colors.black87)),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    right: 12, top: 4,
                    child: Row(
                      children: [
                        IconButton(icon: const Icon(Icons.person_outline_rounded, color: Colors.black87, size: 28), onPressed: () {}),
                        const SizedBox(width: 4),
                        GlowingCartButton(accentColor: appState.accentColor),
                      ],
                    ),
                  ),

                  if (isDesktop)
                    Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: DynamicIsland(
                          accentColor: appState.accentColor,
                          currentCat: currentCat,
                          onCategoryChanged: (cat) => setState(() => currentCat = cat),
                          onSearchChanged: (query) => setState(() => searchQuery = query),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ── MOBILE BOTTOM ISLAND ──
          if (!isDesktop)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: DynamicIsland(
                    accentColor: appState.accentColor,
                    currentCat: currentCat,
                    onCategoryChanged: (cat) => setState(() => currentCat = cat),
                    onSearchChanged: (query) => setState(() => searchQuery = query),
                  ),
                ),
              ),
            ),

          // ── FLOATING ACTION BUTTONS ──
          Positioned(
            bottom: isDesktop ? 24 : 100,
            right: 24,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Positioned(
                  bottom: isDesktop ? 24 : 100,
                  right: 24,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [

                      // 📧 Gmail Button
                      FloatingActionButton(
                        heroTag: "gmail",
                        backgroundColor: Colors.red,
                        mini: true,
                        elevation: 10,
                        onPressed: () async {
                          final Uri email = Uri(
                            scheme: 'mailto',
                            path: 'your@email.com',
                            query: 'subject=Inquiry&body=Hello, I want to know more...',
                          );

                          if (await canLaunchUrl(email)) {
                            await launchUrl(email);
                          }
                        },
                        child: const Icon(Icons.email, color: Colors.white, size: 20),
                      ),

                      const SizedBox(height: 12),

                      // 📞 Call Button
                      FloatingActionButton(
                        heroTag: "call",
                        backgroundColor: Colors.green,
                        elevation: 10,
                        onPressed: () async {
                          final Uri phone = Uri(
                            scheme: 'tel',
                            path: ' 8097790883', // your number
                          );

                          if (await canLaunchUrl(phone)) {
                            await launchUrl(phone);
                          }
                        },
                        child: const Icon(Icons.phone, color: Colors.white),
                      ),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}