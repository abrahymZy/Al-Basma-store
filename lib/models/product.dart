import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final IconData? icon;
  final String category;
  final bool isBestSeller;
  final List<String> images;
  final String? notes;

  // Backwards compatibility: first image or null
  String? get image => images.isNotEmpty ? images.first : null;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.icon,
    this.category = 'عام',
    this.isBestSeller = false,
    List<String>? images,
    this.notes,
  }) : images = images ?? [];

  factory Product.fromMap(Map<String, dynamic> map) {
    // Support both old 'image' (String) and new 'images' (List)
    List<String> imagesList = [];
    if (map['images'] != null && map['images'] is List) {
      imagesList = List<String>.from(map['images']);
    } else if (map['imageUrl'] != null && map['imageUrl'].toString().isNotEmpty) {
      imagesList = [map['imageUrl'].toString()];
    } else if (map['image'] != null && map['image'].toString().isNotEmpty) {
      imagesList = [map['image'].toString()];
    }

    return Product(
      id: map['id'].toString(),
      name: map['name'] ?? '',
      price: map['price']?.toDouble() ?? 0.0,
      icon: Icons.shopping_bag,
      category: map['category_id']?.toString() ?? 'عام',
      isBestSeller: true,
      images: imagesList,
      notes: map['notes']?.toString(),
    );
  }
}
