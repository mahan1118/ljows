import 'package:flutter/material.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import 'account_detail_screen.dart';

class SafiScreen extends StatefulWidget {
  final AppUser user;
  const SafiScreen({super.key, required this.user});
  @override
  State<SafiScreen> createState() => _SafiScreenState();
}

class _SafiScreenState extends State<SafiScreen> {
  List<AccountSummary> _all = [], _filtered = [];
  bool _loading = true;
  final _search = TextEditingController();
  String _from = AppUtils.firstDayOfYear();
  String _to = AppUtils.todayJalali();

  @override
  void initState() { super.initState(); _load(); _search.addListener(_filter); }
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await DB.getAllSummaries(from: _from, to: _to);
    if (mounted) setState(() { _all = data; _filtered = data; _loading = false; });
  }

  void _filter() {
    final q = _search.text.trim();
    setState(() => _filtered = q.isEmpty ? _all : _all.where((s) => s.account.title.contains(q)).toList());
  }

  double get _totalDebit => _filtered.fold(0, (s, a) => s + a.totalDebit);
  double get _totalCredit => _filtered.fold(0, (s, a) => s + a.totalCredit);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = [w*0.38, w*0.28, w*0.17, w*0.17];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('صافی حساب‌ها')),
      body: Column(children: [
        SearchField(controller: _search),
        DateRangeFilter(fromDate: _from, toDate: _to,
            onFromTap: () => _pickDate(true), onToTap: () => _pickDate(false), onConfirm: _load),
        TableHeader(columns: ['عنوان حساب', 'مانده', 'بدهکار', 'بستانکار'], widths: cols),
        Expanded(child: _loading ? const LoadingView()
            : _filtered.isEmpty ? const EmptyView()
            : ListView.builder(itemCount: _filtered.length, itemBuilder: (_, i) {
                final s = _filtered[i]; final isD = s.balance > 0;
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
                      AccountDetailScreen(account: s.account, user: widget.user,
                          fromDate: _from, toDate: _to))).then((_) => _load()),
                  child: TableRowWidget(isEven: i.isEven,
                      cells: [s.account.title, AppUtils.formatMoney(s.balance.abs()),
                          AppUtils.formatMoney(s.totalDebit), AppUtils.formatMoney(s.totalCredit)],
                      widths: cols,
                      colors: [null, isD ? AppColors.debtor : AppColors.creditor, AppColors.debtor, AppColors.creditor]),
                );
              })),
        Container(color: AppColors.blue, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('بدهکار: ${AppUtils.formatMoney(_totalDebit)} ت',
                  style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
              Text('بستانکار: ${AppUtils.formatMoney(_totalCredit)} ت',
                  style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold)),
            ])),
      ]),
    ));
  }

  Future<void> _pickDate(bool isFrom) async {
    final ctrl = TextEditingController(text: isFrom ? _from : _to);
    await showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(title: Text(isFrom ? 'از تاریخ' : 'تا تاریخ'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(onPressed: () {
            final v = AppUtils.toEnglish(ctrl.text.trim());
            if (isFrom) _from = v; else _to = v;
            Navigator.pop(context);
          }, child: const Text('تایید')),
        ],
      ),
    ));
    setState(() {});
  }
}
