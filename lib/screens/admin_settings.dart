import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoadingName = false;
  bool _isLoadingPassword = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  void _loadAdminData() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('user_id');
    
    if (_userId != null) {
      final userData = await DatabaseHelper.instance.getUser(_userId!);
      if (userData != null && mounted) {
        setState(() {
          _nameController.text = userData['name'] ?? '';
          _passwordController.text = userData['user_code'] ?? '';
        });
      }
    }
  }

  void _updateName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty || _userId == null) return;

    setState(() {
      _isLoadingName = true;
    });

    try {
      await DatabaseHelper.instance.updateUserName(_userId!, name);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('saved_name', name);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الاسم بنجاح!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل في تحديث الاسم: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingName = false;
        });
      }
    }
  }

  void _updatePassword() async {
    final newPassword = _passwordController.text.trim();

    if (newPassword.isEmpty || newPassword.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال كلمة مرور من 4 أحرف أو أرقام على الأقل')),
      );
      return;
    }

    if (_userId == null) return;

    setState(() {
      _isLoadingPassword = true;
    });

    try {
      await DatabaseHelper.instance.updateUserPassword(_userId!, newPassword);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث كلمة المرور (رمز المستخدم) بنجاح!')),
        );
        _passwordController.clear();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل غير متوقع: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPassword = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات المدير')),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تحديث البيانات الشخصية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'الاسم',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoadingName ? null : _updateName,
                child: _isLoadingName
                    ? const CircularProgressIndicator()
                    : const Text('تحديث الاسم'),
              ),
              
              const Divider(height: 48, thickness: 1),
              
              const Text(
                'تغيير رمز المستخدم / كلمة المرور',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: false, // Make it visible so they can see the current code
                decoration: const InputDecoration(
                  labelText: 'رمز المستخدم / رمز الدخول الحالي',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                  helperText: 'هذا هو الرمز الذي ستستخدمه لتسجيل الدخول',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoadingPassword ? null : _updatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
                child: _isLoadingPassword
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('تحديث كلمة المرور'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
