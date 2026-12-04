import 'package:flutter/material.dart';
import '../../state/admin_state.dart';

class ManageCategoriesScreen extends StatefulWidget {
  final AdminState state;

  const ManageCategoriesScreen({super.key, required this.state});

  @override
  State<ManageCategoriesScreen> createState() => _ManageCategoriesScreenState();
}

class _ManageCategoriesScreenState extends State<ManageCategoriesScreen> {
  final _nameController = TextEditingController();

  void _addCategory() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    await widget.state.addCategory(name, 'category_icon');
    _nameController.clear();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة قسم جديد (مثال: الخضروات، الفواكه)'),
          content: TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'اسم القسم'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: _addCategory,
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إدارة الأقسام')),
      body: ListenableBuilder(
        listenable: widget.state,
        builder: (context, child) {
          final categories = widget.state.categories;
          if (categories.isEmpty) {
            return const Center(child: Text('لا يوجد أقسام حالياً. الرجاء الإضافة.'));
          }
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return ListTile(
                leading: const Icon(Icons.category, color: Colors.blue),
                title: Text(cat['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    widget.state.deleteCategory(cat['id']);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
