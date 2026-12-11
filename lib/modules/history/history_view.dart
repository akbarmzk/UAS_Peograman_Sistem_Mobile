import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/modules/history/history_controller.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/widgets/state_views.dart';
import 'package:fintrack/widgets/transaction_tile.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final mainController = Get.find<MainController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          Obx(
            () => controller.hasActiveFilters
                ? TextButton(
                    onPressed: controller.clearFilters,
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        color: AppColors.expense,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search & Filter Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                children: [
                  TextField(
                    controller: controller.searchController,
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari transaksi atau kategori...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.secondaryText,
                      ),
                      suffixIcon: Obx(
                        () => controller.searchQuery.value.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  controller.searchController.clear();
                                  controller.setSearchQuery('');
                                },
                              )
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(
                      () => Row(
                        children: [
                          _FilterChipItem(
                            label: 'Semua',
                            selected: controller.typeFilter.value == 'all',
                            onTap: () => controller.setTypeFilter('all'),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: 'Pemasukan',
                            selected: controller.typeFilter.value ==
                                AppConstants.typeIncome,
                            onTap: () =>
                                controller.setTypeFilter(AppConstants.typeIncome),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: 'Pengeluaran',
                            selected: controller.typeFilter.value ==
                                AppConstants.typeExpense,
                            onTap: () =>
                                controller.setTypeFilter(AppConstants.typeExpense),
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: controller.dateRangeFilter.value == null
                                ? 'Tanggal'
                                : '${AppFormatters.formatShortDate(controller.dateRangeFilter.value!.start)} - ${AppFormatters.formatShortDate(controller.dateRangeFilter.value!.end)}',
                            icon: Icons.calendar_today_outlined,
                            selected: controller.dateRangeFilter.value != null,
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now()
                                    .add(const Duration(days: 365)),
                                initialDateRange:
                                    controller.dateRangeFilter.value,
                              );
                              if (picked != null) {
                                controller.setDateRange(picked);
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                          _FilterChipItem(
                            label: controller.categoryFilter.value.isEmpty
                                ? 'Kategori'
                                : (mainController
                                        .categoryMap[
                                            controller.categoryFilter.value]
                                        ?.name ??
                                    'Kategori'),
                            icon: Icons.category_outlined,
                            selected:
                                controller.categoryFilter.value.isNotEmpty,
                            onTap: () => _showCategoryPicker(
                              context,
                              mainController,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: Obx(() {
                final items = controller.filteredTransactions;
                if (mainController.isLoading.value &&
                    mainController.transactions.isEmpty) {
                  return const FinTrackLoadingView();
                }

                if (items.isEmpty) {
                  return FinTrackEmptyView(
                    icon: Icons.search_off_rounded,
                    title: controller.hasActiveFilters
                        ? 'Transaksi Tidak Ditemukan'
                        : 'Belum Ada Transaksi',
                    subtitle: controller.hasActiveFilters
                        ? 'Coba ubah kata kunci pencarian atau reset filter yang aktif.'
                        : 'Catat pemasukan atau pengeluaran pertamamu sekarang.',
                    actionLabel: controller.hasActiveFilters
                        ? 'Reset Filter'
                        : 'Tambah Transaksi',
                    onAction: controller.hasActiveFilters
                        ? controller.clearFilters
                        : () async {
                            final updated =
                                await Get.toNamed(AppRoutes.transactionForm);
                            if (updated == true) {
                              mainController.loadAllData();
                            }
                          },
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () =>
                      mainController.loadAllData(triggerSync: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final tx = items[index];
                      return TransactionTile(
                        transaction: tx,
                        category: mainController.categoryMap[tx.categoryId],
                        hideAmount: mainController.hideBalance.value,
                        onTap: () async {
                          final changed = await Get.toNamed(
                            AppRoutes.transactionDetail,
                            arguments: tx,
                          );
                          if (changed == true) {
                            mainController.loadAllData();
                          }
                        },
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker(
    BuildContext context,
    MainController mainController,
  ) {
    final type = controller.typeFilter.value;
    final cats = mainController.categories
        .where((c) => type == 'all' || c.type == type)
        .toList();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Kategori',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Semua Kategori'),
                  selected: controller.categoryFilter.value.isEmpty,
                  onSelected: (_) {
                    controller.setCategoryFilter('');
                    Get.back();
                  },
                ),
                ...cats.map(
                  (cat) => ChoiceChip(
                    label: Text(cat.name),
                    selected: controller.categoryFilter.value == cat.id,
                    onSelected: (_) {
                      controller.setCategoryFilter(cat.id);
                      Get.back();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : AppColors.secondaryText,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
