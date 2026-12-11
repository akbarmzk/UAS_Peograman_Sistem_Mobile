import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/providers/local_db_provider.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late LocalDbProvider dbProvider;
  const userId = 'user_test_1';

  setUp(() async {
    dbProvider = LocalDbProvider(customPath: inMemoryDatabasePath);
    await dbProvider.database;
  });

  tearDown(() async {
    await dbProvider.close();
  });

  test('stores and retrieves default categories offline', () async {
    final defaults = DefaultCategories.buildForUser(userId);
    await dbProvider.upsertCategories(defaults);

    final fetched = await dbProvider.getCategories(userId);
    expect(fetched.length, defaults.length);
  });

  test('performs full offline CRUD and computes integer balance accurately',
      () async {
    final now = DateTime(2026, 12, 9, 10, 0);
    final incomeTx = TransactionModel(
      id: 'tx-1',
      userId: userId,
      type: AppConstants.typeIncome,
      amount: 2500000,
      categoryId: 'cat_inc_gaji_$userId',
      description: 'Gaji Bulanan',
      date: now,
      createdAt: now,
      updatedAt: now,
      syncStatus: AppConstants.syncPendingCreate,
    );

    final expenseTx = TransactionModel(
      id: 'tx-2',
      userId: userId,
      type: AppConstants.typeExpense,
      amount: 150000,
      categoryId: 'cat_exp_makanan_$userId',
      description: 'Makan Siang',
      date: now,
      createdAt: now,
      updatedAt: now,
      syncStatus: AppConstants.syncPendingCreate,
    );

    // Create
    await dbProvider.upsertTransaction(incomeTx);
    await dbProvider.upsertTransaction(expenseTx);

    var all = await dbProvider.getTransactions(userId);
    expect(all.length, 2);

    // Balance = Total Income - Total Expense
    final totalIncome = all
        .where((t) => t.isIncome)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final totalExpense = all
        .where((t) => t.isExpense)
        .fold<int>(0, (sum, t) => sum + t.amount);
    expect(totalIncome - totalExpense, 2350000);

    // Update
    final updatedExpense = expenseTx.copyWith(
      amount: 200000,
      description: 'Makan Malam',
      syncStatus: AppConstants.syncPendingUpdate,
      updatedAt: now.add(const Duration(minutes: 5)),
    );
    await dbProvider.upsertTransaction(updatedExpense);

    final fetchedUpdated = await dbProvider.getTransactionById('tx-2');
    expect(fetchedUpdated?.amount, 200000);
    expect(fetchedUpdated?.description, 'Makan Malam');

    // Pending sync queue
    final pending = await dbProvider.getPendingSyncTransactions(userId);
    expect(pending.length, 2);

    // Mark synced
    await dbProvider.markTransactionSynced('tx-1');
    await dbProvider.markTransactionSynced('tx-2');
    final pendingAfterSync = await dbProvider.getPendingSyncTransactions(userId);
    expect(pendingAfterSync, isEmpty);

    // Soft delete (hidden from UI, stays in sync queue)
    await dbProvider.softDeleteTransaction('tx-2', DateTime.now());
    all = await dbProvider.getTransactions(userId);
    expect(all.length, 1);
    expect(all.first.id, 'tx-1');

    final pendingDelete = await dbProvider.getPendingSyncTransactions(userId);
    expect(pendingDelete.length, 1);
    expect(pendingDelete.first.syncStatus, AppConstants.syncPendingDelete);

    // Hard delete after remote sync
    await dbProvider.hardDeleteTransaction('tx-2');
    expect(await dbProvider.getTransactionById('tx-2'), isNull);
  });
}
