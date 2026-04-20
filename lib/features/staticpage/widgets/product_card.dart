import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/products.dart';
import '../providers/cart_provider.dart';
import '../constants.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // We use standard Black for the 'Trustable/Premium' look you wanted
    const Color primaryBlack = Colors.black;

    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        final qty = cart.getQuantity(product.id);

        return Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade100, width: 1),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 10)
                )
              ]
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. THE MEDIA SECTION (Top half)
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      // ── NEW: Using the Smart Image Resolver from your Product Model ──
                      child: product.getPrimaryImage(fit: BoxFit.contain),
                    ),

                    // Brand Badge (Portronics / Gargi etc.)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Text(
                          product.effectiveBrand.toUpperCase(),
                          style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: Colors.black54
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. DETAILS SECTION (Bottom half)
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5
                          )
                      ),
                      const SizedBox(height: 4),

                      // Description
                      Expanded(
                        child: Text(
                            product.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 11,
                                height: 1.3
                            )
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Price Logic
                      Row(
                        children: [
                          Text(
                              '₹${product.price.toInt()}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)
                          ),
                          const SizedBox(width: 6),
                          if(product.oldPrice > product.price)
                            Text(
                                '₹${product.oldPrice.toInt()}',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade400,
                                    decoration: TextDecoration.lineThrough
                                )
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 3. ACTION BUTTON (Add to Cart)
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: qty == 0
                            ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlack, // Defaulting to clean Black
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                          ),
                          onPressed: () => cart.addItem(product),
                          child: const Text('Add to Cart', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                        )
                            : Container(
                          decoration: BoxDecoration(
                              border: Border.all(color: primaryBlack, width: 1.5),
                              borderRadius: BorderRadius.circular(12)
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.remove, size: 18, color: primaryBlack),
                                  onPressed: () => cart.decreaseQuantity(product.id)
                              ),
                              Text('$qty', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                              IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.add, size: 18, color: primaryBlack),
                                  onPressed: () => cart.addItem(product)
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}