import 'package:flutter/material.dart';
import 'package:food_application/screens/admin_settings.dart';
import '../../state/admin_state.dart';
import 'manage_categories_screen.dart';
import 'manage_products_screen.dart';
import 'manage_orders_screen.dart';
import 'admin_analytics_screen.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_drawer.dart';

class AdminMainScreen extends StatefulWidget {
  final AdminState state;

  const AdminMainScreen({super.key, required this.state});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.startAdminListener();
  }

  @override
  void dispose() {
    NotificationService.instance.stopListeners();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة تحكم المشرف')),
      drawer: const AppDrawer(isAdmin: true),
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, child) {
          if (widget.state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildDashboardCard(
                context,
                title: 'الإحصائيات والرسوم البيانية 📊',
                icon: Icons.bar_chart_rounded,
                color: const Color(0xFF8B2FC9),
                count: 0,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          AdminAnalyticsScreen(state: widget.state),
                    ),
                  );
                },
              ),
              _buildDashboardCard(
                context,
                title: 'إدارة المنتجات 🛍️',
                icon: Icons.shopping_bag_rounded,
                color: const Color(0xFFE91E8C),
                count: widget.state.products.length,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          ManageProductsScreen(state: widget.state),
                    ),
                  );
                },
              ),
              _buildDashboardCard(
                context,
                title: 'إدارة الطلبات 📦',
                icon: Icons.receipt_long_rounded,
                color: Colors.orange,
                count: widget.state.orders.length,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          ManageOrdersScreen(state: widget.state),
                    ),
                  );
                },
              ),
              _buildDashboardCard(
                context,
                title: 'إدارة الأقسام 🏷️',
                icon: Icons.category_rounded,
                color: Colors.blue,
                count: widget.state.categories.length,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          ManageCategoriesScreen(state: widget.state),
                    ),
                  );
                },
              ),
              _buildDashboardCard(
                context,
                title: 'إعدادات الحساب ⚙️',
                icon: Icons.settings_rounded,
                color: Colors.blueGrey,
                count: 0,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AdminSettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required int count,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              (count > 0)?Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
              ):SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}
