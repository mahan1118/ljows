import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';
import '../../database/db.dart';
import '../debtors/debtors_screen.dart';
import '../creditors/creditors_screen.dart';
import '../accounts/accounts_screen.dart';
import '../documents/safi_screen.dart';
import '../import/import_sqlite_screen.dart';
import '../auth/login_screen.dart';
import '../auth/users_screen.dart';

class DashboardScreen extends StatefulWidget {
  final AppUser user;
  const DashboardScreen({super.key, required this.user});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, double> _stats = {};

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = await DB.getDashboardStats();
    if (mounted) setState(() => _stats = s);
  }

  void _logout() => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (_) => const LoginScreen()));

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: const Color(0xFF6B9FD4),
      appBar: AppBar(
        backgroundColor: AppColors.blue,
        title: const Text('ماهان'),
        leading: Builder(builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(ctx).openDrawer())),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _load)],
      ),
      drawer: _drawer(),
      body: Column(children: [
        if (_stats.isNotEmpty)
          Container(
            color: AppColors.blue,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(children: [
              Expanded(child: _mini('بدهکاران', _stats['total_debit'] ?? 0, AppColors.debtor)),
              const SizedBox(width: 8),
              Expanded(child: _mini('بستانکاران', _stats['total_credit'] ?? 0, AppColors.creditor)),
              const SizedBox(width: 8),
              Expanded(child: _mini('صافی', (_stats['balance'] ?? 0).abs(), AppColors.safi)),
            ]),
          ),
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(children: [
            MainMenuButtonWrap(number: '1', label: 'بدهکاران',
                onTap: () => _go(DebtorsScreen(user: widget.user))),
            MainMenuButtonWrap(number: '2', label: 'بستانکاران',
                onTap: () => _go(CreditorsScreen(user: widget.user))),
            MainMenuButtonWrap(number: '3', label: 'سرفصل حساب‌ها',
                onTap: () => _go(AccountsScreen(user: widget.user))),
            MainMenuButtonWrap(number: '4', label: 'صافی',
                onTap: () => _go(SafiScreen(user: widget.user))),
            MainMenuButtonWrap(number: '5', label: 'ورود اطلاعات از فایل',
                onTap: () => _go(ImportSqliteScreen(user: widget.user))),
          ]),
        )),
        Container(padding: const EdgeInsets.all(10),
            child: Text('امروز: ${AppUtils.toPersian(AppUtils.todayJalali())}',
                style: const TextStyle(color: Colors.white70, fontSize: 12))),
      ]),
    ),
  );

  Widget _mini(String label, double amount, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
    decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      const SizedBox(height: 2),
      Text('${AppUtils.formatMoney(amount)}ت',
          style: const TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 11)),
    ]),
  );

  void _go(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _load();
  }

  Widget _drawer() => Drawer(child: Directionality(
    textDirection: TextDirection.rtl,
    child: Column(children: [
      DrawerHeader(
        decoration: const BoxDecoration(color: AppColors.blue),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const CircleAvatar(backgroundColor: Colors.white, radius: 28,
              child: Icon(Icons.person, color: AppColors.blue, size: 32)),
          const SizedBox(height: 10),
          Text(widget.user.username, style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          Text(widget.user.role == 'admin' ? 'مدیر سیستم' : 'کاربر',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ]),
      ),
      ListTile(
        leading: const Icon(Icons.people_alt_outlined, color: AppColors.blue),
        title: const Text('مدیریت کاربران'),
        enabled: widget.user.role == 'admin',
        onTap: widget.user.role == 'admin' ? () {
          Navigator.pop(context);
          _go(UsersScreen(currentUser: widget.user));
        } : null,
      ),
      ListTile(
        leading: const Icon(Icons.account_tree_outlined, color: AppColors.blue),
        title: const Text('سرفصل‌های حساب'),
        onTap: () { Navigator.pop(context); _go(AccountsScreen(user: widget.user)); },
      ),
      ListTile(
        leading: const Icon(Icons.upload_file_outlined, color: AppColors.blue),
        title: const Text('ورود اطلاعات از فایل'),
        onTap: () { Navigator.pop(context); _go(ImportSqliteScreen(user: widget.user)); },
      ),
      const Divider(),
      ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: const Text('خروج', style: TextStyle(color: Colors.red)),
        onTap: _logout,
      ),
    ]),
  ));
}

// دکمه منو (کپی محلی برای جلوگیری از وابستگی گمشده)
class MainMenuButtonWrap extends StatelessWidget {
  final String number, label;
  final VoidCallback onTap;
  const MainMenuButtonWrap({super.key, required this.number,
      required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: AppColors.blue.withOpacity(0.3),
            blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Container(
          width: 60,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: const BoxDecoration(
            color: AppColors.orange,
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(14), bottomRight: Radius.circular(14)),
          ),
          child: Center(child: Text(AppUtils.toPersian(number),
              style: const TextStyle(color: Colors.white,
                  fontSize: 22, fontWeight: FontWeight.bold))),
        ),
        Expanded(child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: const BoxDecoration(
            color: AppColors.blue,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
          ),
          child: Center(child: Text(label,
              style: const TextStyle(color: AppColors.orange,
                  fontSize: 18, fontWeight: FontWeight.bold))),
        )),
      ]),
    ),
  );
}
