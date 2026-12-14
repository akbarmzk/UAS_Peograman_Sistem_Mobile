import 'package:uuid/uuid.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/providers/firestore_provider.dart';
import 'package:fintrack/data/providers/local_db_provider.dart';
import 'package:fintrack/data/services/connectivity_service.dart';

/// Offline-first repository for transactions with SQLite & Firestore sync.
class TransactionRepository {
  final LocalDbProvider _localDb;
  final FirestoreProvider _firestore;
  final ConnectivityService _connectivity;
  final Uuid _uuid = const Uuid();

  TransactionRepository({
    required this._localDb,
    required this._firestore,
    required this._connectivity,
  });

  Future<List<TransactionModel>> getTransactions(String userId) {
    return _localDb.getTransactions(userId);
  }

  Future<TransactionModel> createTransaction({
    required String userId,
    required String type,
    required int amount,
    required String categoryId,
    required String description,
    required DateTime date,
  }) async {
    final now = DateTime.now();
    final tx = TransactionModel(
      id: _uuid.v4(),
      userId: userId,
      type: type,
      amount: amount,
      categoryId: categoryId,
      description: description.trim(),
      date: date,
      createdAt: now,
      updatedAt: now,
      syncStatus: AppConstants.syncPendingCreate,
      isDeleted: false,
    );

    await _localDb.upsertTransaction(tx);

    if (_connectivity.isOnline.value) {
      // Best-effort remote sync; never block the local save on remote I/O.
      _syncCreatedTransaction(tx);
    }

    return tx;
  }

  Future<void> _syncCreatedTransaction(TransactionModel tx) async {
    try {
      await _firestore.upsertTransaction(tx);
      await _localDb.markTransactionSynced(tx.id);
    } catch (_) {
      // Keep pending status for the next sync attempt.
    }
  }

  Future<TransactionModel> updateTransaction(TransactionModel existing) async {
    final updated = existing.copyWith(
      updatedAt: DateTime.now(),
      syncStatus: AppConstants.syncPendingUpdate,
    );

    await _localDb.upsertTransaction(updated);

    if (_connectivity.isOnline.value) {
      // Best-effort remote sync; never block the local save on remote I/O.
      _syncUpdatedTransaction(updated);
    }

    return updated;
  }

  Future<void> _syncUpdatedTransaction(TransactionModel tx) async {
    try {
      await _firestore.upsertTransaction(tx);
      await _localDb.markTransactionSynced(tx.id);
    } catch (_) {
      // Keep pending status for the next sync attempt.
    }
  }

  Future<void> deleteTransaction(String userId, String txId) async {
    final now = DateTime.now();
    await _localDb.softDeleteTransaction(txId, now);

    if (_connectivity.isOnline.value) {
      // Best-effort remote sync; never block the local delete on remote I/O.
      _syncDeletedTransaction(userId, txId);
    }
  }

  Future<void> _syncDeletedTransaction(String userId, String txId) async {
    try {
      await _firestore.deleteTransaction(userId, txId);
      await _localDb.hardDeleteTransaction(txId);
    } catch (_) {
      // Keep pending delete status for the next sync attempt.
    }
  }

  /// Synchronizes pending local mutations to Firestore and pulls remote changes
  /// using last-write-wins (updatedAt) without duplicating records.
  Future<int> syncTransactions(String userId) async {
    if (!_connectivity.isOnline.value) return 0;

    int syncedCount = 0;
    final pending = await _localDb.getPendingSyncTransactions(userId);

    for (final tx in pending) {
      try {
        if (tx.isDeleted || tx.syncStatus == AppConstants.syncPendingDelete) {
          await _firestore.deleteTransaction(userId, tx.id);
          await _localDb.hardDeleteTransaction(tx.id);
        } else {
          await _firestore.upsertTransaction(tx);
          await _localDb.markTransactionSynced(tx.id);
        }
        syncedCount++;
      } catch (_) {
        // Keep pending status for next sync attempt
      }
    }

    // Pull remote changes best-effort; pending local writes were already attempted.
    try {
      final remoteList = await _firestore.fetchTransactions(userId);
      final toSaveLocally = <TransactionModel>[];

      for (final remote in remoteList) {
        final local = await _localDb.getTransactionById(remote.id);
        if (local == null) {
          toSaveLocally.add(remote);
        } else if (local.syncStatus == AppConstants.syncSynced &&
            remote.updatedAt.isAfter(local.updatedAt)) {
          toSaveLocally.add(remote);
        }
      }

      if (toSaveLocally.isNotEmpty) {
        await _localDb.upsertTransactions(toSaveLocally);
      }
    } catch (_) {
      // Remote fetch failed or timed out; local data remains the source of truth.
    }

    return syncedCount;
  }
}
