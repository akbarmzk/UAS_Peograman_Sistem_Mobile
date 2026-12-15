import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/app/theme/app_theme.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/data/services/connectivity_service.dart';
import 'package:fintrack/data/services/sync_service.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/widgets/fintrack_card.dart';
import 'package:fintrack/widgets/state_views.dart';
import 'package:fintrack/widgets/transaction_tile.dart';

class DashboardView extends GetView<MainController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivity = Get.find<ConnectivityService>();
    final syncService = Get.find<SyncService>();
    final now = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.transactions.isEmpty) {
            return const FinTrackLoadingView(message: 'Menyiapkan ringkasan keuangan...');
          }

          if (controller.errorMessage.isNotEmpty &&
              controller.transactions.isEmpty) {
            return FinTrackErrorView(
              message: controller.errorMessage.value,
              onRetry: () => controller.loadAllData(triggerSync: true),
            );
          }

          final rawName = controller.currentUser.value?.name.trim() ?? '';
          final userName = rawName.isNotEmpty ? rawName : 'Pengguna';
          final monthlyIncome = controller.monthlyIncomeFor(now);
          final monthlyExpense = controller.monthlyExpenseFor(now);
          final hide = controller.hideBalance.value;

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => controller.loadAllData(triggerSync: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                // Greeting & Date + Sync Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, $userName!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppFormatters.formatFullDate(now),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    _SyncStatusBadge(
                      isOnline: connectivity.isOnline.value,
                      isSyncing: syncService.isSyncing.value,
                      onTap: controller.syncManual,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Total Balance Card
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Saldo Saat Ini',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          InkWell(
                            onTap: controller.toggleHideBalance,
                            borderRadius: BorderRadius.circular(20),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Icon(
                                hide
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        hide
                            ? 'Rp••••••••'
                            : AppFormatters.formatRupiah(controller.totalBalance),
                        style: AppTheme.headingStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _BalanceSubMetric(
                                label: 'Pemasukan Bulan Ini',
                                value: hide
                                    ? 'Rp••••••'
                                    : AppFormatters.formatRupiah(monthlyIncome),
                                icon: Icons.arrow_downward_rounded,
                                iconColor: const Color(0xFF86EFAC),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 30,
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _BalanceSubMetric(
                                label: 'Pengeluaran Bulan Ini',
                                value: hide
                                    ? 'Rp••••••'
                                    : AppFormatters.formatRupiah(monthlyExpense),
                                icon: Icons.arrow_upward_rounded,
                                iconColor: const Color(0xFFFCA5A5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Monthly Summary Chart Card
                FinTrackCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Ringkasan ${AppFormatters.formatMonthYear(now)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontSize: 15.5,
                                ),
                          ),
                          GestureDetector(
                            onTap: () => controller.changeTab(2),
                            child: const Text(
                              'Detail Laporan',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        height: 160,
                        child: (monthlyIncome == 0 && monthlyExpense == 0)
                            ? const Center(
                                child: Text(
                                  'Belum ada transaksi bulan ini untuk ditampilkan di grafik.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : _MonthlyBarChart(
                                income: monthlyIncome,
                                expense: monthlyExpense,
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Recent Transactions Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transaksi Terbaru',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 16,
                          ),
                    ),
                    if (controller.transactions.isNotEmpty)
                      GestureDetector(
                        onTap: () => controller.changeTab(1),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                if (controller.recentTransactions.isEmpty)
                  FinTrackCard(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: FinTrackEmptyView(
                      icon: Icons.receipt_long_outlined,
                      title: 'Belum Ada Transaksi',
                      subtitle:
                          'Mulai catat pemasukan atau pengeluaran pertamamu dengan menekan tombol + di bawah.',
                      actionLabel: 'Tambah Transaksi',
                      onAction: () async {
                        final updated =
                            await Get.toNamed(AppRoutes.transactionForm);
                        if (updated == true) {
                          controller.loadAllData();
                        }
                      },
                    ),
                  )
                else
                  ...controller.recentTransactions.map(
                    (tx) => TransactionTile(
                      transaction: tx,
                      category: controller.categoryMap[tx.categoryId],
                      hideAmount: hide,
                      onTap: () async {
                        final changed = await Get.toNamed(
                          AppRoutes.transactionDetail,
                          arguments: tx,
                        );
                        if (changed == true) {
                          controller.loadAllData();
                        }
                      },
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _SyncStatusBadge extends StatelessWidget {
  final bool isOnline;
  final bool isSyncing;
  final VoidCallback onTap;

  const _SyncStatusBadge({
    required this.isOnline,
    required this.isSyncing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isOnline ? AppColors.primarySoft : AppColors.warningSoft;
    final fg = isOnline ? AppColors.primary : AppColors.warning;
    final label = isSyncing
        ? 'Sync...'
        : (isOnline ? 'Online' : 'Offline');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSyncing
                  ? Icons.sync_rounded
                  : (isOnline
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined),
              size: 14,
              color: fg,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceSubMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _BalanceSubMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 15, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  final int income;
  final int expense;

  const _MonthlyBarChart({
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = (income > expense ? income : expense).toDouble();
    final topY = maxVal <= 0 ? 100.0 : maxVal * 1.25;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceEvenly,
        maxY: topY,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final title = groupIndex == 0 ? 'Pemasukan' : 'Pengeluaran';
              return BarTooltipItem(
                '$title\n${AppFormatters.formatRupiah(rod.toY.toInt())}',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final text = value.toInt() == 0 ? 'Pemasukan' : 'Pengeluaran';
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => const FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: income.toDouble(),
                color: AppColors.income,
                width: 42,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: expense.toDouble(),
                color: AppColors.expense,
                width: 42,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
