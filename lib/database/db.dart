import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/models.dart';
import '../utils/utils.dart';

class DB {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  static Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'midan_v1.db');
    return await openDatabase(path, version: 1, onCreate: _create);
  }

  static Future<void> _create(Database db, int v) async {
    await db.execute('''CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      role TEXT DEFAULT 'user',
      created_at TEXT NOT NULL
    )''');

    await db.execute('''CREATE TABLE accounts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      code TEXT,
      title TEXT NOT NULL,
      group_code INTEGER NOT NULL,
      group_name TEXT NOT NULL,
      phone TEXT, address TEXT, notes TEXT,
      created_at TEXT NOT NULL
    )''');

    await db.execute('''CREATE TABLE documents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      doc_number INTEGER NOT NULL,
      date TEXT NOT NULL,
      account_id INTEGER NOT NULL,
      account_code TEXT NOT NULL,
      account_title TEXT NOT NULL,
      description TEXT NOT NULL,
      quantity INTEGER DEFAULT 0,
      weight REAL DEFAULT 0,
      unit_price REAL DEFAULT 0,
      debit REAL DEFAULT 0,
      credit REAL DEFAULT 0,
      tashric TEXT, notes TEXT,
      FOREIGN KEY (account_id) REFERENCES accounts(id)
    )''');

    // ادمین پیش‌فرض
    await db.insert('users', {
      'username': 'admin',
      'password_hash': _hash('admin123'),
      'role': 'admin',
      'created_at': AppUtils.todayJalali(),
    });
  }

  static String _hash(String p) =>
      sha256.convert(utf8.encode(p)).toString();

  // ─── Auth ──────────────────────────────────────────────
  static Future<AppUser?> login(String u, String p) async {
    final db = await database;
    final rows = await db.query('users',
        where: 'username=? AND password_hash=?', whereArgs: [u, _hash(p)]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  static Future<List<AppUser>> getAllUsers() async {
    final db = await database;
    return (await db.query('users')).map((r) => AppUser.fromMap(r)).toList();
  }

  static Future<void> insertUser(AppUser u) async {
    final db = await database;
    await db.insert('users', {
      'username': u.username,
      'password_hash': _hash(u.passwordHash),
      'role': u.role,
      'created_at': u.createdAt,
    });
  }

  static Future<void> deleteUser(int id) async =>
      (await database).delete('users', where: 'id=?', whereArgs: [id]);

  // ─── Accounts ──────────────────────────────────────────
  static Future<List<Account>> getAllAccounts() async {
    final db = await database;
    final rows = await db.query('accounts', orderBy: 'group_code ASC, code ASC');
    return rows.map((r) => Account.fromMap(r)).toList();
  }

  static Future<Account?> getAccountByCode(String code) async {
    final db = await database;
    final rows = await db.query('accounts', where: 'code=?', whereArgs: [code]);
    return rows.isEmpty ? null : Account.fromMap(rows.first);
  }

  static Future<Account?> getAccountByTitle(String title) async {
    final db = await database;
    final rows = await db.query('accounts', where: 'title=?', whereArgs: [title]);
    return rows.isEmpty ? null : Account.fromMap(rows.first);
  }

  static Future<int> insertAccount(Account a) async =>
      (await database).insert('accounts', a.toMap());

  static Future<void> updateAccount(Account a) async =>
      (await database).update('accounts', a.toMap(),
          where: 'id=?', whereArgs: [a.id]);

  static Future<void> deleteAccount(int id) async {
    final db = await database;
    await db.delete('accounts', where: 'id=?', whereArgs: [id]);
    await db.delete('documents', where: 'account_id=?', whereArgs: [id]);
  }

  static Future<String> nextAccountCode(int groupCode) async {
    final db = await database;
    final rows = await db.query('accounts',
        where: 'group_code=?', whereArgs: [groupCode],
        orderBy: 'id DESC', limit: 1);
    if (rows.isEmpty) return '${groupCode}00001';
    final last = rows.first['code']?.toString() ?? '0';
    final num = int.tryParse(last.replaceAll(RegExp(r'\D'), '')) ?? 0;
    return (num + 1).toString();
  }

  // ─── Documents ─────────────────────────────────────────
  static Future<int> nextDocNumber() async {
    final db = await database;
    final rows = await db.query('documents', orderBy: 'doc_number DESC', limit: 1);
    return rows.isEmpty ? 1 : ((rows.first['doc_number'] as int?) ?? 0) + 1;
  }

  static Future<int> insertDocument(Document d) async =>
      (await database).insert('documents', d.toMap());

  static Future<void> deleteDocument(int id) async =>
      (await database).delete('documents', where: 'id=?', whereArgs: [id]);

  static Future<List<Document>> getDocsByAccount(int accountId,
      {String? from, String? to}) async {
    final db = await database;
    String where = 'account_id=?';
    List<dynamic> args = [accountId];
    if (from != null) { where += ' AND date>=?'; args.add(from); }
    if (to != null)   { where += ' AND date<=?'; args.add(to); }
    final rows = await db.query('documents',
        where: where, whereArgs: args, orderBy: 'doc_number ASC');
    return rows.map((r) => Document.fromMap(r)).toList();
  }

  static Future<List<Document>> getAllDocs({String? from, String? to}) async {
    final db = await database;
    String? where;
    List<dynamic> args = [];
    if (from != null && to != null) {
      where = 'date>=? AND date<=?';
      args = [from, to];
    }
    final rows = await db.query('documents',
        where: where, whereArgs: args.isEmpty ? null : args,
        orderBy: 'doc_number ASC');
    return rows.map((r) => Document.fromMap(r)).toList();
  }

  // ─── Summaries ─────────────────────────────────────────
  static Future<List<AccountSummary>> getDebtors({String? from, String? to}) async =>
      _summaries(isDebtors: true, from: from, to: to);

  static Future<List<AccountSummary>> getCreditors({String? from, String? to}) async =>
      _summaries(isDebtors: false, from: from, to: to);

  static Future<List<AccountSummary>> _summaries(
      {required bool isDebtors, String? from, String? to}) async {
    final accounts = await getAllAccounts();
    final result = <AccountSummary>[];
    for (final acc in accounts) {
      final docs = await getDocsByAccount(acc.id!, from: from, to: to);
      if (docs.isEmpty) continue;
      double d = 0, c = 0;
      for (final doc in docs) { d += doc.debit; c += doc.credit; }
      final bal = d - c;
      if (isDebtors && bal > 0) {
        result.add(AccountSummary(account: acc, totalDebit: d,
            totalCredit: c, balance: bal, notes: acc.notes));
      } else if (!isDebtors && bal < 0) {
        result.add(AccountSummary(account: acc, totalDebit: d,
            totalCredit: c, balance: bal.abs(), notes: acc.notes));
      }
    }
    result.sort((a, b) => b.balance.compareTo(a.balance));
    return result;
  }

  static Future<List<AccountSummary>> getAllSummaries(
      {String? from, String? to}) async {
    final accounts = await getAllAccounts();
    final result = <AccountSummary>[];
    for (final acc in accounts) {
      final docs = await getDocsByAccount(acc.id!, from: from, to: to);
      if (docs.isEmpty) continue;
      double d = 0, c = 0;
      for (final doc in docs) { d += doc.debit; c += doc.credit; }
      result.add(AccountSummary(account: acc, totalDebit: d,
          totalCredit: c, balance: d - c, notes: acc.notes));
    }
    return result;
  }

  // ─── Stats ─────────────────────────────────────────────
  static Future<Map<String, double>> getDashboardStats() async {
    final db = await database;
    final docs = await db.query('documents');
    double d = 0, c = 0;
    for (final r in docs) {
      d += (r['debit'] as num?)?.toDouble() ?? 0;
      c += (r['credit'] as num?)?.toDouble() ?? 0;
    }
    final accs = await db.query('accounts');
    return {'total_debit': d, 'total_credit': c,
            'balance': d - c, 'accounts': accs.length.toDouble()};
  }

  // ─── Import helpers ────────────────────────────────────
  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete('documents');
    await db.delete('accounts');
  }
}
