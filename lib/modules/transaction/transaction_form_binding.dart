import 'package:get/get.dart';
import 'package:fintrack/modules/transaction/transaction_form_controller.dart';

class TransactionFormBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TransactionFormController>(() => TransactionFormController());
  }
}
