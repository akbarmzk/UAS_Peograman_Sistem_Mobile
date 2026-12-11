import 'package:get/get.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/modules/auth/auth_binding.dart';
import 'package:fintrack/modules/auth/login_view.dart';
import 'package:fintrack/modules/auth/register_view.dart';
import 'package:fintrack/modules/category/category_binding.dart';
import 'package:fintrack/modules/category/category_view.dart';
import 'package:fintrack/modules/main_shell/main_binding.dart';
import 'package:fintrack/modules/main_shell/main_shell_view.dart';
import 'package:fintrack/modules/onboarding/onboarding_binding.dart';
import 'package:fintrack/modules/onboarding/onboarding_view.dart';
import 'package:fintrack/modules/profile/notification_settings_view.dart';
import 'package:fintrack/modules/splash/splash_binding.dart';
import 'package:fintrack/modules/splash/splash_view.dart';
import 'package:fintrack/modules/transaction/transaction_detail_view.dart';
import 'package:fintrack/modules/transaction/transaction_form_binding.dart';
import 'package:fintrack/modules/transaction/transaction_form_view.dart';

class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.main,
      page: () => const MainShellView(),
      binding: MainBinding(),
    ),
    GetPage(
      name: AppRoutes.transactionForm,
      page: () => const TransactionFormView(),
      binding: TransactionFormBinding(),
    ),
    GetPage(
      name: AppRoutes.transactionDetail,
      page: () => const TransactionDetailView(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoryView(),
      binding: CategoryBinding(),
    ),
    GetPage(
      name: AppRoutes.notificationSettings,
      page: () => const NotificationSettingsView(),
    ),
  ];
}
