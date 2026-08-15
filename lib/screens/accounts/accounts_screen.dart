import 'package:flutter/material.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../documents/account_detail_screen.dart';

class AccountsScreen extends StatefulWidget {
  final AppUser user;
  const AccountsScreen({super.key, required this.user});
  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<Account> _all = [], _filtered = [];
  bool _loading = true;
  final _search = TextEditingController();
  final _groups = {11:'بانک‌ها',12:'سرمایه‌ها',13:'شرکا',14:'مخارج',
      15:'خرید و فروش',16:'کارمزدها',20:'خریداران',30:'فروشندگان',0:'سایر'};

  @override
  void initState() { super.initState(); _load(); _search.addListener(_filter); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await DB.getAllAccounts();
    if (mounted) setState(() { _all = data; _filtered = data; _loading = false; });
  }

  void _filter() {
    final q = _search.text.trim();
    setState(() => _filtered = q.isEmpty ? _all
        : _all.where((a) => a.title.contains(q) || a.code.contains(q)).toList());
  }

  void _showAddDialog() {
    final titleCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    int selectedGroup = 20;

    showModalBottomSheet(context: context, isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Directionality(textDirection: TextDirection.rtl,
        child: StatefulBuilder(builder: (ctx, setSt) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              top: 24, left: 20, right: 20),
          decoration: const BoxDecoration(color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(
                color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('افزودن حساب جدید', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(value: selectedGroup,
                decoration: const InputDecoration(labelText: 'گروه حساب'),
                items: _groups.entries.where((e) => e.key != 0)
                    .map((e) => DropdownMenuItem(value: e.key, child: Text('${e.key} - ${e.value}'))).toList(),
                onChanged: (v) async {
                  if (v != null) {
                    setSt(() => selectedGroup = v);
                    codeCtrl.text = await DB.nextAccountCode(v);
                  }
                }),
            const SizedBox(height: 10),
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'کد حساب')),
            const SizedBox(height: 10),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'عنوان حساب *')),
            const SizedBox(height: 10),
            TextField(controller: phoneCtrl, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'تلفن')),
            const SizedBox(height: 10),
            TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'ملاحظات')),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty) return;
                final code = codeCtrl.text.trim().isNotEmpty ? codeCtrl.text.trim()
                    : await DB.nextAccountCode(selectedGroup);
                await DB.insertAccount(Account(code: code, title: titleCtrl.text.trim(),
                    groupCode: selectedGroup, groupName: _groups[selectedGroup] ?? '',
                    phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
                    notes: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
                    createdAt: AppUtils.todayJalali()));
                if (mounted) Navigator.pop(context);
                _load();
              },
              child: const Text('ذخیره'),
            )),
          ]),
        )),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <int, List<Account>>{};
    for (final a in _filtered) { grouped.putIfAbsent(a.groupCode, () => []).add(a); }

    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('سرفصل‌های حساب')),
      body: Column(children: [
        SearchField(controller: _search, hint: 'جستجو عنوان / کد حساب'),
        Expanded(child: _loading ? const LoadingView()
            : _filtered.isEmpty ? const EmptyView(message: 'حسابی یافت نشد')
            : ListView.builder(itemCount: grouped.keys.length, itemBuilder: (_, gi) {
                final group = grouped.keys.elementAt(gi);
                final accs = grouped[group]!;
                return ExpansionTile(initiallyExpanded: true,
                  title: Row(children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.blue, borderRadius: BorderRadius.circular(8)),
                        child: Text(AppUtils.toPersian(group.toString()),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 10),
                    Text(_groups[group] ?? 'سایر', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ]),
                  children: accs.map((a) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                    leading: CircleAvatar(backgroundColor: AppColors.blue.withOpacity(0.1),
                        child: Text(a.title.isNotEmpty ? a.title[0] : '؟',
                            style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.bold))),
                    title: Text(a.title),
                    subtitle: Text('کد: ${a.code}${a.phone != null ? " | ${a.phone}" : ""}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(icon: const Icon(Icons.receipt_long, color: AppColors.blue),
                          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                              AccountDetailScreen(account: a, user: widget.user,
                                  fromDate: AppUtils.firstDayOfYear(), toDate: AppUtils.todayJalali())))
                              .then((_) => _load())),
                      if (widget.user.role == 'admin')
                        IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => _confirmDelete(a)),
                    ]),
                  )).toList(),
                );
              })),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: AppColors.blue,
          onPressed: _showAddDialog, child: const Icon(Icons.add, color: Colors.white)),
    ));
  }

  void _confirmDelete(Account a) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(title: const Text('حذف حساب'),
        content: Text('حساب "${a.title}" و تمام اسناد آن حذف شود؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await DB.deleteAccount(a.id!);
                if (mounted) Navigator.pop(context);
                _load();
              }, child: const Text('حذف')),
        ],
      ),
    ));
  }
}
