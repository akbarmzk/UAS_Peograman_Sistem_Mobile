import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/modules/profile/profile_controller.dart';
import 'package:fintrack/widgets/fintrack_card.dart';

class NotificationSettingsView extends GetView<ProfileController> {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pengingat Harian'),
      ),
      body: SafeArea(
        child: Obx(() {
          final enabled = controller.notificationService.isEnabled.value;
          final hour = controller.notificationService.reminderHour.value;
          final minute = controller.notificationService.reminderMinute.value;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              FinTrackCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AppColors.primary,
                  title: const Text(
                    'Aktifkan Pengingat Harian',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Kirim notifikasi setiap hari agar tidak lupa mencatat transaksi.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  value: enabled,
                  onChanged: controller.toggleReminder,
                ),
              ),
              const SizedBox(height: 14),
              FinTrackCard(
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: hour, minute: minute),
                  );
                  if (picked != null) {
                    await controller.updateReminderTime(picked);
                  }
                },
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
                      child: const Icon(
                        Icons.access_time_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Waktu Pengingat',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppFormatters.formatTime(hour, minute),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.secondaryText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () async {
                  await controller.notificationService.showTestNotification();
                  Get.snackbar(
                    'Notifikasi Dikirim',
                    'Periksa panel notifikasi perangkat Anda.',
                    backgroundColor: AppColors.primarySoft,
                    colorText: AppColors.secondary,
                    snackPosition: SnackPosition.BOTTOM,
                    margin: const EdgeInsets.all(16),
                  );
                },
                icon: const Icon(Icons.notifications_outlined),
                label: const Text('Uji Coba Notifikasi Sekarang'),
              ),
            ],
          );
        }),
      ),
    );
  }
}
