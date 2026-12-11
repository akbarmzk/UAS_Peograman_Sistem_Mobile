import 'package:flutter/material.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/data/models/category_model.dart';

/// Default categories seeded for every user and icon lookup helper.
class DefaultCategories {
  DefaultCategories._();

  static const Map<String, IconData> iconMap = {
    'wallet': Icons.account_balance_wallet_outlined,
    'work': Icons.work_outline_rounded,
    'laptop': Icons.laptop_mac_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'school': Icons.school_outlined,
    'restaurant': Icons.restaurant_outlined,
    'directions_car': Icons.directions_car_outlined,
    'shopping_bag': Icons.shopping_bag_outlined,
    'movie': Icons.movie_outlined,
    'favorite': Icons.favorite_border_rounded,
    'receipt': Icons.receipt_long_outlined,
    'category': Icons.category_outlined,
    'savings': Icons.savings_outlined,
    'home': Icons.home_outlined,
    'flight': Icons.flight_outlined,
    'coffee': Icons.coffee_outlined,
  };

  static IconData getIcon(String key) {
    return iconMap[key] ?? Icons.category_outlined;
  }

  static List<CategoryModel> buildForUser(String userId) {
    return [
      // Income
      CategoryModel(
        id: 'cat_inc_uang_saku_$userId',
        userId: userId,
        name: 'Uang Saku',
        type: AppConstants.typeIncome,
        icon: 'wallet',
        color: 0xFF16A36A,
      ),
      CategoryModel(
        id: 'cat_inc_gaji_$userId',
        userId: userId,
        name: 'Gaji',
        type: AppConstants.typeIncome,
        icon: 'work',
        color: 0xFF0D9488,
      ),
      CategoryModel(
        id: 'cat_inc_freelance_$userId',
        userId: userId,
        name: 'Freelance',
        type: AppConstants.typeIncome,
        icon: 'laptop',
        color: 0xFF2563EB,
      ),
      CategoryModel(
        id: 'cat_inc_bonus_$userId',
        userId: userId,
        name: 'Bonus',
        type: AppConstants.typeIncome,
        icon: 'card_giftcard',
        color: 0xFF7C3AED,
      ),
      CategoryModel(
        id: 'cat_inc_beasiswa_$userId',
        userId: userId,
        name: 'Beasiswa',
        type: AppConstants.typeIncome,
        icon: 'school',
        color: 0xFF0284C7,
      ),
      CategoryModel(
        id: 'cat_inc_lainnya_$userId',
        userId: userId,
        name: 'Lainnya',
        type: AppConstants.typeIncome,
        icon: 'category',
        color: 0xFF64748B,
      ),

      // Expense
      CategoryModel(
        id: 'cat_exp_makanan_$userId',
        userId: userId,
        name: 'Makanan',
        type: AppConstants.typeExpense,
        icon: 'restaurant',
        color: 0xFFE85D5D,
      ),
      CategoryModel(
        id: 'cat_exp_transportasi_$userId',
        userId: userId,
        name: 'Transportasi',
        type: AppConstants.typeExpense,
        icon: 'directions_car',
        color: 0xFFF4A340,
      ),
      CategoryModel(
        id: 'cat_exp_pendidikan_$userId',
        userId: userId,
        name: 'Pendidikan',
        type: AppConstants.typeExpense,
        icon: 'school',
        color: 0xFF2563EB,
      ),
      CategoryModel(
        id: 'cat_exp_belanja_$userId',
        userId: userId,
        name: 'Belanja',
        type: AppConstants.typeExpense,
        icon: 'shopping_bag',
        color: 0xFFDB2777,
      ),
      CategoryModel(
        id: 'cat_exp_hiburan_$userId',
        userId: userId,
        name: 'Hiburan',
        type: AppConstants.typeExpense,
        icon: 'movie',
        color: 0xFF9333EA,
      ),
      CategoryModel(
        id: 'cat_exp_kesehatan_$userId',
        userId: userId,
        name: 'Kesehatan',
        type: AppConstants.typeExpense,
        icon: 'favorite',
        color: 0xFFEF4444,
      ),
      CategoryModel(
        id: 'cat_exp_tagihan_$userId',
        userId: userId,
        name: 'Tagihan',
        type: AppConstants.typeExpense,
        icon: 'receipt',
        color: 0xFF0F766E,
      ),
      CategoryModel(
        id: 'cat_exp_lainnya_$userId',
        userId: userId,
        name: 'Lainnya',
        type: AppConstants.typeExpense,
        icon: 'category',
        color: 0xFF64748B,
      ),
    ];
  }
}
