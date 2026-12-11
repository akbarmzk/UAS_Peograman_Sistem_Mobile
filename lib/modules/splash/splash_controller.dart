import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/routes/app_routes.dart';
import 'package:fintrack/data/repositories/auth_repository.dart';

class SplashController extends GetxController {
  final AuthRepository _authRepo = Get.find<AuthRepository>();

  @override
  void onReady() {
    super.onReady();
    _checkInitialRoute();
  }

  Future<void> _checkInitialRoute() async {
    await Future.delayed(const Duration(milliseconds: 1400));

    try {
      final prefs = await SharedPreferences.getInstance();
      final onboardingDone =
          prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

      if (!onboardingDone) {
        Get.offAllNamed(AppRoutes.onboarding);
        return;
      }

      if (_authRepo.currentFirebaseUser != null) {
        Get.offAllNamed(AppRoutes.main);
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (_) {
      Get.offAllNamed(AppRoutes.onboarding);
    }
  }
}
