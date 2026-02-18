import 'package:get/get.dart';
import 'starry_home_logic.dart';
class StarryHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryHomeLogic());
  }
}
