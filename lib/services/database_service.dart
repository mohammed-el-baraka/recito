import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/receipt.dart';

/// Local SQLite repository for storing and querying receipts offline.
class DatabaseService {
  DatabaseService({
    this.databaseFactoryOverride,
    this.dbPath,
  });

  static const String _tableName = 'receipts';
  static const int _databaseVersion = 1;

  final DatabaseFactory? databaseFactoryOverride;
  final String? dbPath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final factory = databaseFactoryOverride ?? databaseFactory;
    final String path;
    if (dbPath != null) {
      path = dbPath!;
    } else {
      final dbDir = await getDatabasesPath();
      path = p.join(dbDir, 'recito.db');
    }

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_tableName (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              merchant TEXT NOT NULL,
              total REAL NOT NULL,
              currency TEXT NOT NULL,
              category TEXT NOT NULL,
              date TEXT NOT NULL,
              image_path TEXT,
              notes TEXT
            )
          ''');
          await db.execute(
            'CREATE INDEX idx_receipts_date ON $_tableName(date DESC)',
          );
        },
      ),
    );
  }

  /// Inserts a new [receipt] and returns it with its generated database `id`.
  Future<Receipt> insertReceipt(Receipt receipt) async {
    final db = await database;
    final row = receipt.toMap()..remove('id');
    final id = await db.insert(
      _tableName,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return receipt.copyWith(id: id);
  }

  /// Returns all receipts sorted chronologically (newest first).
  Future<List<Receipt>> getAllReceipts() async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Receipt.fromMap).toList();
  }

  /// Returns receipts for a specific [year] and [month] (1-12), newest first.
  Future<List<Receipt>> getReceiptsForMonth(int year, int month) async {
    final db = await database;
    final prefix = _monthPrefix(year, month);
    final rows = await db.query(
      _tableName,
      where: 'date LIKE ?',
      whereArgs: ['$prefix%'],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Receipt.fromMap).toList();
  }

  /// Fetches a single receipt by [id], or `null` if not found.
  Future<Receipt?> getReceiptById(int id) async {
    final db = await database;
    final rows = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Receipt.fromMap(rows.first);
  }

  /// Updates an existing [receipt] and returns the number of rows affected.
  Future<int> updateReceipt(Receipt receipt) async {
    final id = receipt.id;
    if (id == null) {
      throw ArgumentError('Cannot update a receipt without an id.');
    }
    final db = await database;
    return db.update(
      _tableName,
      receipt.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deletes the receipt with [id] and returns the number of deleted rows.
  Future<int> deleteReceipt(int id) async {
    final db = await database;
    return db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Searches receipts by merchant or notes, optionally scoped to [year] & [month].
  Future<List<Receipt>> searchReceipts(
    String query, {
    int? year,
    int? month,
  }) async {
    final db = await database;
    final trimmed = query.trim();
    final conditions = <String>[];
    final args = <Object?>[];

    if (year != null && month != null) {
      conditions.add('date LIKE ?');
      args.add('${_monthPrefix(year, month)}%');
    }

    if (trimmed.isNotEmpty) {
      conditions.add("(LOWER(merchant) LIKE ? OR LOWER(COALESCE(notes, '')) LIKE ?)");
      final pattern = '%${trimmed.toLowerCase()}%';
      args.add(pattern);
      args.add(pattern);
    }

    final rows = await db.query(
      _tableName,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Receipt.fromMap).toList();
  }

  String _monthPrefix(int year, int month) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    return '$y-$m-';
  }

  /// Closes the underlying SQLite connection.
  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
