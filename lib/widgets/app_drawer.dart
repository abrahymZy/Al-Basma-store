import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/user_orders_screen.dart';

class AppDrawer extends StatefulWidget {
  final bool isAdmin;

  const AppDrawer({super.key, this.isAdmin = false});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _userName = 'جاري التحميل...';
  String _userPhone = '';
  String _userAddress = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (userId != null) {
      final user = await DatabaseHelper.instance.getUser(userId);
      if (user != null && mounted) {
        setState(() {
          _userName = user['name'] ?? (widget.isAdmin ? 'مدير النظام' : 'مستخدم');
          _userPhone = user['phone'] ?? (widget.isAdmin ? '00000000' : '');
          _userAddress = user['address'] ?? (widget.isAdmin ? 'المركز الرئيسي' : 'لم يتم تحديد العنوان بعد');
        });
        return;
      }
    }

    // Fallback to SharedPreferences if user_id is missing or DB fetch fails
    if (widget.isAdmin) {
      if (mounted) {
        setState(() {
          _userName = prefs.getString('admin_name') ?? 'مدير النظام';
          _userPhone = prefs.getString('admin_phone') ?? '00000000';
          _userAddress = prefs.getString('admin_address') ?? 'المركز الرئيسي';
        });
      }
    }
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Clear all saved data
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            accountName: Text(_userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            accountEmail: Text('$_userPhone | $_userAddress'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                _userName.isNotEmpty ? _userName[0].toUpperCase() : '؟',
                style: TextStyle(fontSize: 24, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person,color: Colors.green,),
            title: const Text('الملف الشخصي', style: TextStyle(fontSize: 16)),
            onTap: () async {
              Navigator.pop(context); // close drawer
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(isAdmin: widget.isAdmin),
                ),
              );
              // reload after coming back
              _loadUser();
            },
          ),
          if (!widget.isAdmin) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.list_alt, color: Colors.blue),
              title: const Text('طلباتي وتتبعها', style: TextStyle( fontWeight: FontWeight.bold, fontSize: 16)),
              onTap: () {
                Navigator.pop(context); // close drawer
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const UserOrdersScreen()),
                );
              },
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.blueAccent),
            title: const Text('حول التطبيق', style: TextStyle(color: Colors.black, fontSize: 16)),
            onTap: (){},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('تسجيل الخروج', style: TextStyle(color: Colors.red, fontSize: 16)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
