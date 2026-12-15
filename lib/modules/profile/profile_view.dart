import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/modules/profile/profile_controller.dart';
import 'package:fintrack/widgets/fintrack_card.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final mainController = Get.find<MainController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: SafeArea(
        child: Obx(() {
          final user = mainController.currentUser.value;
          final rawName = user?.name.trim() ?? '';
          final name = rawName.isNotEmpty ? rawName : 'Pengguna FinTrack';
          final email = user?.email ?? '-';
          final initial = name.isNotEmpty ? name[0].toUpperCase() : 'F';

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
            children: [
              // User Header Card
              FinTrackCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primarySoft,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: 17),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            email,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Sync Card
              FinTrackCard(
                onTap: controller.triggerSync,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        controller.syncService.isSyncing.value
                            ? Icons.sync_rounded
                            : Icons.cloud_sync_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sinkronisasi Data Cloud',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            controller.syncService.syncStatusMessage.value,
                            style: const TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Menu Options
              FinTrackCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.category_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'Kategori Transaksi',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Kelola kategori pemasukan & pengeluaran',
                        style: TextStyle(fontSize: 12.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        await Get.toNamed(AppRoutes.categories);
                        mainController.loadAllData();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.notifications_active_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'Pengingat Pencatatan Harian',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        controller.notificationService.isEnabled.value
                            ? 'Aktif setiap pukul ${AppFormatters.formatTime(controller.notificationService.reminderHour.value, controller.notificationService.reminderMinute.value)}'
                            : 'Nonaktif',
                        style: const TextStyle(fontSize: 12.5),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Get.toNamed(AppRoutes.notificationSettings),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: controller.logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.expense,
                  side: const BorderSide(color: AppColors.expense),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar dari Akun'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
