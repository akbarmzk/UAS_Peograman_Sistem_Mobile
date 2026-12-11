import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';

/// Local SQLite database provider for offline-first storage.
/// Falls back to an in-memory store on Flutter Web where sqflite is unsupported.
class LocalDbProvider {
  Database? _db;
  final String? _customPath;

  final Map<String, TransactionModel> _webTransactions = {};
  final Map<String, CategoryModel> _webCategories = {};

  LocalDbProvider({String? customPath}) : _customPath = customPath;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = _customPath ?? p.join(await getDatabasesPath(), AppConstants.dbName);
    return openDatabase(
      dbPath,
      version: AppConstants.dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            category_id TEXT NOT NULL,
            description TEXT NOT NULL,
            date INTEGER NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            sync_status TEXT NOT NULL,
            is_deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE INDEX idx_transactions_user_date
          ON transactions (user_id, date DESC)
        ''');

        await db.execute('''
          CREATE TABLE categories (
            id TEXT PRIMARY KEY,
            user_id TEXT NOT NULL,
            name TEXT NOT NULL,
            type TEXT NOT NULL,
            icon TEXT NOT NULL,
            color INTEGER NOT NULL,
            sync_status TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  // -------------------- TRANSACTIONS --------------------

  Future<void> upsertTransaction(TransactionModel tx) async {
    if (kIsWeb) {
      _webTransactions[tx.id] = tx;
      return;
    }
    final db = await database;
    await db.insert(
      'transactions',
      tx.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertTransactions(List<TransactionModel> items) async {
    if (items.isEmpty) return;
    if (kIsWeb) {
      for (final tx in items) {
        _webTransactions[tx.id] = tx;
      }
      return;
    }
    final db = await database;
    final batch = db.batch();
    for (final tx in items) {
      batch.insert(
        'transactions',
        tx.toSqliteMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<TransactionModel>> getTransactions(String userId) async {
    if (kIsWeb) {
      final list = _webTransactions.values
          .where((tx) => tx.userId == userId && !tx.isDeleted)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return list;
    }
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionModel.fromSqliteMap).toList();
  }

  Future<List<TransactionModel>> getPendingSyncTransactions(String userId) async {
    if (kIsWeb) {
      return _webTransactions.values
          .where((tx) =>
              tx.userId == userId && tx.syncStatus != AppConstants.syncSynced)
          .toList();
    }
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ? AND sync_status != ?',
      whereArgs: [userId, AppConstants.syncSynced],
    );
    return rows.map(TransactionModel.fromSqliteMap).toList();
  }

  Future<TransactionModel?> getTransactionById(String id) async {
    if (kIsWeb) return _webTransactions[id];
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TransactionModel.fromSqliteMap(rows.first);
  }

  Future<void> softDeleteTransaction(String id, DateTime updatedAt) async {
    if (kIsWeb) {
      final existing = _webTransactions[id];
      if (existing != null) {
        _webTransactions[id] = existing.copyWith(
          isDeleted: true,
          syncStatus: AppConstants.syncPendingDelete,
          updatedAt: updatedAt,
        );
      }
      return;
    }
    final db = await database;
    await db.update(
      'transactions',
      {
        'is_deleted': 1,
        'sync_status': AppConstants.syncPendingDelete,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> hardDeleteTransaction(String id) async {
    if (kIsWeb) {
      _webTransactions.remove(id);
      return;
    }
    final db = await database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markTransactionSynced(String id) async {
    if (kIsWeb) {
      final existing = _webTransactions[id];
      if (existing != null) {
        _webTransactions[id] = existing.copyWith(
          syncStatus: AppConstants.syncSynced,
        );
      }
      return;
    }
    final db = await database;
    await db.update(
      'transactions',
      {'sync_status': AppConstants.syncSynced},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- CATEGORIES --------------------

  Future<void> upsertCategory(CategoryModel category) async {
    if (kIsWeb) {
      _webCategories[category.id] = category;
      return;
    }
    final db = await database;
    await db.insert(
      'categories',
      category.toSqliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> upsertCategories(List<CategoryModel> categories) async {
    if (categories.isEmpty) return;
    if (kIsWeb) {
      for (final cat in categories) {
        _webCategories[cat.id] = cat;
      }
      return;
    }
    final db = await database;
    final batch = db.batch();
    for (final cat in categories) {
      batch.insert(
        'categories',
        cat.toSqliteMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<CategoryModel>> getCategories(String userId) async {
    if (kIsWeb) {
      final list = _webCategories.values
          .where((cat) => cat.userId == userId)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return list;
    }
    final db = await database;
    final rows = await db.query(
      'categories',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'type ASC, name ASC',
    );
    return rows.map(CategoryModel.fromSqliteMap).toList();
  }

  Future<List<CategoryModel>> getPendingSyncCategories(String userId) async {
    if (kIsWeb) {
      return _webCategories.values
          .where((cat) =>
              cat.userId == userId && cat.syncStatus != AppConstants.syncSynced)
          .toList();
    }
    final db = await database;
    final rows = await db.query(
      'categories',
      where: 'user_id = ? AND sync_status != ?',
      whereArgs: [userId, AppConstants.syncSynced],
    );
    return rows.map(CategoryModel.fromSqliteMap).toList();
  }

  Future<void> markCategorySynced(String id) async {
    if (kIsWeb) {
      final existing = _webCategories[id];
      if (existing != null) {
        _webCategories[id] = existing.copyWith(
          syncStatus: AppConstants.syncSynced,
        );
      }
      return;
    }
    final db = await database;
    await db.update(
      'categories',
      {'sync_status': AppConstants.syncSynced},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
