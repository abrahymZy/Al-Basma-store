import 'dart:io';
import 'package:flutter/material.dart';
import '../../state/admin_state.dart';
import '../../services/upload_service.dart';
import '../add_product_screen.dart';

class ManageProductsScreen extends StatefulWidget {
  final AdminState state;

  const ManageProductsScreen({super.key, required this.state});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _notesController = TextEditingController();
  final UploadService _uploadService = UploadService();
  String? _selectedCategory;

  void _showAddProductScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AddProductScreen()),
    );
  }

  void _showEditDialog(Map<String, dynamic> product) {
    _nameController.text = product['name'] ?? '';
    _priceController.text = product['price']?.toString() ?? '';
    _notesController.text = product['notes']?.toString() ?? '';
    _selectedCategory = product['category_id'] ??
        (widget.state.categories.isNotEmpty ? widget.state.categories.first['id'] : null);

    List<String> existingImages = [];
    if (product['images'] != null && product['images'] is List) {
      existingImages = List<String>.from(product['images']);
    } else if (product['image'] != null && product['image'].toString().startsWith('http')) {
      existingImages = [product['image'].toString()];
    }

    List<File> selectedNewImages = [];
    bool isUploading = false;

    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text('تعديل المنتج ✨', textAlign: TextAlign.center),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _nameController,
                      enabled: !isUploading,
                      decoration: const InputDecoration(
                        labelText: 'اسم المنتج',
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _priceController,
                      enabled: !isUploading,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'السعر (ريال)',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.state.categories.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        items: widget.state.categories.map((c) {
                          return DropdownMenuItem<String>(
                            value: c['id'].toString(),
                            child: Text(c['name'] ?? ''),
                          );
                        }).toList(),
                        onChanged: isUploading ? null : (val) => setState(() => _selectedCategory = val),
                        decoration: const InputDecoration(labelText: 'القسم', prefixIcon: Icon(Icons.category_outlined)),
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notesController,
                      enabled: !isUploading,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'الملاحظات والمواصفات',
                        hintText: 'مثال: المقاسات، نوع القماش، تفاصيل الإستخدام...',
                        prefixIcon: Icon(Icons.notes_rounded),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Existing Images section
                    if (existingImages.isNotEmpty) ...[
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text('الصور الحالية:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: existingImages.length,
                          itemBuilder: (ctx, idx) => Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                width: 65,
                                height: 65,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(existingImages[idx], fit: BoxFit.cover),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 10,
                                child: GestureDetector(
                                  onTap: isUploading ? null : () => setState(() => existingImages.removeAt(idx)),
                                  child: Container(
                                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // Selected New Local Files section
                    if (selectedNewImages.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text('الصور الجديدة المحددة:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.purple)),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedNewImages.length,
                          itemBuilder: (ctx, idx) => Stack(
                            children: [
                              Container(
                                margin: const EdgeInsets.only(left: 8),
                                width: 65,
                                height: 65,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Theme.of(context).colorScheme.primary),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(selectedNewImages[idx], fit: BoxFit.cover),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 10,
                                child: GestureDetector(
                                  onTap: isUploading ? null : () => setState(() => selectedNewImages.removeAt(idx)),
                                  child: Container(
                                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: isUploading
                          ? null
                          : () async {
                              final picked = await _uploadService.pickMultipleImages();
                              if (picked.isNotEmpty) {
                                setState(() => selectedNewImages.addAll(picked));
                              }
                            },
                      icon: const Icon(Icons.add_photo_alternate_rounded),
                      label: const Text('إضافة صور جديدة'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isUploading ? null : () => Navigator.of(context).pop(),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isUploading
                      ? null
                      : () async {
                          final name = _nameController.text.trim();
                          final priceStr = _priceController.text.trim();
                          final notes = _notesController.text.trim();
                          final price = double.tryParse(priceStr) ?? 0.0;

                          if (name.isEmpty || _selectedCategory == null || price <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('الرجاء إدخال اسم وسعر صالحين والقسم.')),
                            );
                            return;
                          }

                          final messenger = ScaffoldMessenger.of(context);
                          final nav = Navigator.of(context);

                          setState(() => isUploading = true);

                          try {
                            List<String> finalUrls = List<String>.from(existingImages);

                            if (selectedNewImages.isNotEmpty) {
                              final uploadedUrls =
                                  await _uploadService.uploadMultipleToImageKit(selectedNewImages);
                              finalUrls.addAll(uploadedUrls);
                            }

                            await widget.state.editProduct(
                              product['id'],
                              name,
                              price,
                              _selectedCategory!,
                              finalUrls,
                              notes: notes.isNotEmpty ? notes : null,
                            );

                            _nameController.clear();
                            _priceController.clear();
                            _notesController.clear();

                            nav.pop();
                            messenger.showSnackBar(
                              const SnackBar(content: Text('تم تحديث المنتج بنجاح! ✨')),
                            );
                          } catch (e) {
                            setState(() => isUploading = false);
                            messenger.showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        },
                  child: isUploading
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('حفظ التعديلات'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة المنتجات وتعديل الأسعار')),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListenableBuilder(
          listenable: widget.state,
          builder: (context, child) {
            final products = widget.state.products;
            if (products.isEmpty) {
              return const Center(child: Text('لا يوجد منتجات حالياً.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final prod = products[index];
                final List<dynamic> images = prod['images'] is List ? prod['images'] : [];
                final hasImage = (images.isNotEmpty && images.first.toString().startsWith('http')) ||
                    (prod['image'] != null && prod['image'].toString().startsWith('http'));

                final String imageUrl = images.isNotEmpty
                    ? images.first.toString()
                    : (prod['image']?.toString() ?? '');

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 55,
                        height: 55,
                        color: primaryColor.withValues(alpha: 0.08),
                        child: hasImage
                            ? Image.network(imageUrl, fit: BoxFit.cover)
                            : Icon(Icons.shopping_bag_rounded, color: primaryColor),
                      ),
                    ),
                    title: Text(
                      prod['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          '${prod['price']} ريال ${images.length > 1 ? "• (${images.length} صور)" : ""}',
                          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                        if (prod['notes'] != null && prod['notes'].toString().isNotEmpty)
                          Text(
                            'الملاحظات: ${prod['notes']}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.blue),
                          onPressed: () => _showEditDialog(prod),
                          tooltip: 'تعديل',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                          onPressed: () => widget.state.deleteProduct(prod['id']),
                          tooltip: 'حذف',
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddProductScreen,
        backgroundColor: primaryColor,
        icon: const Icon(Icons.add_photo_alternate_rounded, color: Colors.white),
        label: const Text('إضافة منتج جديد', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
