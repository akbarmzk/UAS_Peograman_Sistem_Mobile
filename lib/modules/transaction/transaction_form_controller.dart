import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/category_repository.dart';
import 'package:fintrack/data/repositories/transaction_repository.dart';

class TransactionFormController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final CategoryRepository _categoryRepo = Get.find<CategoryRepository>();
  final TransactionRepository _txRepo = Get.find<TransactionRepository>();

  final formKey = GlobalKey<FormState>();
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  final RxString selectedType = AppConstants.typeExpense.obs;
  final RxString selectedCategoryId = ''.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  TransactionModel? editingTransaction;
  bool get isEditMode => editingTransaction != null;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    if (arg is TransactionModel) {
      editingTransaction = arg;
      selectedType.value = arg.type;
      selectedCategoryId.value = arg.categoryId;
      selectedDate.value = arg.date;
      amountController.text = AppFormatters.formatPlainNumber(arg.amount);
      descriptionController.text = arg.description;
    }
    loadCategories();
  }

  Future<void> loadCategories() async {
    final uid = _authRepo.currentUid;
    if (uid == null) return;

    try {
      isLoading.value = true;
      categories.value = await _categoryRepo.getCategories(uid);
      _ensureValidSelectedCategory();
    } finally {
      isLoading.value = false;
    }
  }

  List<CategoryModel> get filteredCategories =>
      categories.where((c) => c.type == selectedType.value).toList();

  void setType(String type) {
    if (selectedType.value == type) return;
    selectedType.value = type;
    _ensureValidSelectedCategory();
  }

  void _ensureValidSelectedCategory() {
    final list = filteredCategories;
    if (list.isEmpty) {
      selectedCategoryId.value = '';
      return;
    }
    final exists = list.any((c) => c.id == selectedCategoryId.value);
    if (!exists) {
      selectedCategoryId.value = list.first.id;
    }
  }

  void setCategory(String categoryId) {
    selectedCategoryId.value = categoryId;
  }

  void setDate(DateTime date) {
    selectedDate.value = date;
  }

  void formatAmountInput(String value) {
    final parsed = AppFormatters.parseRupiahInput(value);
    final formatted = parsed == 0 ? '' : AppFormatters.formatPlainNumber(parsed);
    if (amountController.text != formatted) {
      amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  Future<void> saveTransaction() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (selectedCategoryId.value.isEmpty) {
      Get.snackbar(
        'Kategori Diperlukan',
        'Silakan pilih kategori transaksi terlebih dahulu.',
        backgroundColor: AppColors.warningSoft,
        colorText: AppColors.primaryText,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final uid = _authRepo.currentUid;
    if (uid == null) return;

    final amount = AppFormatters.parseRupiahInput(amountController.text);
    if (amount <= 0) return;

    try {
      isSaving.value = true;
      if (isEditMode) {
        final updated = editingTransaction!.copyWith(
          type: selectedType.value,
          amount: amount,
          categoryId: selectedCategoryId.value,
          description: descriptionController.text.trim(),
          date: selectedDate.value,
        );
        await _txRepo.updateTransaction(updated);
      } else {
        await _txRepo.createTransaction(
          userId: uid,
          type: selectedType.value,
          amount: amount,
          categoryId: selectedCategoryId.value,
          description: descriptionController.text.trim(),
          date: selectedDate.value,
        );
      }

      Get.back(result: true);
      Get.snackbar(
        'Berhasil',
        isEditMode
            ? 'Transaksi berhasil diperbarui.'
            : 'Transaksi berhasil disimpan.',
        backgroundColor: AppColors.primarySoft,
        colorText: AppColors.secondary,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } catch (e) {
      Get.snackbar(
        'Gagal Menyimpan',
        'Terjadi kesalahan saat menyimpan transaksi.',
        backgroundColor: AppColors.expenseSoft,
        colorText: AppColors.expense,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    amountController.dispose();
    descriptionController.dispose();
    super.onClose();
  }
}
