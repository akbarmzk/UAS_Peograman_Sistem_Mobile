import 'package:get/get.dart';
import 'package:fintrack/modules/history/history_controller.dart';
import 'package:fintrack/modules/main_shell/main_controller.dart';
import 'package:fintrack/modules/profile/profile_controller.dart';
import 'package:fintrack/modules/report/report_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MainController>(MainController());
    Get.lazyPut<HistoryController>(() => HistoryController());
    Get.lazyPut<ReportController>(() => ReportController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
