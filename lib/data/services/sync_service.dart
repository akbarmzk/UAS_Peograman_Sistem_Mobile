import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/category_repository.dart';
import 'package:fintrack/data/repositories/transaction_repository.dart';
import 'package:fintrack/data/services/connectivity_service.dart';

/// Coordinates automatic and manual synchronization between SQLite and Firestore.
class SyncService extends GetxService {
  final AuthRepository _authRepo;
  final CategoryRepository _categoryRepo;
  final TransactionRepository _txRepo;
  final ConnectivityService _connectivity;

  SyncService({
    required AuthRepository authRepo,
    required CategoryRepository categoryRepo,
    required TransactionRepository txRepo,
    required ConnectivityService connectivity,
  })  : _authRepo = authRepo,
        _categoryRepo = categoryRepo,
        _txRepo = txRepo,
        _connectivity = connectivity;

  final RxBool isSyncing = false.obs;
  final RxString syncStatusMessage = 'Belum disinkronkan'.obs;
  final Rxn<DateTime> lastSyncAt = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<SyncService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMillis = prefs.getInt(AppConstants.prefLastSyncAt);
    if (savedMillis != null) {
      lastSyncAt.value = DateTime.fromMillisecondsSinceEpoch(savedMillis);
      syncStatusMessage.value = 'Tersinkronisasi';
    }

    ever<bool>(_connectivity.isOnline, (online) {
      if (online) {
        syncNow();
      } else {
        syncStatusMessage.value = 'Mode Offline (tersimpan lokal)';
      }
    });

    return this;
  }

  Future<bool> syncNow() async {
    final uid = _authRepo.currentUid;
    if (uid == null) return false;
    if (!_connectivity.isOnline.value) {
      syncStatusMessage.value = 'Offline — menunggu koneksi internet';
      return false;
    }
    if (isSyncing.value) return false;

    try {
      isSyncing.value = true;
      syncStatusMessage.value = 'Menyinkronkan data...';

      await _categoryRepo.syncCategories(uid);
      await _txRepo.syncTransactions(uid);

      final now = DateTime.now();
      lastSyncAt.value = now;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.prefLastSyncAt, now.millisecondsSinceEpoch);

      syncStatusMessage.value = 'Tersinkronisasi';
      return true;
    } catch (_) {
      syncStatusMessage.value = 'Gagal sinkronisasi, akan dicoba ulang';
      return false;
    } finally {
      isSyncing.value = false;
    }
  }
}
