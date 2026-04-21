import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';

class DbRepository {
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'expense.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE expenses(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            amount REAL NOT NULL,
            note TEXT,
            categoryId INTEGER,
            FOREIGN KEY(categoryId) REFERENCES categories(id)
          )
        ''');
        // Seed dữ liệu mặc định
        await db.insert('categories', {'name': 'Ăn uống'});
        await db.insert('categories', {'name': 'Di chuyển'});
        await db.insert('categories', {'name': 'Mua sắm'});
        await db.insert('categories', {'name': 'Giải trí'});
        await db.insert('categories', {'name': 'Khác'});
      },
    );
  }

  // ---- CATEGORIES ----
  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories');
    return rows.map(Category.fromMap).toList();
  }

  // ---- EXPENSES ----
  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT e.*, c.name AS categoryName
      FROM expenses e
      LEFT JOIN categories c ON e.categoryId = c.id
      ORDER BY e.id DESC
    ''');
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> insertExpense(Expense e) async {
    final db = await database;
    return db.insert('expenses', e.toMap());
  }

  Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update('expenses', e.toMap(),
        where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Tổng tiền theo từng category
  Future<List<Map<String, dynamic>>> getTotalByCategory() async {
    final db = await database;
    return db.rawQuery('''
      SELECT c.name AS categoryName, SUM(e.amount) AS total
      FROM expenses e
      LEFT JOIN categories c ON e.categoryId = c.id
      GROUP BY e.categoryId
      ORDER BY total DESC
    ''');
  }
}