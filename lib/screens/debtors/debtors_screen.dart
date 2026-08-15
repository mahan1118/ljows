import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import '../documents/account_detail_screen.dart';

class DebtorsScreen extends StatefulWidget {
  final AppUser user;
  const DebtorsScreen({super.key, required this.user});
  @override
  State<DebtorsScreen> createState() => _DebtorsScreenState();
}

class _DebtorsScreenState extends State<DebtorsScreen> {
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
    final data = await DB.getDebtors(from: _from, to: _to);
    if (mounted) setState(() { _all = data; _filtered = data; _loading = false; });
  }

  void _filter() {
    final q = _search.text.trim();
    setState(() => _filtered = q.isEmpty ? _all
        : _all.where((s) => s.account.title.contains(q) || s.account.code.contains(q)).toList());
  }

  void _share() {
    final sb = StringBuffer('لیست بدهکاران\nتاریخ: $_from تا $_to\n\n');
    for (final s in _filtered) {
      sb.writeln('${s.account.title} | ${AppUtils.formatMoney(s.balance)} | ${s.notes ?? ''}');
    }
    Share.share(sb.toString());
  }

  double get _total => _filtered.fold(0, (s, a) => s + a.balance);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = [w*0.06, w*0.34, w*0.32, w*0.28];
    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(title: const Text('لیست بدهکاران'),
          actions: [IconButton(icon: const Icon(Icons.share), onPressed: _share)]),
      body: Column(children: [
        SearchField(controller: _search, hint: 'عنوان حساب / کد حساب'),
        DateRangeFilter(fromDate: _from, toDate: _to,
            onFromTap: () => _pickDate(true), onToTap: () => _pickDate(false),
            onConfirm: _load),
        TableHeader(columns: ['☐', 'عنوان حساب', 'مانده', 'ملاحظات'], widths: cols),
        Expanded(child: _loading ? const LoadingView()
            : _filtered.isEmpty ? const EmptyView(message: 'بدهکاری ثبت نشده')
            : ListView.builder(itemCount: _filtered.length, itemBuilder: (_, i) {
                final s = _filtered[i];
                return GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => AccountDetailScreen(account: s.account,
                          user: widget.user, fromDate: _from, toDate: _to)))
                      .then((_) => _load()),
                  child: TableRowWidget(isEven: i.isEven,
                      cells: ['☐', s.account.title, AppUtils.formatMoney(s.balance), s.notes ?? ''],
                      widths: cols, colors: [null, null, AppColors.debtor, null]),
                );
              })),
        Container(color: AppColors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('تعداد: ${AppUtils.toPersian(_filtered.length.toString())}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text('جمع: ${AppUtils.formatMoney(_total)} ت',
                  style: const TextStyle(color: AppColors.orange,
                      fontWeight: FontWeight.bold, fontSize: 15)),
            ])),
      ]),
    ));
  }

  Future<void> _pickDate(bool isFrom) async {
    final ctrl = TextEditingController(text: isFrom ? _from : _to);
    await showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(isFrom ? 'از تاریخ' : 'تا تاریخ'),
        content: TextField(controller: ctrl,
            decoration: const InputDecoration(hintText: '۱۴۰۳/۰۱/۰۱')),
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
