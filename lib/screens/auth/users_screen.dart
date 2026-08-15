import 'package:flutter/material.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';

class UsersScreen extends StatefulWidget {
  final AppUser currentUser;
  const UsersScreen({super.key, required this.currentUser});
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<AppUser> _users = [];

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final u = await DB.getAllUsers();
    if (mounted) setState(() => _users = u);
  }

  void _showAddUser() {
    final uCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    String role = 'user';
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: StatefulBuilder(builder: (ctx, setSt) => AlertDialog(
        title: const Text('کاربر جدید'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: uCtrl, decoration: const InputDecoration(labelText: 'نام کاربری')),
          const SizedBox(height: 10),
          TextField(controller: pCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز عبور')),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(value: role, decoration: const InputDecoration(labelText: 'نقش'),
              items: const [DropdownMenuItem(value: 'user', child: Text('کاربر عادی')),
                  DropdownMenuItem(value: 'admin', child: Text('مدیر'))],
              onChanged: (v) => setSt(() => role = v ?? 'user')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(onPressed: () async {
            if (uCtrl.text.trim().isEmpty || pCtrl.text.trim().isEmpty) return;
            await DB.insertUser(AppUser(username: uCtrl.text.trim(),
                passwordHash: pCtrl.text.trim(), role: role, createdAt: AppUtils.todayJalali()));
            if (mounted) Navigator.pop(context);
            _load();
          }, child: const Text('ذخیره')),
        ],
      )),
    ));
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('مدیریت کاربران')),
      body: ListView.builder(padding: const EdgeInsets.all(12), itemCount: _users.length,
          itemBuilder: (_, i) {
        final u = _users[i];
        return Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: u.role == 'admin' ? AppColors.orange : AppColors.blue,
              child: Text(u.username.isNotEmpty ? u.username[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          title: Text(u.username, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(u.role == 'admin' ? 'مدیر سیستم' : 'کاربر عادی'),
          trailing: u.id != widget.currentUser.id
              ? IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () async { await DB.deleteUser(u.id!); _load(); })
              : const Chip(label: Text('شما'), backgroundColor: AppColors.blue,
                  labelStyle: TextStyle(color: Colors.white)),
        ));
      }),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.blue,
          onPressed: _showAddUser, child: const Icon(Icons.person_add, color: Colors.white)),
    ),
  );
}
