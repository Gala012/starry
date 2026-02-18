import 'package:get/get.dart';
import 'starry_history_logic.dart';
class StarryHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryHistoryLogic());
  }
}
