import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/animated_item.dart';
import '../widgets/product_detail_sheet.dart';

class CategoryProductsScreen extends StatelessWidget {
  final AppState state;
  final String categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.state,
    required this.categoryId,
    required this.categoryName,
  });

  void _showProductDetail(BuildContext context, product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => ProductDetailSheet(
          product: product,
          state: state,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(categoryName),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: state,
          builder: (context, child) {
            final categoryProducts = state.allProducts
                .where((p) => p.category == categoryId)
                .toList();

            if (categoryProducts.isEmpty) {
              return const Center(
                  child: Text('لا يوجد منتجات في هذا القسم حاليا'));
            }

            return GridView.builder(
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.62,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemCount: categoryProducts.length,
              itemBuilder: (context, index) {
                final product = categoryProducts[index];
                return AnimatedItem(
                  index: index,
                  child: GestureDetector(
                    onTap: () => _showProductDetail(context, product),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: product.images.isNotEmpty
                                      ? Image.network(
                                          product.images.first,
                                          height: 95,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _placeholderIcon(context),
                                        )
                                      : _placeholderIcon(context),
                                ),
                                if (product.images.length > 1)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.photo_library_rounded,
                                            size: 11,
                                            color: theme.colorScheme.primary),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${product.images.length} صور',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: theme.colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ريال ${product.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const Spacer(),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          theme.colorScheme.primary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                    ),
                                    onPressed: () =>
                                        state.addToCart(product),
                                    child: const Text('إضافة',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: ListenableBuilder(
                              listenable: state,
                              builder: (context, _) {
                                return Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(50),
                                    onTap: () =>
                                        state.toggleFavorite(product),
                                    child: Container(
                                      padding: const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: state.isFavorite(product)
                                            ? Colors.red.withOpacity(0.1)
                                            : Colors.grey.withOpacity(0.1),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        state.isFavorite(product)
                                            ? Icons.favorite_rounded
                                            : Icons.favorite_outline_rounded,
                                        color: state.isFavorite(product)
                                            ? Colors.red
                                            : Colors.grey.shade600,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _placeholderIcon(BuildContext context) {
    return Container(
      height: 80,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.shopping_bag_rounded,
        size: 40,
        color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
      ),
    );
  }
}
