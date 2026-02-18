import 'package:get/get.dart';
import 'starry_resize_by_size_logic.dart';
class StarryResizeBySizeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryResizeBySizeLogic());
  }
}
