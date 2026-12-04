import 'package:flutter/material.dart';
import '../models/product.dart';
import '../screens/cart_screen.dart';
import '../state/app_state.dart';

class ProductDetailSheet extends StatefulWidget {
  final Product product;
  final AppState state;

  const ProductDetailSheet({
    super.key,
    required this.product,
    required this.state,
  });

  @override
  State<ProductDetailSheet> createState() => _ProductDetailSheetState();
}

class _ProductDetailSheetState extends State<ProductDetailSheet> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showFullscreenImage(int initialIndex) {
    showDialog(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: widget.product.images.length,
              controller: PageController(initialPage: initialIndex),
              itemBuilder: (ctx, idx) => InteractiveViewer(
                child: Image.network(
                  widget.product.images[idx],
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(dialogCtx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Returns suggested products from the same category (excluding current product).
  /// Falls back to any other products if same-category is empty.
  List<Product> _getSuggestedProducts() {
    final all = widget.state.allProducts;
    final current = widget.product;

    // Same category first
    var suggestions = all
        .where((p) => p.id != current.id && p.category == current.category)
        .toList();

    // If fewer than 3, supplement with products from other categories
    if (suggestions.length < 3) {
      final others = all
          .where((p) =>
              p.id != current.id && p.category != current.category)
          .toList();
      suggestions = [...suggestions, ...others];
    }

    return suggestions.take(6).toList();
  }

  void _showProductDetail(Product product) {
    Navigator.pop(context); // close current sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, __) => ProductDetailSheet(
          product: product,
          state: widget.state,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final hasImages = product.images.isNotEmpty;
    final hasNotes = product.notes != null && product.notes!.isNotEmpty;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final secondaryColor = theme.colorScheme.secondary;
    final originalPrice = (product.price * 1.25);

    return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              // Top Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 6),
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Hero Image Carousel
                      SizedBox(
                        height: 300,
                        child: hasImages
                            ? Stack(
                                children: [
                                  PageView.builder(
                                    controller: _pageController,
                                    itemCount: product.images.length,
                                    onPageChanged: (i) =>
                                        setState(() => _currentPage = i),
                                    itemBuilder: (context, i) {
                                      return GestureDetector(
                                        onTap: () => _showFullscreenImage(i),
                                        child: Image.network(
                                          product.images[i],
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            color: primaryColor.withValues(
                                                alpha: 0.08),
                                            child: Icon(
                                              Icons.shopping_bag_rounded,
                                              size: 90,
                                              color: primaryColor.withValues(
                                                  alpha: 0.3),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  // Image Counter Badge
                                  Positioned(
                                    bottom: 14,
                                    right: 16,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.black.withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                              Icons.photo_library_rounded,
                                              size: 13,
                                              color: Colors.white),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${_currentPage + 1} / ${product.images.length}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Favorite Heart
                                  Positioned(
                                    top: 14,
                                    left: 16,
                                    child: ListenableBuilder(
                                      listenable: widget.state,
                                      builder: (context, _) {
                                        final isFav = widget.state
                                            .isFavorite(product);
                                        return GestureDetector(
                                          onTap: () => widget.state
                                              .toggleFavorite(product),
                                          child: Container(
                                            padding: const EdgeInsets.all(10),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.9),
                                              shape: BoxShape.circle,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.12),
                                                  blurRadius: 10,
                                                )
                                              ],
                                            ),
                                            child: Icon(
                                              isFav
                                                  ? Icons.favorite_rounded
                                                  : Icons
                                                      .favorite_outline_rounded,
                                              color: isFav
                                                  ? Colors.redAccent
                                                  : Colors.grey.shade700,
                                              size: 22,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              )
                            : Container(
                                color: primaryColor.withValues(alpha: 0.08),
                                alignment: Alignment.center,
                                child: Icon(
                                  Icons.shopping_bag_rounded,
                                  size: 100,
                                  color: primaryColor.withValues(alpha: 0.3),
                                ),
                              ),
                      ),

                      // 2. Horizontal Thumbnails Strip
                      if (hasImages && product.images.length > 1)
                        Container(
                          height: 60,
                          margin: const EdgeInsets.only(
                              top: 10, right: 16, left: 16),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: product.images.length,
                            itemBuilder: (ctx, i) {
                              final isSelected = _currentPage == i;
                              return GestureDetector(
                                onTap: () {
                                  _pageController.animateToPage(
                                    i,
                                    duration:
                                        const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(left: 8),
                                  width: 52,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? secondaryColor
                                          : Colors.transparent,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(product.images[i],
                                        fit: BoxFit.cover),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                      // 3. Flash Sale Banner
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                              colors: [secondaryColor, primaryColor]),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.bolt_rounded,
                                color: Colors.yellowAccent, size: 22),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'تخفيضات البسمة الحصرية',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color:
                                    Colors.white.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'خصم 20% 🔥',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 4. Product Title & Price
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${product.price.toStringAsFixed(0)} ريال',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      color: secondaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    '${originalPrice.toStringAsFixed(0)} ريال',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade400,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            // Ratings row
                            Row(
                              children: [
                                ...List.generate(
                                    5,
                                    (i) => const Icon(Icons.star_rounded,
                                        color: Colors.amber, size: 18)),
                                const SizedBox(width: 6),
                                const Text('4.9',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13)),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '(240+ تقييم)',
                                    style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 28),
                          ],
                        ),
                      ),

                      // 5. Product Notes
                      if (hasNotes)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.description_outlined,
                                      color: primaryColor, size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    'تفاصيل المنتج والملاحظات',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: primaryColor.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: primaryColor.withValues(
                                          alpha: 0.15)),
                                ),
                                child: Text(
                                  product.notes!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.6,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                          ),
                        ),

                      // 6. Shipping & Guarantee
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _featureBadge(
                                Icons.local_shipping_outlined, 'توصيل سريع'),
                            _featureBadge(Icons.assignment_return_outlined,
                                'سهولة في التعامل'),
                            _featureBadge(
                                Icons.verified_outlined, 'أصلي 100%'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 7. ─── Frequently Bought Together ───
                      ListenableBuilder(
                        listenable: widget.state,
                        builder: (context, _) {
                          final suggested = _getSuggestedProducts();
                          if (suggested.isEmpty) return const SizedBox();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            secondaryColor,
                                            primaryColor
                                          ],
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'تُشترى عادةً مع هذا المنتج',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(Icons.shopping_basket_rounded,
                                        color: primaryColor, size: 20),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 200,
                                child: ListView.builder(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  scrollDirection: Axis.horizontal,
                                  itemCount: suggested.length,
                                  physics: const BouncingScrollPhysics(),
                                  itemBuilder: (ctx, i) {
                                    final p = suggested[i];
                                    return _SuggestedProductCard(
                                      product: p,
                                      state: widget.state,
                                      primaryColor: primaryColor,
                                      secondaryColor: secondaryColor,
                                      onTap: () => _showProductDetail(p),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // 8. Bottom Fixed Action Bar
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      // Favorite Toggle
                      ListenableBuilder(
                        listenable: widget.state,
                        builder: (context, _) {
                          final isFav = widget.state.isFavorite(product);
                          return GestureDetector(
                            onTap: () =>
                                widget.state.toggleFavorite(product),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isFav
                                    ? Colors.red.withValues(alpha: 0.1)
                                    : Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_outline_rounded,
                                color: isFav
                                    ? Colors.redAccent
                                    : Colors.grey.shade700,
                                size: 24,
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 12),

                      // Add to Cart Button
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                  color: primaryColor, width: 1.5),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              widget.state.addToCart(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'تمت إضافة ${product.name} للسلة'),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: Icon(Icons.add_shopping_cart_rounded,
                                color: primaryColor, size: 20),
                            label: Text(
                              'السلة',
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Buy Now Button
                      Expanded(
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: [primaryColor, secondaryColor]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () {
                              widget.state.addToCart(product);
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      CartScreen(state: widget.state),
                                ),
                              );
                            },
                            child: const Text(
                              'شراء الآن',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

  Widget _featureBadge(IconData icon, String title) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 22, color: Colors.grey.shade700),
        const SizedBox(height: 4),
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ─── Suggested Product Card (Horizontal List) ───
class _SuggestedProductCard extends StatelessWidget {
  final Product product;
  final AppState state;
  final Color primaryColor;
  final Color secondaryColor;
  final VoidCallback onTap;

  const _SuggestedProductCard({
    required this.product,
    required this.state,
    required this.primaryColor,
    required this.secondaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: product.images.isNotEmpty
                  ? Image.network(
                      product.images.first,
                      height: 100,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),

            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      '${product.price.toStringAsFixed(0)} ريال',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Add button
                    SizedBox(
                      width: double.infinity,
                      height: 28,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () {
                          state.addToCart(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('تمت إضافة ${product.name} للسلة'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                        child: const Icon(Icons.add_rounded,
                            size: 18, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 100,
      color: primaryColor.withValues(alpha: 0.08),
      child: Center(
        child: Icon(
          Icons.shopping_bag_rounded,
          size: 36,
          color: primaryColor.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}
