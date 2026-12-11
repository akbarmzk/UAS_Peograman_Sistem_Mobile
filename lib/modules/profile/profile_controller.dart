import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';
import 'package:fintrack/data/services/notification_service.dart';
import 'package:fintrack/data/services/sync_service.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/widgets/confirm_dialog.dart';

class ProfileController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();
  final MainController _mainController = Get.find<MainController>();
  final SyncService syncService = Get.find<SyncService>();
  final NotificationService notificationService = Get.find<NotificationService>();

  Future<void> toggleReminder(bool enabled) async {
    await notificationService.setReminder(
      enabled: enabled,
      hour: notificationService.reminderHour.value,
      minute: notificationService.reminderMinute.value,
    );
  }

  Future<void> updateReminderTime(TimeOfDay time) async {
    await notificationService.setReminder(
      enabled: true,
      hour: time.hour,
      minute: time.minute,
    );
    Get.snackbar(
      'Pengingat Diperbarui',
      'Pengingat harian dijadwalkan pukul ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}.',
      backgroundColor: AppColors.primarySoft,
      colorText: AppColors.secondary,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> triggerSync() async {
    final ok = await syncService.syncNow();
    await _mainController.loadAllData();
    Get.snackbar(
      ok ? 'Sinkronisasi Berhasil' : 'Sinkronisasi Tertunda',
      syncService.syncStatusMessage.value,
      backgroundColor: ok ? AppColors.primarySoft : AppColors.warningSoft,
      colorText: ok ? AppColors.secondary : AppColors.primaryText,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> logout() async {
    final confirmed = await showConfirmDialog(
      title: 'Keluar dari FinTrack',
      message: 'Apakah Anda yakin ingin keluar dari akun ini?',
      confirmLabel: 'Keluar',
    );
    if (!confirmed) return;

    await _authRepo.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}
