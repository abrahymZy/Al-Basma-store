import 'dart:async';
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserOrdersScreen extends StatefulWidget {
  const UserOrdersScreen({super.key});

  @override
  State<UserOrdersScreen> createState() => _UserOrdersScreenState();
}

class _UserOrdersScreenState extends State<UserOrdersScreen> {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  StreamSubscription<List<Map<String, dynamic>>>? _ordersSubscription;

  @override
  void initState() {
    super.initState();
    _startOrdersListener();
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startOrdersListener() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    if (userId != null) {
      _ordersSubscription?.cancel();
      _ordersSubscription = DatabaseHelper.instance.getOrdersStream(userId).listen((orders) {
        if (mounted) {
          setState(() {
            _orders = orders;
            _isLoading = false;
          });
        }
      });
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  int _getStepFromStatus(String status) {
    if (status == 'تم التوصيل') return 3;
    if (status == 'تم استلام الطلب') return 2;
    if (status == 'ملغي') return -1;
    return 1; // قيد الانتظار
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طلباتي وتتبعها 📦')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _orders.isEmpty 
          ? const Center(child: Text('لم تقم بأي طلبات بعد!', style: TextStyle(fontSize: 18)))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                final order = _orders[index];
                final orderIdDisplay = order['order_number'] != null ? '#${order['order_number']}' : '#${order['id'].toString().substring(0, 8)}';
                final totalAmount = (order['total_amount'] as num?)?.toDouble() ?? 0.0;
                final status = order['status'] ?? 'قيد الانتظار';
                final step = _getStepFromStatus(status);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ExpansionTile(
                    shape: const Border(),
                    title: Text('طلب $orderIdDisplay', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('التاريخ: ${DateTime.tryParse(order['date'])?.toLocal().toString().split('.')[0] ?? order['date']}\nالإجمالي: ${totalAmount.toStringAsFixed(2)} ريال'),
                    children: [
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('الأصناف في هذا الطلب:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            ...((order['items'] as List? ?? []).map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${item['product_name']} (x${item['quantity']})',
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                    ),
                                    Text(
                                      '${((item['price'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)} ريال',
                                      style: const TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              );
                            }).toList()),
                          ],
                        ),
                      ),
                      const Divider(),
                      if (step == -1)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('عذراً، هذا الطلب ملغي ❌', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('تتبع الطلب:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  _buildStatusIndicator('استلام الدفع', step >= 1, Icons.access_time),
                                  _buildConnector(step >= 2),
                                  _buildStatusIndicator('تم تجهيز الطلب', step >= 2, Icons.check_circle_outline),
                                  _buildConnector(step >= 3),
                                  _buildStatusIndicator('تم التوصيل', step >= 3, Icons.local_shipping),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isReached, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: isReached ? Colors.green : Colors.grey.shade300,
            foregroundColor: Colors.white,
            child: Icon(icon),
          ),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: TextStyle(color: isReached ? Colors.green : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildConnector(bool isReached) {
    return Expanded(
      child: Container(
        height: 4,
        color: isReached ? Colors.green : Colors.grey.shade300,
      ),
    );
  }
}
