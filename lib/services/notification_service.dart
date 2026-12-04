import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../database/db_helper.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  
  StreamSubscription? _adminSubscription;
  StreamSubscription? _userSubscription;
  String? _lastAdminOrderTime;
  Map<String, String> _lastUserOrderStatuses = {};

  NotificationService._init();

  Future<void> initialize() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _localNotifications.initialize(initSettings);

    // Request permissions for Android 13+ and iOS
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
        
    await _localNotifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  void startAdminListener() {
    _adminSubscription?.cancel();
    _adminSubscription = DatabaseHelper.instance.getAllOrdersStream().listen((orders) {
      if (orders.isNotEmpty) {
        final newestOrder = orders.first;
        final orderTime = newestOrder['date'] as String;
        
        if (_lastAdminOrderTime != null && _lastAdminOrderTime != orderTime) {
          _showNotification(
            id: 1,
            title: 'طلب جديد! 🛍️',
            body: 'وصل طلب جديد برقـم #${newestOrder['order_number']} من ${newestOrder['user_name']}',
          );
        }
        _lastAdminOrderTime = orderTime;
      }
    });
  }

  void startUserListener(String userId) {
    _userSubscription?.cancel();
    _userSubscription = DatabaseHelper.instance.getOrdersStream(userId).listen((orders) {
      for (var order in orders) {
        final orderId = order['id'] as String;
        final status = order['status'] as String;
        
        if (_lastUserOrderStatuses.containsKey(orderId)) {
          if (_lastUserOrderStatuses[orderId] != status) {
            _showNotification(
              id: orderId.hashCode,
              title: 'تحديث حالة الطلب 🚚',
              body: 'طلبك رقم #${order['order_number']} أصبح الآن: $status',
            );
          }
        }
        _lastUserOrderStatuses[orderId] = status;
      }
    });
  }

  void stopListeners() {
    _adminSubscription?.cancel();
    _userSubscription?.cancel();
  }

  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'food_channel',
      'Food Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );
    
    await _localNotifications.show(id, title, body, notificationDetails);
  }
}
