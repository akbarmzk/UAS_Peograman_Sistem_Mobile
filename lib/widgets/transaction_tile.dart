import 'package:flutter/material.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/widgets/fintrack_card.dart';

/// Displays a single transaction row with category icon, title, date, and amount.
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  final VoidCallback? onTap;
  final bool hideAmount;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.category,
    this.onTap,
    this.hideAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final categoryColor = category != null
        ? Color(category!.color)
        : (isIncome ? AppColors.income : AppColors.expense);
    final categoryName = category?.name ?? (isIncome ? 'Pemasukan' : 'Pengeluaran');
    final title = transaction.description.trim().isNotEmpty
        ? transaction.description
        : categoryName;

    return FinTrackCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              DefaultCategories.getIcon(category?.icon ?? 'category'),
              color: categoryColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                      ),
                    ),
                    const Text(
                      ' • ',
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      AppFormatters.formatShortDate(transaction.date),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hideAmount
                    ? 'Rp••••••'
                    : AppFormatters.formatSignedRupiah(
                        transaction.amount,
                        isIncome: isIncome,
                      ),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  color: isIncome ? AppColors.income : AppColors.expense,
                ),
              ),
              if (transaction.syncStatus != 'synced')
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        size: 12,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: 3),
                      const Text(
                        'Lokal',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
