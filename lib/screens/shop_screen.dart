import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../models/product.dart';
import '../widgets/animated_item.dart';
import '../widgets/product_detail_sheet.dart';

enum SortOption { none, priceAsc, priceDesc, nameAsc, nameDesc }

class ShopScreen extends StatefulWidget {
  final AppState state;
  const ShopScreen({super.key, required this.state});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategory; // null = الكل
  double _minPrice = 0;
  double _maxPrice = 9999;
  double _maxPriceLimit = 9999;
  SortOption _sortOption = SortOption.none;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _searchQuery = _searchController.text.trim());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _getFilteredSorted(List<Product> products) {
    var list = products.where((p) {
      final matchSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchCat =
          _selectedCategory == null || p.category == _selectedCategory;
      final matchPrice = p.price >= _minPrice && p.price <= _maxPrice;
      return matchSearch && matchCat && matchPrice;
    }).toList();

    switch (_sortOption) {
      case SortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortOption.nameDesc:
        list.sort((a, b) => b.name.compareTo(a.name));
        break;
      case SortOption.none:
        break;
    }
    return list;
  }

  void _showProductDetail(BuildContext context, Product product) {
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
          state: widget.state,
        ),
      ),
    );
  }

  void _showFilterSheet(
      BuildContext context, List<Map<String, dynamic>> categories) {
    final theme = Theme.of(context);
    double tmpMin = _minPrice;
    double tmpMax = _maxPrice;
    String? tmpCat = _selectedCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModal) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              left: 20,
              right: 20,
              top: 18,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'الفلاتر',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Category Filter
                  Text(
                    'القسم',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _categoryChip(
                          label: 'الكل',
                          selected: tmpCat == null,
                          primary: theme.colorScheme.primary,
                          onTap: () => setModal(() => tmpCat = null),
                        ),
                        ...categories.map((cat) {
                          final id = cat['id']?.toString() ?? '';
                          final name = cat['name']?.toString() ?? '';
                          return _categoryChip(
                            label: name,
                            selected: tmpCat == id,
                            primary: theme.colorScheme.primary,
                            onTap: () => setModal(() => tmpCat = id),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Price Range Filter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'نطاق السعر',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      Text(
                        '${tmpMin.toStringAsFixed(0)} - ${tmpMax.toStringAsFixed(0)} ريال',
                        style: TextStyle(
                          fontSize: 13,
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: RangeValues(tmpMin, tmpMax),
                    min: 0,
                    max: _maxPriceLimit,
                    divisions: 100,
                    activeColor: theme.colorScheme.primary,
                    inactiveColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                    onChanged: (v) {
                      setModal(() {
                        tmpMin = v.start;
                        tmpMax = v.end;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // Apply / Reset
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: theme.colorScheme.primary),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () {
                            setModal(() {
                              tmpMin = 0;
                              tmpMax = _maxPriceLimit;
                              tmpCat = null;
                            });
                          },
                          child: Text(
                            'إعادة تعيين',
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () {
                            setState(() {
                              _minPrice = tmpMin;
                              _maxPrice = tmpMax;
                              _selectedCategory = tmpCat;
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text(
                            'تطبيق',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void _showSortSheet(BuildContext context) {
    final theme = Theme.of(context);
    final options = [
      (SortOption.none, 'الافتراضي', Icons.sort_rounded),
      (SortOption.priceAsc, 'السعر: من الأقل للأعلى', Icons.arrow_upward_rounded),
      (SortOption.priceDesc, 'السعر: من الأعلى للأقل', Icons.arrow_downward_rounded),
      (SortOption.nameAsc, 'الاسم: أ - ي', Icons.sort_by_alpha_rounded),
      (SortOption.nameDesc, 'الاسم: ي - أ', Icons.sort_by_alpha_rounded),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'ترتيب حسب',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            ...options.map((opt) {
              final isSelected = _sortOption == opt.$1;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  opt.$3,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : Colors.grey.shade600,
                ),
                title: Text(
                  opt.$2,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : Colors.grey.shade800,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded,
                        color: theme.colorScheme.primary)
                    : null,
                onTap: () {
                  setState(() => _sortOption = opt.$1);
                  Navigator.pop(ctx);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip({
    required String label,
    required bool selected,
    required Color primary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? primary : primary.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: selected ? Colors.white : primary,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('التسوق'),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, child) {
            final allProducts = widget.state.allProducts;

            // Compute max price dynamically
            if (allProducts.isNotEmpty) {
              final computedMax = allProducts
                  .map((p) => p.price)
                  .reduce((a, b) => a > b ? a : b);
              if (computedMax > _maxPriceLimit) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  setState(() {
                    _maxPriceLimit = computedMax + 10;
                    _maxPrice = _maxPriceLimit;
                  });
                });
              }
            }

            final filtered = _getFilteredSorted(allProducts);
            final categories = widget.state.categories;
            final hasActiveFilter = _selectedCategory != null ||
                _minPrice > 0 ||
                _maxPrice < _maxPriceLimit;

            return Column(
              children: [
                // ─── Search Bar + Sort + Filter ───
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Column(
                    children: [
                      // Search Field
                      Container(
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
                        child: TextField(
                          controller: _searchController,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'ابحث عن منتج...',
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade400,
                            ),
                            prefixIcon: Icon(Icons.search_rounded,
                                color: theme.colorScheme.primary),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: Icon(Icons.clear_rounded,
                                        color: Colors.grey.shade500),
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Filter + Sort Buttons Row
                      Row(
                        children: [
                          // Filter Button
                          Expanded(
                            child: _actionButton(
                              icon: Icons.tune_rounded,
                              label: 'فلترة',
                              active: hasActiveFilter,
                              color: theme.colorScheme.primary,
                              onTap: () =>
                                  _showFilterSheet(context, categories),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Sort Button
                          Expanded(
                            child: _actionButton(
                              icon: Icons.sort_rounded,
                              label: _sortLabel(),
                              active: _sortOption != SortOption.none,
                              color: theme.colorScheme.primary,
                              onTap: () => _showSortSheet(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ─── Results Count ───
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${filtered.length} منتج',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // ─── Grid ───
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off_rounded,
                                  size: 64,
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.3)),
                              const SizedBox(height: 12),
                              Text(
                                'لا توجد منتجات مطابقة',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final product = filtered[index];
                            return AnimatedItem(
                              index: index,
                              child: GestureDetector(
                                onTap: () =>
                                    _showProductDetail(context, product),
                                child: _ProductCard(
                                  product: product,
                                  state: widget.state,
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _sortLabel() {
    switch (_sortOption) {
      case SortOption.priceAsc:
        return 'السعر ↑';
      case SortOption.priceDesc:
        return 'السعر ↓';
      case SortOption.nameAsc:
        return 'أ → ي';
      case SortOption.nameDesc:
        return 'ي → أ';
      case SortOption.none:
        return 'ترتيب';
    }
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required bool active,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? color : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: active ? Colors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable Product Card ───
class _ProductCard extends StatelessWidget {
  final dynamic product;
  final AppState state;
  const _ProductCard({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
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
                      mainAxisAlignment: MainAxisAlignment.center,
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
                      fontSize: 14, fontWeight: FontWeight.bold),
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
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    onPressed: () => state.addToCart(product),
                    child: const Text('إضافة',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          // Favorite button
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
                    onTap: () => state.toggleFavorite(product),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: state.isFavorite(product)
                            ? Colors.red.withValues(alpha: 0.1)
                            : Colors.grey.withValues(alpha: 0.1),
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
    );
  }

  Widget _placeholderIcon(BuildContext context) {
    return Container(
      height: 80,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.shopping_bag_rounded,
        size: 40,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
      ),
    );
  }
}
