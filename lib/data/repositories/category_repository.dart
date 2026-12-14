import 'package:uuid/uuid.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/providers/firestore_provider.dart';
import 'package:fintrack/data/providers/local_db_provider.dart';
import 'package:fintrack/data/services/connectivity_service.dart';

/// Offline-first repository for transaction categories.
class CategoryRepository {
  final LocalDbProvider _localDb;
  final FirestoreProvider _firestore;
  final ConnectivityService _connectivity;
  final Uuid _uuid = const Uuid();

  CategoryRepository({
    required this._localDb,
    required this._firestore,
    required this._connectivity,
  });

  Future<List<CategoryModel>> getCategories(String userId) async {
    var local = await _localDb.getCategories(userId);
    if (local.isEmpty) {
      final defaults = DefaultCategories.buildForUser(userId);
      await _localDb.upsertCategories(defaults);
      local = defaults;
      if (_connectivity.isOnline.value) {
        try {
          await _firestore.seedCategories(userId, defaults);
        } catch (_) {}
      }
    }
    return local;
  }

  Future<CategoryModel> addCategory({
    required String userId,
    required String name,
    required String type,
    required String icon,
    required int color,
  }) async {
    final category = CategoryModel(
      id: 'cat_${_uuid.v4()}',
      userId: userId,
      name: name.trim(),
      type: type,
      icon: icon,
      color: color,
      syncStatus: AppConstants.syncPendingCreate,
    );

    await _localDb.upsertCategory(category);

    if (_connectivity.isOnline.value) {
      // Best-effort remote sync; never block local category creation on remote I/O.
      _syncCreatedCategory(category);
    }

    return category;
  }

  Future<void> _syncCreatedCategory(CategoryModel category) async {
    try {
      await _firestore.upsertCategory(category);
      await _localDb.markCategorySynced(category.id);
    } catch (_) {
      // Keep pending status for the next sync attempt.
    }
  }

  Future<void> syncCategories(String userId) async {
    if (!_connectivity.isOnline.value) return;

    final pending = await _localDb.getPendingSyncCategories(userId);
    for (final cat in pending) {
      try {
        await _firestore.upsertCategory(cat);
        await _localDb.markCategorySynced(cat.id);
      } catch (_) {}
    }

    try {
      final remote = await _firestore.fetchCategories(userId);
      if (remote.isNotEmpty) {
        await _localDb.upsertCategories(remote);
      }
    } catch (_) {}
  }
}
