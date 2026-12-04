import 'package:flutter/material.dart';
import '../../state/admin_state.dart';

class ManageOrdersScreen extends StatelessWidget {
  final AdminState state;

  const ManageOrdersScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('رؤية الطلبات وإدارتها'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'طلبات نشطة', icon: Icon(Icons.pending_actions)),
              Tab(text: 'مكتملة', icon: Icon(Icons.done_all)),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: state,
          builder: (context, child) {
            final orders = state.orders;
            if (orders.isEmpty) {
              return const Center(child: Text('لا يوجد طلبات حالياً.'));
            }

            final activeOrders = orders.where((o) => o['status'] != 'تم التوصيل').toList();
            final completedOrders = orders.where((o) => o['status'] == 'تم التوصيل').toList();

            return TabBarView(
              children: [
                _buildOrderList(activeOrders, state),
                _buildOrderList(completedOrders, state),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOrderList(List<Map<String, dynamic>> orders, AdminState state) {
    if (orders.isEmpty) {
      return const Center(child: Text('القائمة فارغة.'));
    }
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        final orderIdDisplay = order['order_number'] != null ? '#${order['order_number']}' : '#${order['id'].toString().substring(0, 8)}';
        final isCompleted = order['status'] == 'تم التوصيل';
        final isCancelled = order['status'] == 'ملغي';
        
        final totalAmount = (order['total_amount'] as num?)?.toDouble() ?? 0.0;
        
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showOrderDetails(context, order, orderIdDisplay),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('طلب $orderIdDisplay', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text('${totalAmount.toStringAsFixed(2)} ريال', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ],
                  ),
                const SizedBox(height: 8),
                Text('طالب الطلب: ${order['user_name'] ?? 'غير معروف'} - ${order['user_phone'] ?? ''}', style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                Text('التاريخ: ${DateTime.tryParse(order['date'])?.toLocal().toString().split('.')[0] ?? order['date']}'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(order['status'] ?? 'قيد الانتظار', style: TextStyle(color: isCompleted ? Colors.green : (isCancelled ? Colors.red : Colors.orange), fontWeight: FontWeight.bold)),
                  ],
                ),
                if (!isCompleted && !isCancelled) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                        onPressed: () => state.updateOrderStatus(order['id'], 'تم استلام الطلب'),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('استلام الطلب'),
                      ),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        onPressed: () => state.updateOrderStatus(order['id'], 'تم التوصيل'),
                        icon: const Icon(Icons.local_shipping),
                        label: const Text('تم التوصيل'),
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        onPressed: () => state.updateOrderStatus(order['id'], 'ملغي'),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('إلغاء الطلب'),
                      )
                    ],
                  )
                ]
              ],
            ),
          ),
          ),
        );
      },
    );
  }

  void _showOrderDetails(BuildContext context, Map<String, dynamic> order, String orderIdDisplay) {
    final items = order['items'] as List<dynamic>? ?? [];
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('تفاصيل طلب $orderIdDisplay'),
          content: SizedBox(
            width: double.maxFinite,
            child: items.isEmpty 
              ? const Text('لا توجد منتجات مسجلة في هذا الطلب.')
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (ctx, i) {
                    final item = items[i];
                    final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                    final qty = (item['quantity'] as num?)?.toInt() ?? 1;
                    final total = price * qty;
                    
                    String name = item['product_name'] ?? '';
                    if (name.isEmpty) {
                      final pId = item['product_id'];
                      try {
                        final productInfo = state.products.firstWhere((p) => p['id'] == pId);
                        name = productInfo['name'] ?? 'منتج غير معروف';
                      } catch (e) {
                        name = 'منتج غير معروف';
                      }
                    }

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Icon(Icons.eco_rounded, color: Colors.white, size: 20),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('الكمية: $qty × ${price.toStringAsFixed(2)} ريال'),
                      trailing: Text('${total.toStringAsFixed(2)} ريال', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 16)),
                    );
                  },
              ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        );
      }
    );
  }
}
