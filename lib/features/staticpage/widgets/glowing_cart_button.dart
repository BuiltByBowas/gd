import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../screens/cart_screen.dart'; // Ensure this path is correct

class GlowingCartButton extends StatefulWidget {
  final Color accentColor;
  const GlowingCartButton({super.key, required this.accentColor});

  @override
  State<GlowingCartButton> createState() => _GlowingCartButtonState();
}

class _GlowingCartButtonState extends State<GlowingCartButton> with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  int _previousCartCount = 0;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0).chain(CurveTween(curve: Curves.easeInExpo)), weight: 40),
    ]).animate(_glowController);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.itemCount > _previousCartCount) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _glowController.forward(from: 0.0);
            });
          }
          _previousCartCount = cart.itemCount;

          return AnimatedBuilder(
              animation: _glowAnimation,
              builder: (context, child) {
                final glowOpacity = (_glowAnimation.value * 0.8).clamp(0.0, 1.0);
                final blurRadius = 15.0 + (_glowAnimation.value * 25.0);
                final scale = 1.0 + (_glowAnimation.value * 0.15);

                return Tooltip(
                  message: 'View Cart',
                  preferBelow: false,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()), // Remove 'const' if your CartScreen isn't const
                      );
                    },
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
                              if (glowOpacity > 0)
                                BoxShadow(
                                  color: widget.accentColor.withOpacity(glowOpacity),
                                  blurRadius: blurRadius,
                                  spreadRadius: _glowAnimation.value * 5.0,
                                )
                            ]
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Icon(Icons.shopping_bag_outlined, color: Colors.black87, size: 26),
                            if (cart.itemCount > 0)
                              Positioned(
                                right: -6,
                                top: -6,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: widget.accentColor,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${cart.itemCount}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, height: 1.0),
                                  ),
                                ),
                              )
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }
          );
        }
    );
  }
}