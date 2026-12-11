import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final CategoryRepository _categoryRepo = Get.find<CategoryRepository>();

  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString selectedTabType = AppConstants.typeExpense.obs;

  final nameController = TextEditingController();
  final RxString newType = AppConstants.typeExpense.obs;
  final RxString newIcon = 'category'.obs;
  final RxInt newColor = 0xFF16A36A.obs;

  final List<int> palette = const [
    0xFF16A36A,
    0xFF0D9488,
    0xFF2563EB,
    0xFF7C3AED,
    0xFFE85D5D,
    0xFFF4A340,
    0xFFDB2777,
    0xFF64748B,
  ];

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    final uid = _authRepo.currentUid;
    if (uid == null) return;
    try {
      isLoading.value = true;
      categories.value = await _categoryRepo.getCategories(uid);
    } finally {
      isLoading.value = false;
    }
  }

  List<CategoryModel> get filteredCategories =>
      categories.where((c) => c.type == selectedTabType.value).toList();

  Future<void> addCustomCategory() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar(
        'Nama Kategori Kosong',
        'Masukkan nama kategori terlebih dahulu.',
        backgroundColor: AppColors.warningSoft,
        colorText: AppColors.primaryText,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final uid = _authRepo.currentUid;
    if (uid == null) return;

    await _categoryRepo.addCategory(
      userId: uid,
      name: name,
      type: newType.value,
      icon: newIcon.value,
      color: newColor.value,
    );

    nameController.clear();
    selectedTabType.value = newType.value;
    await loadCategories();
    Get.back();
    Get.snackbar(
      'Kategori Ditambahkan',
      'Kategori "$name" siap digunakan.',
      backgroundColor: AppColors.primarySoft,
      colorText: AppColors.secondary,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }
}
