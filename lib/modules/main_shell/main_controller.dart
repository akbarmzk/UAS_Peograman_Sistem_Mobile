import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/models/user_model.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/category_repository.dart';
import 'package:fintrack/data/repositories/transaction_repository.dart';
import 'package:fintrack/data/services/sync_service.dart';

/// Central reactive state controller for the authenticated shell,
/// keeping Dashboard, History, Report, and Profile synchronized.
class MainController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final CategoryRepository _categoryRepo = Get.find<CategoryRepository>();
  final TransactionRepository _txRepo = Get.find<TransactionRepository>();
  final SyncService _syncService = Get.find<SyncService>();

  final RxInt currentTab = 0.obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hideBalance = false.obs;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxList<TransactionModel> transactions = <TransactionModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadPreferences();
    loadAllData(triggerSync: true);
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    hideBalance.value = prefs.getBool(AppConstants.prefHideBalance) ?? false;
  }

  Future<void> toggleHideBalance() async {
    hideBalance.value = !hideBalance.value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefHideBalance, hideBalance.value);
  }

  void changeTab(int index) {
    currentTab.value = index;
  }

  Future<void> loadAllData({bool triggerSync = false}) async {
    final uid = _authRepo.currentUid;
    if (uid == null) {
      // Sesi tidak valid / Firebase belum siap: hentikan loading dan arahkan
      // ke login agar layar tidak berputar selamanya.
      isLoading.value = false;
      errorMessage.value = 'Sesi login tidak ditemukan. Silakan masuk kembali.';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.currentRoute != AppRoutes.login) {
          Get.offAllNamed(AppRoutes.login);
        }
      });
      return;
    }

    try {
      if (transactions.isEmpty) {
        isLoading.value = true;
      }
      errorMessage.value = '';

      currentUser.value = await _authRepo.getCurrentUserProfile();
      categories.value = await _categoryRepo.getCategories(uid);
      transactions.value = await _txRepo.getTransactions(uid);

      if (triggerSync) {
        await _syncService.syncNow();
        categories.value = await _categoryRepo.getCategories(uid);
        transactions.value = await _txRepo.getTransactions(uid);
      }
    } catch (e) {
      errorMessage.value = 'Gagal memuat data keuangan. Tarik ke bawah untuk mencoba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> syncManual() async {
    await _syncService.syncNow();
    await loadAllData(triggerSync: false);
  }

  // -------------------- AGGREGATIONS (INTEGER IDR) --------------------

  int get totalIncome {
    var sum = 0;
    for (final tx in transactions) {
      if (tx.isIncome) sum += tx.amount;
    }
    return sum;
  }

  int get totalExpense {
    var sum = 0;
    for (final tx in transactions) {
      if (tx.isExpense) sum += tx.amount;
    }
    return sum;
  }

  int get totalBalance => totalIncome - totalExpense;

  int monthlyIncomeFor(DateTime month) {
    var sum = 0;
    for (final tx in transactions) {
      if (tx.isIncome &&
          tx.date.year == month.year &&
          tx.date.month == month.month) {
        sum += tx.amount;
      }
    }
    return sum;
  }

  int monthlyExpenseFor(DateTime month) {
    var sum = 0;
    for (final tx in transactions) {
      if (tx.isExpense &&
          tx.date.year == month.year &&
          tx.date.month == month.month) {
        sum += tx.amount;
      }
    }
    return sum;
  }

  Map<String, CategoryModel> get categoryMap => {
        for (final cat in categories) cat.id: cat,
      };

  List<TransactionModel> get recentTransactions =>
      transactions.take(5).toList();
}
