class AppUser {
  final int? id;
  final String username;
  final String passwordHash;
  final String role;
  final String createdAt;

  AppUser({this.id, required this.username, required this.passwordHash,
           this.role = 'user', required this.createdAt});

  Map<String, dynamic> toMap() => {
    'id': id, 'username': username, 'password_hash': passwordHash,
    'role': role, 'created_at': createdAt,
  };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    id: m['id'], username: m['username'], passwordHash: m['password_hash'],
    role: m['role'] ?? 'user', createdAt: m['created_at'] ?? '',
  );
}

class Account {
  final int? id;
  final String code;
  final String title;
  final int groupCode;
  final String groupName;
  final String? phone;
  final String? address;
  final String? notes;
  final String createdAt;

  Account({this.id, required this.code, required this.title,
           required this.groupCode, required this.groupName,
           this.phone, this.address, this.notes, required this.createdAt});

  Map<String, dynamic> toMap() => {
    'id': id, 'code': code, 'title': title,
    'group_code': groupCode, 'group_name': groupName,
    'phone': phone, 'address': address,
    'notes': notes, 'created_at': createdAt,
  };

  factory Account.fromMap(Map<String, dynamic> m) => Account(
    id: m['id'], code: m['code'] ?? '', title: m['title'] ?? '',
    groupCode: m['group_code'] ?? 0, groupName: m['group_name'] ?? '',
    phone: m['phone'], address: m['address'],
    notes: m['notes'], createdAt: m['created_at'] ?? '',
  );

  Account copyWith({int? id, String? code, String? title, int? groupCode,
      String? groupName, String? phone, String? address,
      String? notes, String? createdAt}) => Account(
    id: id ?? this.id, code: code ?? this.code, title: title ?? this.title,
    groupCode: groupCode ?? this.groupCode, groupName: groupName ?? this.groupName,
    phone: phone ?? this.phone, address: address ?? this.address,
    notes: notes ?? this.notes, createdAt: createdAt ?? this.createdAt,
  );
}

class Document {
  final int? id;
  final int docNumber;
  final String date;
  final int accountId;
  final String accountCode;
  final String accountTitle;
  final String description;
  final int quantity;
  final double weight;
  final double unitPrice;
  final double debit;
  final double credit;
  final String? tashric;
  final String? notes;

  Document({this.id, required this.docNumber, required this.date,
            required this.accountId, required this.accountCode,
            required this.accountTitle, required this.description,
            this.quantity = 0, this.weight = 0, this.unitPrice = 0,
            this.debit = 0, this.credit = 0, this.tashric, this.notes});

  Map<String, dynamic> toMap() => {
    'id': id, 'doc_number': docNumber, 'date': date,
    'account_id': accountId, 'account_code': accountCode,
    'account_title': accountTitle, 'description': description,
    'quantity': quantity, 'weight': weight, 'unit_price': unitPrice,
    'debit': debit, 'credit': credit, 'tashric': tashric, 'notes': notes,
  };

  factory Document.fromMap(Map<String, dynamic> m) => Document(
    id: m['id'], docNumber: m['doc_number'] ?? 0, date: m['date'] ?? '',
    accountId: m['account_id'] ?? 0, accountCode: m['account_code'] ?? '',
    accountTitle: m['account_title'] ?? '', description: m['description'] ?? '',
    quantity: m['quantity'] ?? 0,
    weight: (m['weight'] ?? 0).toDouble(),
    unitPrice: (m['unit_price'] ?? 0).toDouble(),
    debit: (m['debit'] ?? 0).toDouble(),
    credit: (m['credit'] ?? 0).toDouble(),
    tashric: m['tashric'], notes: m['notes'],
  );
}

class AccountSummary {
  final Account account;
  final double totalDebit;
  final double totalCredit;
  final double balance;
  final String? notes;

  AccountSummary({required this.account, required this.totalDebit,
                  required this.totalCredit, required this.balance, this.notes});
}
