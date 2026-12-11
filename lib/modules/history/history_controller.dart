import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';

class HistoryController extends GetxController {
  final MainController _mainController = Get.find<MainController>();

  final searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxString typeFilter = 'all'.obs; // 'all', 'income', 'expense'
  final RxString categoryFilter = ''.obs;
  final Rxn<DateTimeRange> dateRangeFilter = Rxn<DateTimeRange>();

  void setSearchQuery(String value) {
    searchQuery.value = value.trim().toLowerCase();
  }

  void setTypeFilter(String type) {
    typeFilter.value = type;
    if (categoryFilter.value.isNotEmpty) {
      final cat = _mainController.categoryMap[categoryFilter.value];
      if (type != 'all' && cat != null && cat.type != type) {
        categoryFilter.value = '';
      }
    }
  }

  void setCategoryFilter(String categoryId) {
    categoryFilter.value = categoryId;
  }

  void setDateRange(DateTimeRange? range) {
    dateRangeFilter.value = range;
  }

  void clearFilters() {
    searchController.clear();
    searchQuery.value = '';
    typeFilter.value = 'all';
    categoryFilter.value = '';
    dateRangeFilter.value = null;
  }

  bool get hasActiveFilters =>
      searchQuery.value.isNotEmpty ||
      typeFilter.value != 'all' ||
      categoryFilter.value.isNotEmpty ||
      dateRangeFilter.value != null;

  List<TransactionModel> get filteredTransactions {
    final query = searchQuery.value;
    final type = typeFilter.value;
    final catId = categoryFilter.value;
    final range = dateRangeFilter.value;
    final catMap = _mainController.categoryMap;

    return _mainController.transactions.where((tx) {
      if (type != 'all' && tx.type != type) return false;
      if (catId.isNotEmpty && tx.categoryId != catId) return false;

      if (range != null) {
        final start = DateTime(range.start.year, range.start.month, range.start.day);
        final end = DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59);
        if (tx.date.isBefore(start) || tx.date.isAfter(end)) return false;
      }

      if (query.isNotEmpty) {
        final descMatch = tx.description.toLowerCase().contains(query);
        final catName = catMap[tx.categoryId]?.name.toLowerCase() ?? '';
        final catMatch = catName.contains(query);
        if (!descMatch && !catMatch) return false;
      }

      return true;
    }).toList();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
