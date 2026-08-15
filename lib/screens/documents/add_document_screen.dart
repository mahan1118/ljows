import 'package:flutter/material.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';

class AddDocumentScreen extends StatefulWidget {
  final Account account;
  final AppUser user;
  const AddDocumentScreen({super.key, required this.account, required this.user});
  @override
  State<AddDocumentScreen> createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  final _desc = TextEditingController();
  final _qty = TextEditingController(text: '0');
  final _weight = TextEditingController(text: '0');
  final _price = TextEditingController(text: '0');
  final _debit = TextEditingController(text: '0');
  final _credit = TextEditingController(text: '0');
  String _date = AppUtils.todayJalali();
  bool _saving = false;
  String? _error;

  void _calc() {
    final w = AppUtils.parseAmount(_weight.text);
    final p = AppUtils.parseAmount(_price.text);
    if (w > 0 && p > 0) _debit.text = (w * p).toStringAsFixed(0);
  }

  Future<void> _save() async {
    if (_desc.text.trim().isEmpty) { setState(() => _error = 'شرح الزامی است'); return; }
    final debit = AppUtils.parseAmount(_debit.text);
    final credit = AppUtils.parseAmount(_credit.text);
    if (debit == 0 && credit == 0) { setState(() => _error = 'بدهکار یا بستانکار الزامی است'); return; }
    setState(() { _saving = true; _error = null; });
    final docNum = await DB.nextDocNumber();
    await DB.insertDocument(Document(
      docNumber: docNum, date: AppUtils.toEnglish(_date),
      accountId: widget.account.id!, accountCode: widget.account.code,
      accountTitle: widget.account.title, description: _desc.text.trim(),
      quantity: int.tryParse(AppUtils.toEnglish(_qty.text)) ?? 0,
      weight: AppUtils.parseAmount(_weight.text), unitPrice: AppUtils.parseAmount(_price.text),
      debit: debit, credit: credit,
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: Text('سند جدید - ${widget.account.title}', style: const TextStyle(fontSize: 14))),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Column(children: [
        _dateRow(),
        const SizedBox(height: 12),
        TextField(controller: _desc, decoration: const InputDecoration(labelText: 'شرح *', prefixIcon: Icon(Icons.notes))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: _qty, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'تعداد (جعبه)'))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: _weight, keyboardType: TextInputType.number,
              onChanged: (_) => _calc(), decoration: const InputDecoration(labelText: 'وزن (کیلو)'))),
        ]),
        const SizedBox(height: 12),
        TextField(controller: _price, keyboardType: TextInputType.number, onChanged: (_) => _calc(),
            decoration: const InputDecoration(labelText: 'فی (قیمت هر کیلو)', prefixIcon: Icon(Icons.price_change_outlined))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: _debit, keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.debtor, fontWeight: FontWeight.bold),
              decoration: InputDecoration(labelText: 'بدهکار', labelStyle: const TextStyle(color: AppColors.debtor),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.debtor))))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: _credit, keyboardType: TextInputType.number,
              style: const TextStyle(color: AppColors.creditor, fontWeight: FontWeight.bold),
              decoration: InputDecoration(labelText: 'بستانکار', labelStyle: const TextStyle(color: AppColors.creditor),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.creditor))))),
        ]),
        if (_error != null) ...[const SizedBox(height: 8), Text(_error!, style: const TextStyle(color: Colors.red))],
        const SizedBox(height: 24),
        SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving ? const SizedBox(width: 18, height: 18,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.save),
            label: const Text('ثبت سند'))),
      ])),
    ),
  );

  Widget _dateRow() => GestureDetector(
    onTap: () async {
      final ctrl = TextEditingController(text: _date);
      await showDialog(context: context, builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(title: const Text('تاریخ سند'),
          content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: '۱۴۰۳/۰۱/۰۱')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
            ElevatedButton(onPressed: () { _date = AppUtils.toEnglish(ctrl.text.trim()); Navigator.pop(context); },
                child: const Text('تایید')),
          ],
        ),
      ));
      setState(() {});
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10), color: Colors.white),
      child: Row(children: [
        const Icon(Icons.calendar_today, color: AppColors.blue, size: 20),
        const SizedBox(width: 10),
        const Text('تاریخ:', style: TextStyle(color: AppColors.textLight)),
        const SizedBox(width: 8),
        Text(AppUtils.toPersian(_date), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text)),
        const Spacer(),
        const Icon(Icons.edit, size: 16, color: AppColors.textLight),
      ]),
    ),
  );
}
