import 'package:get/get.dart';
import 'starry_resize_single_logic.dart';
class StarryResizeSingleBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryResizeSingleLogic());
  }
}
