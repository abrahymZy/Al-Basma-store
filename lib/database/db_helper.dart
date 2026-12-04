import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DatabaseHelper._init() {
    _db.settings = const Settings(persistenceEnabled: true);
  }

  // --- User Operations ---
  Future<Map<String, dynamic>?> loginOrRegisterUser(
    String name,
    String phone,
    String userCode,
  ) async {
    final query = await _db
        .collection('users')
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();

    bool isAdminLogin = (name.toLowerCase() == 'admin' && phone == '00000000');

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final data = doc.data();

      // Check userCode
      if (data.containsKey('user_code') &&
          data['user_code'] != null &&
          data['user_code'] != '') {
        if (data['user_code'] != userCode) {
          throw Exception(
            'رمز المرور غير صحيح، أو أن رقم الهاتف مستخدم لحساب آخر.',
          );
        }
      }

      final updateData = <String, dynamic>{'name': name, 'user_code': userCode};
      if (isAdminLogin) updateData['role'] = 'admin';

      await _db.collection('users').doc(doc.id).update(updateData);

      data['id'] = doc.id;
      data['name'] = name;
      data['user_code'] = userCode;
      if (isAdminLogin) data['role'] = 'admin';
      return data;
    } else {
      final role = isAdminLogin ? 'admin' : 'user';
      final docRef = await _db.collection('users').add({
        'name': name,
        'phone': phone,
        'user_code': userCode,
        'address': null,
        'role': role,
      });
      return {
        'id': docRef.id,
        'name': name,
        'phone': phone,
        'user_code': userCode,
        'address': null,
        'role': role,
      };
    }
  }

  Future<Map<String, dynamic>?> getUser(String id) async {
    final doc = await _db.collection('users').doc(id).get();
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    }
    return null;
  }

  Future<void> updateUser(
    String id, {
    String? name,
    String? phone,
    String? address,
    String? userCode,
  }) async {
    final Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (address != null) data['address'] = address;
    if (userCode != null) data['user_code'] = userCode;

    if (data.isNotEmpty) {
      await _db.collection('users').doc(id).update(data);
    }
  }

  Future<void> updateUserPassword(String id, String newPassword) async {
    await _db.collection('users').doc(id).update({'user_code': newPassword});
  }

  Future<void> updateUserName(String id, String newName) async {
    await _db.collection('users').doc(id).update({'name': newName});
  }

  // --- Category Operations ---
  Future<String> insertCategory(Map<String, dynamic> category) async {
    final docRef = await _db.collection('categories').add(category);
    return docRef.id;
  }

  Future<void> updateCategory(Map<String, dynamic> category) async {
    await _db.collection('categories').doc(category['id']).update(category);
  }

  Future<void> deleteCategory(String id) async {
    await _db.collection('categories').doc(id).delete();
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    final snapshot = await _db.collection('categories').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // --- Product Operations ---
  Future<String> insertProduct(Map<String, dynamic> product) async {
    product['total_sold'] = 0; // initialize for new products
    product['is_favorites'] = 0; // initialize for new products
    final docRef = await _db.collection('products').add(product);
    return docRef.id;
  }

  Future<void> updateProduct(Map<String, dynamic> product) async {
    final id = product['id'];
    product.remove('id');
    await _db.collection('products').doc(id).update(product);
    product['id'] = id;
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  Future<List<Map<String, dynamic>>> getProducts({String? categoryId}) async {
    Query query = _db.collection('products');
    if (categoryId != null) {
      query = query.where('category_id', isEqualTo: categoryId);
    }
    final snapshot = await query.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getBestSellingProducts() async {
    final snapshot = await _db
        .collection('products')
        .orderBy('total_sold', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  // --- Order Operations ---
  Future<String> createOrder(
    String userId,
    String userName,
    String userPhone,
    double totalAmount,
    List<Map<String, dynamic>> items,
  ) async {
    final counterRef = _db.collection('counters').doc('orders');
    final orderRef = _db.collection('orders').doc();

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(counterRef);
      int nextOrderNumber = 1000;
      if (snapshot.exists) {
        nextOrderNumber = (snapshot.data()!['count'] as int) + 1;
      }
      transaction.set(counterRef, {
        'count': nextOrderNumber,
      }, SetOptions(merge: true));

      transaction.set(orderRef, {
        'order_number': nextOrderNumber,
        'user_id': userId,
        'user_name': userName,
        'user_phone': userPhone,
        'date': DateTime.now().toIso8601String(),
        'total_amount': totalAmount,
        'status': 'قيد الانتظار',
        'items': items,
      });

      for (var item in items) {
        final productRef = _db.collection('products').doc(item['product_id']);
        transaction.update(productRef, {
          'total_sold': FieldValue.increment(item['quantity']),
        });
      }
    });

    return orderRef.id;
  }

  Future<List<Map<String, dynamic>>> getOrders(String userId) async {
    final snapshot = await _db
        .collection('orders')
        .where('user_id', isEqualTo: userId)
        .get();

    final mappedDocs = snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    mappedDocs.sort((a, b) {
      final aDate = a['date'] ?? '';
      final bDate = b['date'] ?? '';
      return bDate.compareTo(aDate);
    });

    return mappedDocs;
  }

  Future<List<Map<String, dynamic>>> getAllOrders() async {
    final snapshot = await _db
        .collection('orders')
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();
  }

  Stream<List<Map<String, dynamic>>> getAllOrdersStream() {
    return _db
        .collection('orders')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();
        });
  }

  Stream<List<Map<String, dynamic>>> getOrdersStream(String userId) {
    return _db
        .collection('orders')
        .where('user_id', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final mappedDocs = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          }).toList();

          mappedDocs.sort((a, b) {
            final aDate = a['date'] ?? '';
            final bDate = b['date'] ?? '';
            return bDate.compareTo(aDate);
          });

          return mappedDocs;
        });
  }

  Future<void> updateOrderStatus(String id, String status) async {
    await _db.collection('orders').doc(id).update({'status': status});
  }

  Future<List<Map<String, dynamic>>> getOrderItems(String orderId) async {
    final doc = await _db.collection('orders').doc(orderId).get();
    if (doc.exists) {
      final data = doc.data()!;
      return List<Map<String, dynamic>>.from(data['items'] ?? []);
    }
    return [];
  }

  Stream<List<Map<String, dynamic>>> getCategoriesStream() {
    return _db.collection('categories').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> getProductsStream() {
    return _db.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // --- Favorites Operations ---
  Future<void> toggleUserFavorite(
    String userId,
    String productId,
    bool isFavorite,
  ) async {
    final docRef = _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(productId);
    if (isFavorite) {
      await docRef.set({
        'product_id': productId,
        'added_at': FieldValue.serverTimestamp(),
      });
    } else {
      await docRef.delete();
    }
  }

  Stream<List<String>> getUserFavoritesStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => doc.id).toList();
        });
  }
}
