import 'dart:async';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class AdminState extends ChangeNotifier {
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> orders = [];

  bool isLoading = false;
  StreamSubscription<List<Map<String, dynamic>>>? _ordersSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _categoriesSubscription;
  StreamSubscription<List<Map<String, dynamic>>>? _productsSubscription;

  AdminState() {
    loadAllData();
    _startListeners();
  }

  void _startListeners() {
    _ordersSubscription?.cancel();
    _ordersSubscription = DatabaseHelper.instance.getAllOrdersStream().listen((data) {
      orders = data;
      notifyListeners();
    });

    _categoriesSubscription?.cancel();
    _categoriesSubscription = DatabaseHelper.instance.getCategoriesStream().listen((data) {
      categories = data;
      notifyListeners();
    });

    _productsSubscription?.cancel();
    _productsSubscription = DatabaseHelper.instance.getProductsStream().listen((data) {
      products = data;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    _categoriesSubscription?.cancel();
    _productsSubscription?.cancel();
    super.dispose();
  }

  Future<void> loadAllData() async {
    isLoading = true;
    notifyListeners();

    try {
      final db = DatabaseHelper.instance;
      categories = await db.getCategories();
      products = await db.getProducts();
      orders = await db.getAllOrders();
    } catch (e) {
      debugPrint('Error loading admin data: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  // --- Categories ---
  Future<void> addCategory(String name, String icon) async {
    await DatabaseHelper.instance.insertCategory({'name': name, 'icon': icon});
    await loadAllData();
  }

  Future<void> editCategory(String id, String name, String icon) async {
    await DatabaseHelper.instance.updateCategory({'id': id, 'name': name, 'icon': icon});
    await loadAllData();
  }

  Future<void> deleteCategory(String id) async {
    await DatabaseHelper.instance.deleteCategory(id);
    await loadAllData();
  }

  // --- Products ---
  Future<void> addProduct(
    String name,
    double price,
    String categoryId,
    dynamic imageOrImages, {
    String? notes,
  }) async {
    List<String> imagesList = [];
    String firstImage = '';

    if (imageOrImages is List<String>) {
      imagesList = imageOrImages;
      if (imagesList.isNotEmpty) firstImage = imagesList.first;
    } else if (imageOrImages is String) {
      firstImage = imageOrImages;
      imagesList = [imageOrImages];
    }

    await DatabaseHelper.instance.insertProduct({
      'name': name,
      'price': price,
      'category_id': categoryId,
      'images': imagesList,
      'image': firstImage,
      'notes': notes,
    });
    await loadAllData();
  }

  Future<void> editProduct(
    String id,
    String name,
    double price,
    String categoryId,
    dynamic imageOrImages, {
    String? notes,
  }) async {
    List<String> imagesList = [];
    String firstImage = '';

    if (imageOrImages is List<String>) {
      imagesList = imageOrImages;
      if (imagesList.isNotEmpty) firstImage = imagesList.first;
    } else if (imageOrImages is String) {
      firstImage = imageOrImages;
      imagesList = [imageOrImages];
    }

    await DatabaseHelper.instance.updateProduct({
      'id': id,
      'name': name,
      'price': price,
      'category_id': categoryId,
      'images': imagesList,
      'image': firstImage,
      'notes': notes,
    });
    await loadAllData();
  }

  Future<void> deleteProduct(String id) async {
    await DatabaseHelper.instance.deleteProduct(id);
    await loadAllData();
  }

  // --- Orders ---
  Future<void> updateOrderStatus(String orderId, String status) async {
    await DatabaseHelper.instance.updateOrderStatus(orderId, status);
    await loadAllData();
  }
  
  Future<List<Map<String, dynamic>>> getOrderItems(String orderId) async {
     return await DatabaseHelper.instance.getOrderItems(orderId);
  }
}
