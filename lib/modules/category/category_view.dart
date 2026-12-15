import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/modules/category/category_controller.dart';
import 'package:fintrack/widgets/fintrack_card.dart';
import 'package:fintrack/widgets/state_views.dart';

class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kategori Transaksi'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCategorySheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori Baru'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Pengeluaran')),
                        selected: controller.selectedTabType.value ==
                            AppConstants.typeExpense,
                        onSelected: (_) => controller.selectedTabType.value =
                            AppConstants.typeExpense,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Pemasukan')),
                        selected: controller.selectedTabType.value ==
                            AppConstants.typeIncome,
                        onSelected: (_) => controller.selectedTabType.value =
                            AppConstants.typeIncome,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const FinTrackLoadingView();
                }
                final list = controller.filteredCategories;
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final cat = list[index];
                    final color = Color(cat.color);
                    return FinTrackCard(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              DefaultCategories.getIcon(cat.icon),
                              color: color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              cat.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          Text(
                            cat.isIncome ? 'Pemasukan' : 'Pengeluaran',
                            style: TextStyle(
                              fontSize: 12,
                              color: cat.isIncome
                                  ? AppColors.income
                                  : AppColors.expense,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCategorySheet(BuildContext context) {
    controller.newType.value = controller.selectedTabType.value;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tambah Kategori Kustom',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller.nameController,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(
                    AppConstants.maxCategoryNameLength,
                  ),
                ],
                decoration: const InputDecoration(
                  hintText: 'Nama kategori (contoh: Kopi, Kos)',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Jenis Kategori',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Pengeluaran'),
                      selected:
                          controller.newType.value == AppConstants.typeExpense,
                      onSelected: (_) =>
                          controller.newType.value = AppConstants.typeExpense,
                    ),
                    const SizedBox(width: 10),
                    ChoiceChip(
                      label: const Text('Pemasukan'),
                      selected:
                          controller.newType.value == AppConstants.typeIncome,
                      onSelected: (_) =>
                          controller.newType.value = AppConstants.typeIncome,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Ikon',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: DefaultCategories.iconMap.entries.map((entry) {
                    final selected = controller.newIcon.value == entry.key;
                    return InkWell(
                      onTap: () => controller.newIcon.value = entry.key,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primarySoft
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Icon(
                          entry.value,
                          size: 20,
                          color: selected
                              ? AppColors.primary
                              : AppColors.secondaryText,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Pilih Warna',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 10,
                  children: controller.palette.map((colorVal) {
                    final selected = controller.newColor.value == colorVal;
                    return GestureDetector(
                      onTap: () => controller.newColor.value = colorVal,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(colorVal),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(color: AppColors.primaryText, width: 2.5)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: controller.addCustomCategory,
                child: const Text('Simpan Kategori'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
