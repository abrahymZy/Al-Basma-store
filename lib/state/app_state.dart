import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../database/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  final List<CartItem> cart = [];
  List<Product> favorites = [];
  List<Product> _allProducts = [];
  List<Product> _bestSellers = [];
  List<Map<String, dynamic>> _categories = [];
  StreamSubscription? _favoritesSubscription;

  AppState() {
    _initDBAndLoadData();
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    super.dispose();
  }

  Future<void> _initDBAndLoadData() async {
    final db = DatabaseHelper.instance;
    // Check if products exist, if not, seed them
    final existingProducts = await db.getProducts();
    if (existingProducts.isEmpty) {
      await _seedMockData();
    }

    final updatedProducts = await db.getProducts();
    _allProducts = updatedProducts.map((p) => Product.fromMap(p)).toList();

    _categories = await db.getCategories();

    final bestSellerMaps = await db.getBestSellingProducts();
    _bestSellers = bestSellerMaps.map((p) => Product.fromMap(p)).toList();

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null) {
      _favoritesSubscription?.cancel();
      _favoritesSubscription = db.getUserFavoritesStream(userId).listen((favoriteIds) {
        favorites = _allProducts.where((p) => favoriteIds.contains(p.id)).toList();
        notifyListeners();
      });
    }

    notifyListeners();
  }

  Future<void> _seedMockData() async {
    final db = DatabaseHelper.instance;
    // Seed items matching old mock data
    final mocks = [
      {'name': 'برجر لحم', 'price': 5.99, 'category_id': 1},
      {'name': 'بيتزا', 'price': 8.50, 'category_id': 1},
      {'name': 'مشروب غازي', 'price': 1.50, 'category_id': 1},
      {'name': 'قهوة', 'price': 2.00, 'category_id': 1},
      {'name': 'آيس كريم', 'price': 3.00, 'category_id': 3},
      {'name': 'كعكة', 'price': 4.50, 'category_id': 3},
    ];
    for (var p in mocks) {
      await db.insertProduct(p);
    }
  }

  List<Map<String, dynamic>> get categories => _categories;
  List<Product> get allProducts => _allProducts;
  List<Product> get bestSellers => _bestSellers;

  void addToCart(Product product) {
    final index = cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      cart[index].quantity++;
    } else {
      cart.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    final index = cart.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      if (cart[index].quantity > 1) {
        cart[index].quantity--;
      } else {
        cart.removeAt(index);
      }
      notifyListeners();
    }
  }

  void toggleFavorite(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return;

    final isFav = isFavorite(product);
    final setFav = !isFav;

    if (setFav) {
      favorites.add(product);
    } else {
      favorites.removeWhere((p) => p.id == product.id);
    }
    notifyListeners();
    
    await DatabaseHelper.instance.toggleUserFavorite(userId, product.id, setFav);
  }

  bool isFavorite(Product product) {
    return favorites.contains(product);
  }

  Future<void> checkout() async {
    if (cart.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId == null) return; // Or throw error

    final userName = prefs.getString('user_name') ?? 'مستخدم';
    final userPhone = prefs.getString('user_phone') ?? '';

    final totalAmount = cart.fold(
      0.0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
    final items = cart
        .map(
          (item) => {
            'product_id': item.product.id,
            'product_name': item.product.name,
            'quantity': item.quantity,
            'price': item.product.price,
          },
        )
        .toList();

    await DatabaseHelper.instance.createOrder(
      userId,
      userName,
      userPhone,
      totalAmount,
      items,
    );

    cart.clear();
    notifyListeners();
  }
}
