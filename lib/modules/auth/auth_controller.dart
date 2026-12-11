import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fintrack/app/constants/app_colors.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxString errorMessage = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  void clearError() {
    if (errorMessage.isNotEmpty) {
      errorMessage.value = '';
    }
  }

  Future<void> login() async {
    clearError();
    if (!(loginFormKey.currentState?.validate() ?? false)) return;

    try {
      isLoading.value = true;
      await _authRepo.login(
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      errorMessage.value = msg;
      Get.snackbar(
        'Login Gagal',
        msg,
        backgroundColor: AppColors.expenseSoft,
        colorText: AppColors.expense,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    clearError();
    if (!(registerFormKey.currentState?.validate() ?? false)) return;

    try {
      isLoading.value = true;
      await _authRepo.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      Get.offAllNamed(AppRoutes.main);
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      errorMessage.value = msg;
      Get.snackbar(
        'Registrasi Gagal',
        msg,
        backgroundColor: AppColors.expenseSoft,
        colorText: AppColors.expense,
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
