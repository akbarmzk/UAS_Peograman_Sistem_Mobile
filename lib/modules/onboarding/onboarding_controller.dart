import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fintrack/app/constants/app_constants.dart';
import 'package:fintrack/app/routes/app_routes.dart';

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingSlide> slides = const [
    OnboardingSlide(
      icon: Icons.edit_note_rounded,
      title: 'Catat Pemasukan & Pengeluaran',
      description:
          'Rekam setiap transaksi harianmu dalam hitungan detik dengan kategori yang rapi dan terstruktur.',
    ),
    OnboardingSlide(
      icon: Icons.bar_chart_rounded,
      title: 'Pantau Kondisi Keuangan',
      description:
          'Lihat saldo real-time, grafik bulanan, dan pengeluaran terbesar untuk keputusan finansial yang lebih bijak.',
    ),
    OnboardingSlide(
      icon: Icons.verified_user_outlined,
      title: 'Kelola Keuangan Lebih Teratur',
      description:
          'Tetap produktif meski tanpa internet dengan penyimpanan lokal, sinkronisasi cloud, dan pengingat harian.',
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (currentPage.value < slides.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      completeOnboarding();
    }
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefOnboardingDone, true);
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

class OnboardingSlide {
  final IconData icon;
  final String title;
  final String description;

  const OnboardingSlide({
    required this.icon,
    required this.title,
    required this.description,
  });
}
