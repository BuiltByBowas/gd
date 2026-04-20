import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/app_state_provider.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  CART SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _headerAnim;

  @override
  void initState() {
    super.initState();
    _headerAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _headerAnim.dispose();
    super.dispose();
  }

  void _startCheckout(
      BuildContext context, CartProvider cart, Color accentColor) {
    if (cart.itemCount == 0) return;

    final subtotal = cart.totalPrice;
    final discountPercentage = cart.discountPercentage ?? 0.0;
    final isEligible = subtotal >= 499;
    final discountAmount = isEligible ? (subtotal * (discountPercentage / 100)) : 0;
    final finalTotal = subtotal - discountAmount;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (_) => _CheckoutWizardDialog(
        finalTotal: finalTotal,
        accentColor: accentColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final cart = context.watch<CartProvider>();
    final isDesktop = MediaQuery.of(context).size.width > 850;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F8),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(appState.accentColor),
          if (cart.itemCount == 0)
            SliverFillRemaining(
              child: _buildEmptyCart(appState.accentColor),
            )
          else if (isDesktop)
            _buildDesktopSliver(cart, appState.accentColor)
          else
            _buildMobileSliver(cart, appState.accentColor),
        ],
      ),
      bottomNavigationBar: (!isDesktop && cart.itemCount > 0)
          ? _MobileFloatingSummary(
        cart: cart,
        accentColor: appState.accentColor,
        onCheckout: () =>
            _startCheckout(context, cart, appState.accentColor),
      )
          : null,
    );
  }

  Widget _buildSliverAppBar(Color accentColor) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 120,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: _CircleButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onTap: () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PulseDot(color: accentColor),
            const SizedBox(width: 8),
            const Text(
              'My Cart',
              style: TextStyle(
                color: Color(0xFF0D1B2A),
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
          ),
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(top: 48, right: 20),
              child: _TrustBadgeRow(),
            ),
          ),
        ),
      ),
    );
  }

  // ── EMPTY STATE ─────────────────────────────────────────────────────────────
  Widget _buildEmptyCart(Color accentColor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _AnimatedCartIllustration(color: accentColor),
            const SizedBox(height: 36),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0D1B2A),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Looks like you haven't added anything yet.",
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            _PremiumButton(
              label: 'Start Shopping',
              color: accentColor,
              onTap: () => Navigator.pop(context),
              icon: Icons.storefront_rounded,
            ),
          ],
        ),
      ),
    );
  }

  // ── DESKTOP ─────────────────────────────────────────────────────────────────
  Widget _buildDesktopSliver(CartProvider cart, Color accentColor) {
    return SliverToBoxAdapter(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1140),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 28, 28, 100),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    children: [
                      ...List.generate(
                        cart.cartItems.length,
                            (i) => _CartItemCard(
                          item: cart.cartItems[i],
                          accentColor: accentColor,
                          index: i,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(
                  flex: 4,
                  child: StickySummaryCard(
                    cart: cart,
                    accentColor: accentColor,
                    onCheckout: () =>
                        _startCheckout(context, cart, accentColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── MOBILE ──────────────────────────────────────────────────────────────────
  Widget _buildMobileSliver(CartProvider cart, Color accentColor) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 180),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, i) => _CartItemCard(
            item: cart.cartItems[i],
            accentColor: accentColor,
            index: i,
          ),
          childCount: cart.cartItems.length,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CART ITEM CARD
// ═══════════════════════════════════════════════════════════════════════════════

class _CartItemCard extends StatefulWidget {
  final dynamic item;
  final Color accentColor;
  final int index;

  const _CartItemCard({
    required this.item,
    required this.accentColor,
    required this.index,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _fadeSlide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + widget.index * 80),
    );
    _fadeSlide = CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return FadeTransition(
      opacity: _fadeSlide,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(_fadeSlide),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8EAF0), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Product image
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F8FC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8EAF0)),
                    image: DecorationImage(
                      image: widget.item.product.media[0].startsWith('http')
                          ? NetworkImage(widget.item.product.media[0])
                      as ImageProvider
                          : AssetImage(widget.item.product.media[0]),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.product.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D1B2A),
                          letterSpacing: -0.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 13,
                            color: Colors.green.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'In Stock',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '₹${widget.item.product.price}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: widget.accentColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),

                // Quantity control
                _QuantityControl(
                  quantity: widget.item.quantity,
                  accentColor: widget.accentColor,
                  onDecrease: () => cart.decreaseQuantity(widget.item.product.id),
                  onIncrease: () => cart.increaseQuantity(widget.item.product.id),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  final int quantity;
  final Color accentColor;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QuantityControl({
    required this.quantity,
    required this.accentColor,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0E4EF), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: Icons.add_rounded,
            color: accentColor,
            onTap: onIncrease,
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 15,
                color: Color(0xFF0D1B2A),
              ),
            ),
          ),
          _QtyButton(
            icon: quantity > 1 ? Icons.remove_rounded : Icons.delete_outline_rounded,
            color: quantity > 1 ? const Color(0xFF8A95A3) : Colors.red.shade400,
            onTap: onDecrease,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QtyButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_QtyButton> createState() => _QtyButtonState();
}

class _QtyButtonState extends State<_QtyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        width: 40,
        height: 36,
        decoration: BoxDecoration(
          color: _pressed ? widget.color.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(widget.icon, size: 17, color: widget.color),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  ORDER SUMMARY CARD (DESKTOP)
// ═══════════════════════════════════════════════════════════════════════════════

class StickySummaryCard extends StatelessWidget {
  final CartProvider cart;
  final Color accentColor;
  final VoidCallback onCheckout;

  const StickySummaryCard({
    super.key,
    required this.cart,
    required this.accentColor,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = cart.totalPrice;
    final discountPct = cart.discountPercentage ?? 0.0;
    final isEligible = subtotal >= 499;
    final discountAmount = isEligible ? (subtotal * (discountPct / 100)) : 0.0;
    final finalTotal = subtotal - discountAmount;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE8EAF0)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0D1B2A),
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F2F8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${cart.itemCount} item${cart.itemCount != 1 ? 's' : ''}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8A95A3),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Price rows
            _SummaryRow(
              title: 'Subtotal',
              value: '₹${subtotal.toStringAsFixed(2)}',
            ),
            if (discountPct > 0) ...[
              const SizedBox(height: 14),
              _SummaryRow(
                title: 'Discount ($discountPct%)',
                value: isEligible
                    ? '-₹${discountAmount.toStringAsFixed(2)}'
                    : 'Add ₹${(499 - subtotal).toStringAsFixed(0)} more',
                isDiscount: isEligible,
                isWarning: !isEligible,
              ),
            ],
            const SizedBox(height: 14),
            _SummaryRow(
              title: 'Delivery',
              value: 'FREE',
              isHighlight: true,
            ),

            // Progress bar toward free delivery
            if (subtotal < 499) ...[
              const SizedBox(height: 14),
              _FreeDeliveryProgress(subtotal: subtotal),
            ],

            const SizedBox(height: 20),
            const Divider(color: Color(0xFFEEF0F6), height: 1),
            const SizedBox(height: 20),

            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (discountAmount > 0)
                      Text(
                        '₹${subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFB0B8C4),
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      '₹${finalTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0D1B2A),
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 28),
            _PremiumButton(
              label: 'Secure Checkout',
              color: accentColor,
              onTap: onCheckout,
              icon: Icons.lock_rounded,
            ),
            const SizedBox(height: 18),
            _TrustBadgeRow(),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  MOBILE FLOATING SUMMARY
// ═══════════════════════════════════════════════════════════════════════════════

class _MobileFloatingSummary extends StatelessWidget {
  final CartProvider cart;
  final Color accentColor;
  final VoidCallback onCheckout;

  const _MobileFloatingSummary({
    required this.cart,
    required this.accentColor,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = cart.totalPrice;
    final discountPct = cart.discountPercentage ?? 0.0;
    final isEligible = subtotal >= 499;
    final discountAmount =
    isEligible ? (subtotal * (discountPct / 100)) : 0.0;
    final finalTotal = subtotal - discountAmount;

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(30),
        topRight: Radius.circular(30),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.94),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 28,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            24,
            20,
            24,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDE0EA),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              if (discountAmount > 0)
                _DiscountBanner(discountAmount: discountAmount),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total to Pay',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '₹${finalTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0D1B2A),
                            letterSpacing: -0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _PremiumButton(
                    label: 'Checkout',
                    color: accentColor,
                    onTap: onCheckout,
                    icon: Icons.lock_rounded,
                    compact: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  CHECKOUT WIZARD
// ═══════════════════════════════════════════════════════════════════════════════

class _CheckoutWizardDialog extends StatefulWidget {
  final double finalTotal;
  final Color accentColor;

  const _CheckoutWizardDialog({
    required this.finalTotal,
    required this.accentColor,
  });

  @override
  State<_CheckoutWizardDialog> createState() => _CheckoutWizardDialogState();
}

class _CheckoutWizardDialogState extends State<_CheckoutWizardDialog>
    with SingleTickerProviderStateMixin {
  int _currentStep = 0;
  String _selectedCountryCode = '+91';
  bool _otpSent = false;
  bool _isLoading = false;
  String _selectedPayment = 'card';

  late AnimationController _stepAnim;

  final _steps = ['Verify', 'Address', 'Payment'];

  @override
  void initState() {
    super.initState();
    _stepAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..forward();
  }

  @override
  void dispose() {
    _stepAnim.dispose();
    super.dispose();
  }

  void _nextStep() async {
    if (_currentStep == 0 && !_otpSent) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 1300));
      setState(() {
        _isLoading = false;
        _otpSent = true;
      });
      return;
    }

    if (_currentStep == 2) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 2));
      setState(() => _isLoading = false);
    }

    _stepAnim.forward(from: 0);
    setState(() => _currentStep++);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 460,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 60,
                offset: const Offset(0, 16),
              ),
              BoxShadow(
                color: widget.accentColor.withOpacity(0.08),
                blurRadius: 40,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_currentStep < 3) _buildWizardHeader(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 320),
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0.05, 0),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: _buildCurrentStep(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWizardHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: const Border(
            bottom: BorderSide(color: Color(0xFFEEF0F6), width: 1)),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(_steps.length, (i) {
              final isDone = i < _currentStep;
              final isActive = i == _currentStep;
              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          // Step circle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 32,
                            height: 32,
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isDone
                                  ? const Color(0xFF10b981)
                                  : isActive
                                  ? widget.accentColor
                                  : const Color(0xFFEEF0F6),
                              boxShadow: isActive
                                  ? [
                                BoxShadow(
                                  color: widget.accentColor
                                      .withOpacity(0.35),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                )
                              ]
                                  : [],
                            ),
                            child: Center(
                              child: isDone
                                  ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16)
                                  : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white
                                      : const Color(0xFFB0B8C4),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            _steps[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isActive || isDone
                                  ? const Color(0xFF0D1B2A)
                                  : const Color(0xFFB0B8C4),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < _steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 22),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(1),
                            color: i < _currentStep
                                ? const Color(0xFF10b981)
                                : const Color(0xFFEEF0F6),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildAuthStep();
      case 1:
        return _buildAddressStep();
      case 2:
        return _buildPaymentStep();
      case 3:
        return _buildSuccessStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ── STEP 1: AUTH ─────────────────────────────────────────────────────────────
  Widget _buildAuthStep() {
    return Column(
      key: const ValueKey('step0'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildStepHeader(
            icon: Icons.shield_outlined,
            title: 'Verify Identity',
            subtitle: "We'll send an OTP to confirm your number."
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _CountryCodePicker(
              value: _selectedCountryCode,
              accentColor: widget.accentColor,
              onChanged: (v) => setState(() => _selectedCountryCode = v!),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StyledTextField(
                hint: 'Mobile Number',
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                accentColor: widget.accentColor,
              ),
            ),
          ],
        ),
        if (_otpSent) ...[
          const SizedBox(height: 16),
          _OtpInputRow(accentColor: widget.accentColor),
        ],
        const SizedBox(height: 28),
        _PrimaryActionButton(
          label: _otpSent ? 'Verify & Continue →' : 'Send OTP',
          isLoading: _isLoading,
          color: widget.accentColor,
          onTap: _nextStep,
          icon: _otpSent ? null : Icons.send_rounded,
        ),
        const SizedBox(height: 16),
        _EncryptionNote(),
      ],
    );
  }

  // ── STEP 2: ADDRESS ──────────────────────────────────────────────────────────
  Widget _buildAddressStep() {
    return Column(
      key: const ValueKey('step1'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildStepHeader(
          icon: Icons.location_on_outlined,
          title: 'Shipping Details',
          subtitle: 'Where should we deliver?',
        ),
        const SizedBox(height: 24),
        _StyledTextField(
          hint: 'Full Name',
          icon: Icons.person_outline_rounded,
          accentColor: widget.accentColor,
        ),
        const SizedBox(height: 14),
        _StyledTextField(
          hint: 'Flat, Building, Street Address',
          icon: Icons.home_work_outlined,
          maxLines: 2,
          accentColor: widget.accentColor,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StyledTextField(
                hint: 'City',
                icon: Icons.location_city_rounded,
                accentColor: widget.accentColor,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _StyledTextField(
                hint: 'PIN Code',
                icon: Icons.pin_drop_outlined,
                keyboardType: TextInputType.number,
                accentColor: widget.accentColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        _PrimaryActionButton(
          label: 'Save & Continue →',
          isLoading: _isLoading,
          color: widget.accentColor,
          onTap: _nextStep,
        ),
      ],
    );
  }

  // ── STEP 3: PAYMENT ──────────────────────────────────────────────────────────
  Widget _buildPaymentStep() {
    return Column(
      key: const ValueKey('step2'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildStepHeader(
          icon: Icons.payments_outlined,
          title: 'Payment Method',
          subtitle: 'All transactions are 256-bit encrypted.',
        ),
        const SizedBox(height: 20),
        _PaymentOption(
          id: 'card',
          title: 'Credit / Debit Card',
          subtitle: 'Visa, Mastercard, RuPay',
          icon: Icons.credit_card_rounded,
          badge: 'Fastest',
          badgeColor: const Color(0xFFFF9500),
          selectedId: _selectedPayment,
          accentColor: widget.accentColor,
          onTap: () => setState(() => _selectedPayment = 'card'),
        ),
        const SizedBox(height: 10),
        _PaymentOption(
          id: 'upi',
          title: 'UPI Payment',
          subtitle: 'GPay, PhonePe, Paytm',
          icon: Icons.qr_code_scanner_rounded,
          selectedId: _selectedPayment,
          accentColor: widget.accentColor,
          onTap: () => setState(() => _selectedPayment = 'upi'),
        ),
        const SizedBox(height: 10),
        _PaymentOption(
          id: 'cod',
          title: 'Cash on Delivery',
          subtitle: 'Pay at your doorstep',
          icon: Icons.local_shipping_outlined,
          selectedId: _selectedPayment,
          accentColor: widget.accentColor,
          onTap: () => setState(() => _selectedPayment = 'cod'),
        ),
        const SizedBox(height: 28),
        _PrimaryActionButton(
          label: 'Pay ₹${widget.finalTotal.toStringAsFixed(0)} Securely',
          isLoading: _isLoading,
          color: widget.accentColor,
          onTap: _nextStep,
          icon: Icons.lock_rounded,
        ),
      ],
    );
  }

  // ── STEP 4: SUCCESS ──────────────────────────────────────────────────────────
  Widget _buildSuccessStep() {
    return Column(
      key: const ValueKey('step3'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        _SuccessAnimation(color: widget.accentColor),
        const SizedBox(height: 24),
        const Text(
          'Order Confirmed! 🎉',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0D1B2A),
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Order #GD-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}\nhas been placed successfully.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey.shade500,
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          margin: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF86EFAC), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_shipping_outlined,
                  color: Color(0xFF16A34A), size: 18),
              const SizedBox(width: 8),
              Text(
                'Expected delivery: 2–4 business days',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF16A34A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF0F2F8),
              foregroundColor: const Color(0xFF0D1B2A),
              padding: const EdgeInsets.symmetric(vertical: 18),
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Return to Home',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: widget.accentColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: widget.accentColor, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D1B2A),
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(Icons.close_rounded, color: Colors.grey.shade400, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  SUPPORTING WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _TrustBadgeRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _TrustBadge(icon: Icons.lock_outline_rounded, label: '256-bit SSL'),
        const SizedBox(width: 8),
        _TrustBadge(icon: Icons.verified_user_outlined, label: 'Secure Pay'),
      ],
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9F4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF86EFAC).withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: const Color(0xFF16A34A)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF16A34A),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(0.4 * _anim.value),
              blurRadius: 8 * _anim.value,
              spreadRadius: 2 * _anim.value,
            )
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Icon(icon, size: 16, color: const Color(0xFF0D1B2A)),
      ),
    );
  }
}

class _PremiumButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;
  final bool compact;

  const _PremiumButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.icon,
    this.compact = false,
  });

  @override
  State<_PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<_PremiumButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        transform: Matrix4.identity()
          ..scale(_pressed ? 0.97 : 1.0),
        padding: widget.compact
            ? const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
            : const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              widget.color,
              Color.lerp(widget.color, Colors.black, 0.15)!,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(_pressed ? 0.2 : 0.38),
              blurRadius: _pressed ? 8 : 20,
              offset: Offset(0, _pressed ? 2 : 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: widget.compact
              ? MainAxisAlignment.start
              : MainAxisAlignment.center,
          mainAxisSize: widget.compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, color: Colors.white, size: 17),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final Color color;
  final VoidCallback onTap;
  final IconData? icon;

  const _PrimaryActionButton({
    required this.label,
    required this.isLoading,
    required this.color,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: isLoading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0D1B2A),
          disabledBackgroundColor: const Color(0xFF0D1B2A).withOpacity(0.5),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 0,
        ),
        child: isLoading
            ? SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            color: Colors.white.withOpacity(0.8),
            strokeWidth: 2.5,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyledTextField extends StatelessWidget {
  final String hint;
  final IconData? icon;
  final int maxLines;
  final TextInputType? keyboardType;
  final Color accentColor;

  const _StyledTextField({
    required this.hint,
    required this.accentColor,
    this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
        color: Color(0xFF0D1B2A),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontWeight: FontWeight.w400,
          fontSize: 14,
        ),
        prefixIcon: icon != null
            ? Icon(icon, color: Colors.grey.shade400, size: 18)
            : null,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE8EAF0), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 2),
        ),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      ),
    );
  }
}

class _CountryCodePicker extends StatelessWidget {
  final String value;
  final Color accentColor;
  final ValueChanged<String?> onChanged;

  const _CountryCodePicker({
    required this.value,
    required this.accentColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE8EAF0), width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.expand_more_rounded,
              size: 16, color: Color(0xFF8A95A3)),
          items: ['+91', '+1', '+44', '+61']
              .map((c) => DropdownMenuItem(
            value: c,
            child: Text(
              c,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: Color(0xFF0D1B2A),
              ),
            ),
          ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _OtpInputRow extends StatelessWidget {
  final Color accentColor;
  const _OtpInputRow({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.info_outline_rounded,
                size: 14, color: Colors.green.shade500),
            const SizedBox(width: 6),
            Text(
              'OTP sent! Check your messages.',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.green.shade600,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _StyledTextField(
          hint: 'Enter 6-digit OTP',
          icon: Icons.password_rounded,
          keyboardType: TextInputType.number,
          accentColor: accentColor,
        ),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? badge;
  final Color? badgeColor;
  final String selectedId;
  final Color accentColor;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selectedId,
    required this.accentColor,
    required this.onTap,
    this.badge,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedId == id;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withOpacity(0.04) : const Color(0xFFF8FAFC),
          border: Border.all(
            color: isSelected ? accentColor : const Color(0xFFE8EAF0),
            width: isSelected ? 2 : 1.5,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
            BoxShadow(
              color: accentColor.withOpacity(0.10),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor.withOpacity(0.12)
                    : const Color(0xFFEEF0F6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? accentColor : const Color(0xFF8A95A3),
                size: 22,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: isSelected
                              ? const Color(0xFF0D1B2A)
                              : const Color(0xFF4A5568),
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: badgeColor!.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            badge!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: badgeColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8A95A3),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? accentColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? accentColor : const Color(0xFFDDE0EA),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                  color: Colors.white, size: 13)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _EncryptionNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline_rounded,
            size: 13, color: Colors.grey.shade400),
        const SizedBox(width: 5),
        Text(
          'Your data is end-to-end encrypted',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade400,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _DiscountBanner extends StatelessWidget {
  final double discountAmount;
  const _DiscountBanner({required this.discountAmount});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.local_offer_rounded,
              color: Color(0xFF16A34A), size: 15),
          const SizedBox(width: 8),
          Text(
            'Discount Applied: -₹${discountAmount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Color(0xFF16A34A),
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _FreeDeliveryProgress extends StatelessWidget {
  final double subtotal;
  const _FreeDeliveryProgress({required this.subtotal});

  @override
  Widget build(BuildContext context) {
    final progress = (subtotal / 499).clamp(0.0, 1.0);
    final remaining = 499 - subtotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFFEEF0F6),
            valueColor: AlwaysStoppedAnimation<Color>(
                remaining < 200 ? Colors.orange : const Color(0xFF8A95A3)),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Add ₹${remaining.toStringAsFixed(0)} more for FREE delivery',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF8A95A3),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AnimatedCartIllustration extends StatefulWidget {
  final Color color;
  const _AnimatedCartIllustration({required this.color});

  @override
  State<_AnimatedCartIllustration> createState() =>
      _AnimatedCartIllustrationState();
}

class _AnimatedCartIllustrationState extends State<_AnimatedCartIllustration>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, -6 * math.sin(_anim.value * math.pi)),
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.15),
                blurRadius: 40,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Icon(
            Icons.shopping_cart_outlined,
            size: 56,
            color: widget.color.withOpacity(0.35),
          ),
        ),
      ),
    );
  }
}

class _SuccessAnimation extends StatefulWidget {
  final Color color;
  const _SuccessAnimation({required this.color});

  @override
  State<_SuccessAnimation> createState() => _SuccessAnimationState();
}

class _SuccessAnimationState extends State<_SuccessAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _scale = CurvedAnimation(parent: _anim, curve: Curves.elasticOut);
    _opacity = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF0FDF4),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10b981).withOpacity(0.25),
                blurRadius: 32,
                spreadRadius: 4,
              )
            ],
          ),
          child: const Icon(
            Icons.check_rounded,
            color: Color(0xFF10b981),
            size: 48,
          ),
        ),
      ),
    );
  }
}

// ── Summary Row ──────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final String title;
  final String value;
  final bool isHighlight;
  final bool isDiscount;
  final bool isWarning;

  const _SummaryRow({
    required this.title,
    required this.value,
    this.isHighlight = false,
    this.isDiscount = false,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color valueColor = isHighlight
        ? const Color(0xFF16A34A)
        : isDiscount
        ? const Color(0xFF16A34A)
        : isWarning
        ? Colors.orange.shade600
        : const Color(0xFF0D1B2A);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF8A95A3),
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: valueColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}