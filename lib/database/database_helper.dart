import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/savings_goal.dart';
import '../models/transaction.dart' as model;
import '../models/asset.dart';
import '../models/debt.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('piggy_bank.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE savings_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        target_amount REAL NOT NULL,
        current_amount REAL DEFAULT 0,
        icon TEXT DEFAULT '🎯',
        color_value INTEGER DEFAULT 0xFF6750A4,
        target_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_completed INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE assets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        note TEXT,
        updated_at TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        interest_rate REAL DEFAULT 0,
        monthly_payment REAL DEFAULT 0,
        payoff_date TEXT,
        category TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_tx_date ON transactions(date)');
    await db.execute('CREATE INDEX idx_tx_type ON transactions(type)');
    await db.execute('CREATE INDEX idx_tx_category ON transactions(category)');
  }

  // ==================== Savings Goals ====================

  Future<int> insertGoal(SavingsGoal goal) async {
    final db = await database;
    return await db.insert('savings_goals', goal.toMap());
  }

  Future<List<SavingsGoal>> getGoals({bool includeCompleted = true}) async {
    final db = await database;
    String where = includeCompleted ? '' : 'WHERE is_completed = 0';
    final maps = await db.query('savings_goals',
        orderBy: 'created_at DESC',
        where: includeCompleted ? null : 'is_completed = ?',
        whereArgs: includeCompleted ? null : [0]);
    return maps.map((m) => SavingsGoal.fromMap(m)).toList();
  }

  Future<SavingsGoal?> getGoalById(int id) async {
    final db = await database;
    final maps = await db.query('savings_goals', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return SavingsGoal.fromMap(maps.first);
  }

  Future<int> updateGoal(SavingsGoal goal) async {
    final db = await database;
    return await db.update('savings_goals', goal.toMap(),
        where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<int> deleteGoal(int id) async {
    final db = await database;
    return await db.delete('savings_goals', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalCurrentSavings() async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT SUM(current_amount) as total FROM savings_goals WHERE is_completed = 0');
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ==================== Transactions ====================

  Future<int> insertTransaction(model.Transaction tx) async {
    final db = await database;
    return await db.insert('transactions', tx.toMap());
  }

  Future<List<model.Transaction>> getTransactions({
    int? limit,
    int? offset,
    DateTime? from,
    DateTime? to,
    String? type,
  }) async {
    final db = await database;
    List<String> whereClauses = [];
    List<dynamic> whereArgs = [];

    if (from != null) {
      whereClauses.add('date >= ?');
      whereArgs.add(from.toIso8601String().substring(0, 10));
    }
    if (to != null) {
      whereClauses.add('date <= ?');
      whereArgs.add(to.toIso8601String().substring(0, 10));
    }
    if (type != null) {
      whereClauses.add('type = ?');
      whereArgs.add(type);
    }

    final maps = await db.query(
      'transactions',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'date DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    return maps.map((m) => model.Transaction.fromMap(m)).toList();
  }

  Future<int> updateTransaction(model.Transaction tx) async {
    final db = await database;
    return await db.update('transactions', tx.toMap(),
        where: 'id = ?', whereArgs: [tx.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getMonthlySummary(int year, int month) async {
    final db = await database;
    final prefix = '$year-${month.toString().padLeft(2, '0')}';
    final result = await db.rawQuery('''
      SELECT type, SUM(amount) as total
      FROM transactions
      WHERE date LIKE '$prefix%'
      GROUP BY type
    ''');
    double income = 0, expense = 0;
    for (final row in result) {
      if (row['type'] == 'income') {
        income = (row['total'] as num).toDouble();
      } else {
        expense = (row['total'] as num).toDouble();
      }
    }
    return {'income': income, 'expense': expense};
  }

  Future<List<Map<String, dynamic>>> getCategoryBreakdown(
      int year, int month, String type) async {
    final db = await database;
    final prefix = '$year-${month.toString().padLeft(2, '0')}';
    return await db.rawQuery('''
      SELECT category, SUM(amount) as total
      FROM transactions
      WHERE date LIKE '$prefix%' AND type = ?
      GROUP BY category
      ORDER BY total DESC
    ''', [type]);
  }

  // ==================== Assets ====================

  Future<int> insertAsset(Asset asset) async {
    final db = await database;
    return await db.insert('assets', asset.toMap());
  }

  Future<List<Asset>> getAssets() async {
    final db = await database;
    final maps = await db.query('assets', orderBy: 'created_at DESC');
    return maps.map((m) => Asset.fromMap(m)).toList();
  }

  Future<int> updateAsset(Asset asset) async {
    final db = await database;
    return await db.update('assets', asset.toMap(),
        where: 'id = ?', whereArgs: [asset.id]);
  }

  Future<int> deleteAsset(int id) async {
    final db = await database;
    return await db.delete('assets', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalAssets() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT SUM(amount) as total FROM assets');
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ==================== Debts ====================

  Future<int> insertDebt(Debt debt) async {
    final db = await database;
    return await db.insert('debts', debt.toMap());
  }

  Future<List<Debt>> getDebts() async {
    final db = await database;
    final maps = await db.query('debts', orderBy: 'created_at DESC');
    return maps.map((m) => Debt.fromMap(m)).toList();
  }

  Future<int> updateDebt(Debt debt) async {
    final db = await database;
    return await db.update('debts', debt.toMap(),
        where: 'id = ?', whereArgs: [debt.id]);
  }

  Future<int> deleteDebt(int id) async {
    final db = await database;
    return await db.delete('debts', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalDebts() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT SUM(amount) as total FROM debts');
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ==================== Utils ====================

  Future<void> close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
