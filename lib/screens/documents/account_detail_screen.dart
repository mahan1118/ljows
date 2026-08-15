import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';
import '../../widgets/widgets.dart';
import 'add_document_screen.dart';

class AccountDetailScreen extends StatefulWidget {
  final Account account;
  final AppUser user;
  final String fromDate, toDate;
  const AccountDetailScreen({super.key, required this.account,
      required this.user, required this.fromDate, required this.toDate});
  @override
  State<AccountDetailScreen> createState() => _AccountDetailScreenState();
}

class _AccountDetailScreenState extends State<AccountDetailScreen> {
  List<Document> _docs = [];
  bool _loading = true;
  late String _from, _to;

  @override
  void initState() {
    super.initState();
    _from = widget.fromDate; _to = widget.toDate;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final docs = await DB.getDocsByAccount(widget.account.id!, from: _from, to: _to);
    if (mounted) setState(() { _docs = docs; _loading = false; });
  }

  List<double> get _runningBalance {
    double bal = 0;
    return _docs.map((d) { bal += d.debit - d.credit; return bal; }).toList();
  }

  double get _totalDebit => _docs.fold(0, (s, d) => s + d.debit);
  double get _totalCredit => _docs.fold(0, (s, d) => s + d.credit);
  double get _finalBalance => _totalDebit - _totalCredit;

  void _share() {
    final sb = StringBuffer();
    sb.writeln('عنوان حساب: ${widget.account.title}');
    sb.writeln('کد حساب: ${widget.account.code}');
    sb.writeln('تاریخ: $_from تا $_to\n');
    final bal = _runningBalance;
    for (int i = 0; i < _docs.length; i++) {
      final d = _docs[i];
      sb.writeln('${d.docNumber} | ${d.date} | ${d.description} | بد:${AppUtils.formatMoney(d.debit)} | بس:${AppUtils.formatMoney(d.credit)} | مانده:${AppUtils.formatMoney(bal[i])}');
    }
    sb.writeln('\nجمع بدهکار: ${AppUtils.formatMoney(_totalDebit)}');
    sb.writeln('جمع بستانکار: ${AppUtils.formatMoney(_totalCredit)}');
    Share.share(sb.toString());
  }

  @override
  Widget build(BuildContext context) {
    const colW = [50.0, 80.0, 130.0, 55.0, 60.0, 70.0, 85.0, 85.0, 40.0, 90.0];
    const totalW = 745.0;
    final bal = _runningBalance;

    return Directionality(textDirection: TextDirection.rtl, child: Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('عنوان حساب : ${widget.account.title}', style: const TextStyle(fontSize: 14)),
          Text('کد حساب : ${widget.account.code}',
              style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: _share),
          IconButton(icon: const Icon(Icons.add), onPressed: () =>
              Navigator.push(context, MaterialPageRoute(builder: (_) =>
                  AddDocumentScreen(account: widget.account, user: widget.user)))
                  .then((_) => _load())),
        ],
      ),
      body: Column(children: [
        DateRangeFilter(fromDate: _from, toDate: _to,
            onFromTap: () => _pickDate(true), onToTap: () => _pickDate(false),
            onConfirm: _load),
        // راهنمای اسکرول افقی
        Container(
          color: AppColors.blue.withOpacity(0.08),
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.swipe, size: 14, color: AppColors.textLight),
            SizedBox(width: 4),
            Text('برای دیدن همه ستون‌ها به چپ بکشید',
                style: TextStyle(fontSize: 11, color: AppColors.textLight)),
          ]),
        ),
        Expanded(child: _loading ? const LoadingView()
            : _docs.isEmpty ? const EmptyView(message: 'سندی در این بازه ثبت نشده')
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: totalW, child: Column(children: [
                  Container(color: AppColors.headerRow, child: Row(children: [
                    _h('سند', colW[0]), _h('تاریخ', colW[1]), _h('شرح', colW[2]),
                    _h('تعداد', colW[3]), _h('وزن', colW[4]), _h('فی', colW[5]),
                    _h('بدهکار', colW[6]), _h('بستانکار', colW[7]),
                    _h('ت', colW[8]), _h('مانده', colW[9]),
                  ])),
                  Expanded(child: ListView.builder(itemCount: _docs.length,
                      itemBuilder: (_, i) {
                    final d = _docs[i]; final b = bal[i];
                    return GestureDetector(
                      onDoubleTap: () => _confirmDelete(d),
                      child: Container(
                        color: i.isEven ? AppColors.rowEven : AppColors.rowOdd,
                        child: Row(children: [
                          _d(AppUtils.toPersian(d.docNumber.toString()), colW[0]),
                          _d(AppUtils.toPersian(d.date), colW[1]),
                          _d(d.description, colW[2], align: TextAlign.right),
                          _d(AppUtils.toPersian(d.quantity.toString()), colW[3]),
                          _d(AppUtils.toPersian(d.weight.toStringAsFixed(0)), colW[4]),
                          _d(AppUtils.formatMoney(d.unitPrice), colW[5]),
                          _d(d.debit > 0 ? AppUtils.formatMoney(d.debit) : '', colW[6], color: AppColors.debtor),
                          _d(d.credit > 0 ? AppUtils.formatMoney(d.credit) : '', colW[7], color: AppColors.creditor),
                          _d(b >= 0 ? 'بد' : 'بس', colW[8], color: b >= 0 ? AppColors.debtor : AppColors.creditor),
                          _d(AppUtils.formatMoney(b.abs()), colW[9], color: b >= 0 ? AppColors.debtor : AppColors.creditor),
                        ]),
                      ),
                    );
                  })),
                  Container(color: AppColors.blue.withOpacity(0.1), child: Row(children: [
                    _d('جمع', colW[0]+colW[1]+colW[2]+colW[3]+colW[4]+colW[5], bold: true),
                    _d(AppUtils.formatMoney(_totalDebit), colW[6], color: AppColors.debtor, bold: true),
                    _d(AppUtils.formatMoney(_totalCredit), colW[7], color: AppColors.creditor, bold: true),
                    _d(_finalBalance >= 0 ? 'بد' : 'بس', colW[8],
                        color: _finalBalance >= 0 ? AppColors.debtor : AppColors.creditor, bold: true),
                    _d(AppUtils.formatMoney(_finalBalance.abs()), colW[9],
                        color: _finalBalance >= 0 ? AppColors.debtor : AppColors.creditor, bold: true),
                  ])),
                ])),
              )),
      ]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.blue,
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) =>
            AddDocumentScreen(account: widget.account, user: widget.user)))
            .then((_) => _load()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    ));
  }

  Widget _h(String t, double w) => SizedBox(width: w, child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      child: Text(t, textAlign: TextAlign.center, style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))));

  Widget _d(String t, double w, {Color? color, TextAlign align = TextAlign.center, bool bold = false}) =>
      SizedBox(width: w, child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3),
          child: Text(t, textAlign: align, style: TextStyle(fontSize: 13,
              color: color ?? AppColors.text,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal))));

  void _confirmDelete(Document d) {
    showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(title: const Text('حذف سند'),
        content: Text('سند شماره ${d.docNumber} حذف شود؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await DB.deleteDocument(d.id!);
                if (mounted) Navigator.pop(context);
                _load();
              }, child: const Text('حذف')),
        ],
      ),
    ));
  }

  Future<void> _pickDate(bool isFrom) async {
    final ctrl = TextEditingController(text: isFrom ? _from : _to);
    await showDialog(context: context, builder: (_) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(title: Text(isFrom ? 'از تاریخ' : 'تا تاریخ'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: '۱۴۰۳/۰۱/۰۱')),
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
