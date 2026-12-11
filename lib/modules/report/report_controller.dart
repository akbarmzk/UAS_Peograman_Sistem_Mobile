import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/services/csv_export_service.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';

class CategoryExpenseSummary {
  final CategoryModel? category;
  final String categoryName;
  final int color;
  final int totalAmount;
  final double percentage;

  const CategoryExpenseSummary({
    required this.category,
    required this.categoryName,
    required this.color,
    required this.totalAmount,
    required this.percentage,
  });
}

class ReportController extends GetxController {
  final MainController _mainController = Get.find<MainController>();
  final CsvExportService _csvService = Get.find<CsvExportService>();

  final Rx<DateTime> selectedMonth =
      DateTime(DateTime.now().year, DateTime.now().month).obs;
  final RxBool isExporting = false.obs;

  void previousMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month - 1);
  }

  void nextMonth() {
    final current = selectedMonth.value;
    selectedMonth.value = DateTime(current.year, current.month + 1);
  }

  List<TransactionModel> get monthlyTransactions {
    final m = selectedMonth.value;
    return _mainController.transactions
        .where((tx) => tx.date.year == m.year && tx.date.month == m.month)
        .toList();
  }

  int get monthlyIncome =>
      _mainController.monthlyIncomeFor(selectedMonth.value);

  int get monthlyExpense =>
      _mainController.monthlyExpenseFor(selectedMonth.value);

  int get monthlyDifference => monthlyIncome - monthlyExpense;

  List<CategoryExpenseSummary> get expenseBreakdown {
    final expenses = monthlyTransactions.where((tx) => tx.isExpense).toList();
    if (expenses.isEmpty) return [];

    final totals = <String, int>{};
    var grandTotal = 0;
    for (final tx in expenses) {
      totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + tx.amount;
      grandTotal += tx.amount;
    }

    if (grandTotal == 0) return [];

    final catMap = _mainController.categoryMap;
    final list = totals.entries.map((entry) {
      final cat = catMap[entry.key];
      return CategoryExpenseSummary(
        category: cat,
        categoryName: cat?.name ?? 'Lainnya',
        color: cat?.color ?? 0xFF64748B,
        totalAmount: entry.value,
        percentage: (entry.value / grandTotal) * 100,
      );
    }).toList();

    list.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    return list;
  }

  CategoryExpenseSummary? get topExpenseCategory {
    final list = expenseBreakdown;
    return list.isEmpty ? null : list.first;
  }

  Future<void> exportCsv() async {
    final list = monthlyTransactions;
    if (list.isEmpty) {
      Get.snackbar(
        'Data Kosong',
        'Tidak ada transaksi pada bulan ini untuk diekspor.',
        backgroundColor: AppColors.warningSoft,
        colorText: AppColors.primaryText,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    try {
      isExporting.value = true;
      final file = await _csvService.exportTransactionsToCsv(
        transactions: list,
        categoryMap: _mainController.categoryMap,
        month: selectedMonth.value,
      );
      await _csvService.shareCsvFile(file, selectedMonth.value);
    } catch (e) {
      Get.snackbar(
        'Gagal Ekspor CSV',
        'Terjadi kesalahan saat membuat file CSV.',
        backgroundColor: AppColors.expenseSoft,
        colorText: AppColors.expense,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isExporting.value = false;
    }
  }
}
