import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../database/db.dart';
import '../../models/models.dart';
import '../../utils/theme.dart';
import '../../utils/utils.dart';

class ImportSqliteScreen extends StatefulWidget {
  final AppUser user;
  const ImportSqliteScreen({super.key, required this.user});
  @override
  State<ImportSqliteScreen> createState() => _ImportSqliteScreenState();
}

class _ImportSqliteScreenState extends State<ImportSqliteScreen> {
  bool _loading = false;
  bool _done = false;
  String _status = '';
  final List<String> _log = [];

  void _addLog(String m) => setState(() => _log.add(m));

  // پیدا کردن فایل‌های SQLite در حافظه گوشی
  Future<List<File>> _findSqliteFiles() async {
    final found = <File>[];
    final searchDirs = <Directory>[];

    // Downloads
    final dl = Directory('/storage/emulated/0/Download');
    if (await dl.exists()) searchDirs.add(dl);

    // Documents  
    final doc = Directory('/storage/emulated/0/Documents');
    if (await doc.exists()) searchDirs.add(doc);

    // حافظه داخلی ریشه
    final root = Directory('/storage/emulated/0');
    if (await root.exists()) searchDirs.add(root);

    for (final dir in searchDirs) {
      try {
        final entities = await dir.list(recursive: false).toList();
        for (final e in entities) {
          if (e is File) {
            final name = e.path.split('/').last.toLowerCase();
            if ((name.endsWith('.sqlite') || name.endsWith('.db')) &&
                (name.contains('bed') || name.contains('bes') ||
                 name.contains('snd') || name.contains('mn_cd') ||
                 name.contains('mncd'))) {
              found.add(e);
            }
          }
        }
      } catch (_) {}
    }
    return found;
  }

  Future<void> _startImport() async {
    setState(() { _loading = true; _log.clear(); _done = false; _status = 'جستجوی فایل‌ها...'; });

    try {
      final files = await _findSqliteFiles();

      if (files.isEmpty) {
        _addLog('❌ هیچ فایل SQLite پیدا نشد!');
        _addLog('');
        _addLog('📂 فایل‌های زیر را در پوشه Downloads گوشی بگذارید:');
        _addLog('  • Bed.sqlite');
        _addLog('  • Bes.sqlite');
        _addLog('  • Snd.sqlite');
        _addLog('  • MN_Cd.sqlite');
        setState(() { _loading = false; _status = 'فایل پیدا نشد'; });
        return;
      }

      _addLog('✅ ${files.length} فایل پیدا شد');
      for (final f in files) {
        _addLog('  📄 ${f.path.split('/').last}');
      }
      _addLog('');

      setState(() => _status = 'پاک کردن داده‌های قدیمی...');
      await DB.clearAllData();
      _addLog('✅ داده‌های قدیمی پاک شد');

      // ترتیب: اول MN_Cd
      files.sort((a, b) {
        int rank(String p) {
          final n = p.split('/').last.toLowerCase();
          if (n.contains('mn_cd') || n.contains('mncd')) return 0;
          if (n.contains('snd')) return 1;
          if (n.contains('bed')) return 2;
          if (n.contains('bes')) return 3;
          return 4;
        }
        return rank(a.path).compareTo(rank(b.path));
      });

      int accCount = 0, docCount = 0, bedCount = 0, besCount = 0;

      for (final file in files) {
        final name = file.path.split('/').last.toLowerCase();
        setState(() => _status = 'پردازش ${file.path.split('/').last}...');

        final srcDb = await openDatabase(file.path, readOnly: true);

        if (name.contains('mn_cd') || name.contains('mncd')) {
          accCount += await _importAccounts(srcDb);
          _addLog('✅ حساب‌ها: $accCount عدد');
        } else if (name.contains('snd')) {
          docCount += await _importDocuments(srcDb);
          _addLog('✅ اسناد: $docCount عدد');
        } else if (name.contains('bed')) {
          bedCount += await _importBalances(srcDb, isDebtor: true);
          _addLog('✅ بدهکاران: $bedCount عدد');
        } else if (name.contains('bes')) {
          besCount += await _importBalances(srcDb, isDebtor: false);
          _addLog('✅ بستانکاران: $besCount عدد');
        }
        await srcDb.close();
      }

      _addLog('');
      _addLog('━━━━━━━━━━━━━━━━━━');
      _addLog('✅ وارد کردن تمام شد!');
      _addLog('📊 $accCount حساب  |  📄 $docCount سند');
      _addLog('🔴 $bedCount بدهکار  |  🔵 $besCount بستانکار');

      setState(() { _loading = false; _done = true; _status = 'موفق!'; });
    } catch (e) {
      _addLog('❌ خطا: $e');
      setState(() { _loading = false; _status = 'خطا!'; });
    }
  }

  Future<List<Map<String, dynamic>>> _allRows(Database db) async {
    final tables = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'");
    final rows = <Map<String, dynamic>>[];
    for (final t in tables) {
      try {
        final r = await db.query(t['name'] as String);
        rows.addAll(r);
      } catch (_) {}
    }
    return rows;
  }

  String? _find(Map<String, dynamic> row, List<String> keys) {
    for (final k in keys) {
      for (final rk in row.keys) {
        if (rk.toLowerCase().contains(k.toLowerCase())) {
          final v = row[rk];
          if (v != null && v.toString().trim().isNotEmpty && v.toString() != 'null') {
            return v.toString().trim();
          }
        }
      }
    }
    return null;
  }

  double _num(String? s) {
    if (s == null) return 0;
    s = AppUtils.toEnglish(s).replaceAll(',', '').replaceAll('،', '');
    return double.tryParse(s) ?? 0;
  }

  Future<int> _importAccounts(Database src) async {
    int count = 0;
    final rows = await _allRows(src);
    for (final row in rows) {
      final title = _find(row, ['onvan', 'title', 'name', 'nam']);
      if (title == null || title.isEmpty) continue;
      final grp = int.tryParse(_find(row, ['grp', 'group', 'gcd']) ?? '') ?? 20;
      try {
        await DB.insertAccount(Account(
          code: _find(row, ['cd', 'code', 'kd']) ?? 'A${count+1}',
          title: title, groupCode: grp,
          groupName: _gname(grp), createdAt: AppUtils.todayJalali(),
        ));
        count++;
      } catch (_) {}
    }
    return count;
  }

  Future<int> _importDocuments(Database src) async {
    int count = 0;
    final rows = await _allRows(src);
    for (final row in rows) {
      final debit = _num(_find(row, ['bed', 'bedekar', 'debit']));
      final credit = _num(_find(row, ['bes', 'bestankar', 'credit']));
      if (debit == 0 && credit == 0) continue;
      final code = _find(row, ['mn_cd', 'cd', 'code']) ?? '';
      final acc = await DB.getAccountByCode(code);
      if (acc == null) continue;
      final docNum = await DB.nextDocNumber();
      try {
        await DB.insertDocument(Document(
          docNumber: docNum,
          date: _find(row, ['dat', 'date', 'trikh']) ?? AppUtils.todayJalali(),
          accountId: acc.id!, accountCode: acc.code, accountTitle: acc.title,
          description: _find(row, ['sharr', 'sharh', 'desc']) ?? 'سند',
          quantity: _num(_find(row, ['tdad', 'tedad', 'qty'])).round(),
          weight: _num(_find(row, ['vazn', 'wazn', 'weight'])),
          unitPrice: _num(_find(row, ['fi', 'fee', 'price'])),
          debit: debit, credit: credit,
        ));
        count++;
      } catch (_) {}
    }
    return count;
  }

  Future<int> _importBalances(Database src, {required bool isDebtor}) async {
    int count = 0;
    final rows = await _allRows(src);
    for (final row in rows) {
      final title = _find(row, ['onvan', 'title', 'name']);
      if (title == null || title.isEmpty) continue;
      final balance = _num(_find(row, ['mnd', 'mande', 'balance']));
      if (balance <= 0) continue;
      Account? acc = await DB.getAccountByTitle(title);
      if (acc == null) {
        final grp = isDebtor ? 20 : 30;
        final code = await DB.nextAccountCode(grp);
        final id = await DB.insertAccount(Account(
          code: code, title: title, groupCode: grp,
          groupName: isDebtor ? 'خریداران' : 'فروشندگان',
          notes: _find(row, ['note', 'tozih']),
          createdAt: AppUtils.todayJalali(),
        ));
        acc = Account(id: id, code: code, title: title, groupCode: grp,
            groupName: isDebtor ? 'خریداران' : 'فروشندگان', createdAt: AppUtils.todayJalali());
      }
      final docNum = await DB.nextDocNumber();
      await DB.insertDocument(Document(
        docNumber: docNum, date: AppUtils.todayJalali(),
        accountId: acc.id!, accountCode: acc.code, accountTitle: acc.title,
        description: 'مانده از سیستم قدیم',
        debit: isDebtor ? balance : 0, credit: isDebtor ? 0 : balance,
      ));
      count++;
    }
    return count;
  }

  String _gname(int c) {
    const m = {11:'بانک‌ها',12:'سرمایه‌ها',13:'شرکا',14:'مخارج',
        15:'خرید و فروش',16:'کارمزدها',20:'خریداران',30:'فروشندگان'};
    return m[c] ?? 'سایر';
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('ورود اطلاعات از فایل')),
      body: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.blue.withOpacity(0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.blue.withOpacity(0.2))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.info_outline, color: AppColors.blue, size: 18),
              SizedBox(width: 8),
              Text('مراحل کار', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.blue)),
            ]),
            const SizedBox(height: 10),
            _step('۱', 'روی ویندوز اجرا_کنید.bat را دابل‌کلیک کنید'),
            _step('۲', '۴ فایل SQLite در پوشه sqlite_output ساخته می‌شود'),
            _step('۳', 'همه را از تلگرام/ایتا به گوشی بفرستید یا با USB کپی کنید'),
            _step('۴', 'فایل‌ها را در پوشه Downloads گوشی قرار دهید'),
            _step('۵', 'دکمه «جستجو و وارد کردن» را بزنید'),
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: const Row(children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 16),
                  SizedBox(width: 6),
                  Expanded(child: Text('اطلاعات قدیمی پاک و با جدید جایگزین می‌شود',
                      style: TextStyle(fontSize: 12, color: Colors.orange))),
                ])),
          ]),
        ),
        const SizedBox(height: 20),
        if (!_loading && !_done)
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: _startImport,
            icon: const Icon(Icons.search),
            label: const Text('جستجو و وارد کردن فایل‌ها'),
            style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          )),
        if (_loading) ...[
          const SizedBox(height: 20),
          const CircularProgressIndicator(color: AppColors.blue),
          const SizedBox(height: 10),
          Text(_status, style: const TextStyle(color: AppColors.textLight)),
        ],
        if (_log.isNotEmpty) ...[
          const SizedBox(height: 14),
          Expanded(child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(12)),
            child: ListView.builder(itemCount: _log.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(_log[i], style: TextStyle(
                      color: _log[i].startsWith('✅') ? const Color(0xFF4ADE80)
                          : _log[i].startsWith('❌') ? const Color(0xFFF87171)
                          : _log[i].startsWith('━') ? const Color(0xFF60A5FA)
                          : Colors.white70, fontSize: 13)),
                )),
          )),
        ],
        if (_done) ...[
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('بازگشت به منو اصلی'),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14)),
          )),
        ],
      ])),
    ),
  );

  Widget _step(String num, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(children: [
      Container(width: 22, height: 22,
          decoration: const BoxDecoration(color: AppColors.blue, shape: BoxShape.circle),
          child: Center(child: Text(num, style: const TextStyle(
              color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)))),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
    ]),
  );
}
