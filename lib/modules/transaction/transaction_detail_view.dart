import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/constants/default_categories.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/app/theme/app_theme.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/data/models/transaction_model.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/repositories/transaction_repository.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/widgets/confirm_dialog.dart';
import 'package:fintrack/widgets/fintrack_card.dart';

class TransactionDetailView extends StatelessWidget {
  const TransactionDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final tx = Get.arguments as TransactionModel;
    final mainController = Get.find<MainController>();
    final txRepo = Get.find<TransactionRepository>();
    final authRepo = Get.find<AuthRepository>();

    final category = mainController.categoryMap[tx.categoryId];
    final isIncome = tx.isIncome;
    final amountColor = isIncome ? AppColors.income : AppColors.expense;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              FinTrackCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: (category != null
                                ? Color(category.color)
                                : amountColor)
                            .withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        DefaultCategories.getIcon(category?.icon ?? 'category'),
                        color: category != null
                            ? Color(category.color)
                            : amountColor,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      isIncome ? 'Pemasukan' : 'Pengeluaran',
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.formatSignedRupiah(
                        tx.amount,
                        isIncome: isIncome,
                      ),
                      style: AppTheme.headingStyle(
                        color: amountColor,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Divider(),
                    const SizedBox(height: 14),
                    _DetailRow(
                      label: 'Kategori',
                      value: category?.name ?? 'Lainnya',
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Tanggal',
                      value: AppFormatters.formatFullDate(tx.date),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Deskripsi',
                      value: tx.description.isEmpty ? '-' : tx.description,
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(
                      label: 'Status Sync',
                      value: tx.syncStatus == 'synced'
                          ? 'Tersinkronisasi'
                          : 'Menunggu Sinkronisasi',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirmed = await showConfirmDialog(
                          title: 'Hapus Transaksi',
                          message:
                              'Apakah Anda yakin ingin menghapus transaksi ini? Saldo akan diperbarui otomatis.',
                        );
                        if (!confirmed) return;

                        final uid = authRepo.currentUid;
                        if (uid == null) return;
                        await txRepo.deleteTransaction(uid, tx.id);
                        Get.back(result: true);
                        Get.snackbar(
                          'Terhapus',
                          'Transaksi berhasil dihapus.',
                          backgroundColor: AppColors.primarySoft,
                          colorText: AppColors.secondary,
                          snackPosition: SnackPosition.BOTTOM,
                          margin: const EdgeInsets.all(16),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.expense,
                        side: const BorderSide(color: AppColors.expense),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Hapus'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final updated = await Get.toNamed(
                          AppRoutes.transactionForm,
                          arguments: tx,
                        );
                        if (updated == true) {
                          Get.back(result: true);
                        }
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13.5,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
            ),
          ),
        ),
      ],
    );
  }
}
