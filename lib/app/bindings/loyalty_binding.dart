import 'package:get/get.dart';
import '../controllers/loyalty_controller.dart';
import '../controllers/withdraw_controller.dart';

class LoyaltyBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LoyaltyController>(LoyaltyController(), permanent: true);
    Get.lazyPut<WithdrawController>(
      () => WithdrawController(Get.find<LoyaltyController>()),
      fenix: true,
    );
  }
}
